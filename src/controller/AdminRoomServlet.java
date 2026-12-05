package controller;

import model.bo.AuditLogBO;
import model.bo.DistrictBO;
import model.bo.RoomBO;
import model.bean.Room;
import model.bean.User;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class AdminRoomServlet extends HttpServlet {

    private final RoomBO roomBO = new RoomBO();
    private final DistrictBO districtBO = new DistrictBO();
    private final AuditLogBO auditLogBO = new AuditLogBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String q = request.getParameter("q");
        String status = request.getParameter("status");
        Integer districtId = null;
        try {
            if (request.getParameter("districtId") != null && !request.getParameter("districtId").isEmpty()) {
                districtId = Integer.valueOf(request.getParameter("districtId"));
            }
        } catch (NumberFormatException ignored) {}

        try {
            List<Room> rooms = roomBO.searchAdmin(q, status, districtId);
            request.setAttribute("rooms", rooms);
            request.setAttribute("districts", districtBO.findAllWithCounts());
            request.setAttribute("q", q != null ? q : "");
            request.setAttribute("status", status != null ? status : "");
            request.setAttribute("districtId", districtId);
            request.getRequestDispatcher("/WEB-INF/views/admin-rooms.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải danh sách tin đăng quản trị.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User admin = (User) request.getSession(false).getAttribute("currentUser");
        String action = request.getParameter("action");
        int roomId;
        try {
            roomId = Integer.parseInt(request.getParameter("id"));
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/admin/rooms");
            return;
        }

        try {
            if ("approve".equals(action)) {
                roomBO.updateStatus(roomId, "APPROVED");
                auditLogBO.log(admin.getId(), admin.getUsername(), "ADMIN_APPROVE_ROOM",
                    "Duyệt hiển thị tin phòng #" + roomId, request.getRemoteAddr());
                request.getSession(false).setAttribute("flashSuccess", "Đã duyệt hiển thị tin #" + roomId + ".");
            } else if ("hide".equals(action)) {
                roomBO.updateStatus(roomId, "HIDDEN");
                auditLogBO.log(admin.getId(), admin.getUsername(), "ADMIN_HIDE_ROOM",
                    "Ẩn tin phòng #" + roomId, request.getRemoteAddr());
                request.getSession(false).setAttribute("flashSuccess", "Đã ẩn tin #" + roomId + ".");
            } else if ("rented".equals(action)) {
                roomBO.updateStatus(roomId, "RENTED");
                auditLogBO.log(admin.getId(), admin.getUsername(), "ADMIN_RENTED_ROOM",
                    "Đánh dấu đã cho thuê tin #" + roomId, request.getRemoteAddr());
                request.getSession(false).setAttribute("flashSuccess", "Đã cập nhật trạng thái đã cho thuê cho tin #" + roomId + ".");
            } else if ("delete".equals(action)) {
                roomBO.deleteRoom(roomId);
                auditLogBO.log(admin.getId(), admin.getUsername(), "ADMIN_DELETE_ROOM",
                    "Xóa tin phòng #" + roomId, request.getRemoteAddr());
                request.getSession(false).setAttribute("flashSuccess", "Đã xóa vĩnh viễn tin #" + roomId + ".");
            }
            response.sendRedirect(request.getContextPath() + "/admin/rooms");
        } catch (SQLException e) {
            throw new ServletException("Lỗi xử lý thao tác quản trị phòng.", e);
        }
    }
}
