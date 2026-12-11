package controller;

import model.bo.ChatBO;
import model.bo.RoomBO;
import model.bean.ChatMessage;
import model.bean.Room;
import model.bean.User;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Xem chi tiết 1 phòng trọ.
 * Guest chỉ xem được phòng APPROVED/RENTED; chủ tin và ADMIN xem được mọi trạng thái.
 */
public class RoomDetailServlet extends HttpServlet {

    private final RoomBO roomBO = new RoomBO();
    private final ChatBO chatBO = new ChatBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id;
        try {
            id = Integer.parseInt(request.getParameter("id"));
        } catch (Exception e) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        try {
            Room room = roomBO.findById(id);
            if (room == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }

            HttpSession session = request.getSession(false);
            User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
            boolean canManage = currentUser != null
                && (currentUser.isAdmin() || currentUser.getId() == room.getOwnerId());

            if (!"APPROVED".equals(room.getStatus()) && !"RENTED".equals(room.getStatus()) && !canManage) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }

            roomBO.incrementViews(id);
            room.setViews(room.getViews() + 1);

            List<Room> relatedRooms = roomBO.findRelated(room.getDistrictId(), room.getId(), 4);
            List<Room> latestRooms = roomBO.findLatestPublic(5);
            List<ChatMessage> chatMessages = (currentUser != null && currentUser.getId() != room.getOwnerId() && !currentUser.isAdmin())
                    ? chatBO.findByRoomAndPeer(id, currentUser.getId())
                    : java.util.Collections.emptyList();
            int ownerRoomCount = chatBO.countOwnerActiveRooms(room.getOwnerId());

            request.setAttribute("room", room);
            request.setAttribute("relatedRooms", relatedRooms);
            request.setAttribute("latestRooms", latestRooms);
            request.setAttribute("chatMessages", chatMessages);
            request.setAttribute("ownerRoomCount", ownerRoomCount);
            request.setAttribute("canManage", canManage);
            request.getRequestDispatcher("/WEB-INF/views/room-detail.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải chi tiết phòng trọ.", e);
        }
    }
}
