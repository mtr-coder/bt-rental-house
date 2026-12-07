package controller;

import model.bo.AuditLogBO;
import model.bo.DistrictBO;
import model.bo.RoomBO;
import model.bean.Room;
import model.bean.User;
import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@MultipartConfig(
    fileSizeThreshold = 1024 * 512,
    maxFileSize = 3 * 1024 * 1024,
    maxRequestSize = 15 * 1024 * 1024
)
public class RoomCreateServlet extends HttpServlet {

    private final RoomBO roomBO = new RoomBO();
    private final DistrictBO districtBO = new DistrictBO();
    private final AuditLogBO auditLogBO = new AuditLogBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User currentUser = (User) request.getSession(false).getAttribute("currentUser");
        try {
            Room draft = new Room();
            draft.setContactName(currentUser.getFullName());
            draft.setContactPhone(currentUser.getPhone());
            draft.setRoomType("PHONG_TRO");
            draft.setStatus(currentUser.isAdmin() ? "APPROVED" : "PENDING");

            request.setAttribute("room", draft);
            request.setAttribute("districts", districtBO.findAllWithCounts());
            request.setAttribute("formMode", "create");
            request.getRequestDispatcher("/WEB-INF/views/room-form.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải biểu mẫu đăng tin.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User currentUser = (User) request.getSession(false).getAttribute("currentUser");
        Room room = new Room();
        room.setOwnerId(currentUser.getId());
        room.setStatus(currentUser.isAdmin() ? "APPROVED" : "PENDING");

        String error = RoomFormHelper.populateAndValidate(request, room, currentUser.isAdmin());
        if (error != null) {
            try {
                request.setAttribute("error", error);
                request.setAttribute("room", room);
                request.setAttribute("districts", districtBO.findAllWithCounts());
                request.setAttribute("formMode", "create");
                request.getRequestDispatcher("/WEB-INF/views/room-form.jsp").forward(request, response);
                return;
            } catch (SQLException e) {
                throw new ServletException(e);
            }
        }

        try {
            int newId = roomBO.createRoom(room);
            auditLogBO.log(currentUser.getId(), currentUser.getUsername(), "ROOM_CREATE",
                "Đăng tin phòng trọ #" + newId + ": " + room.getTitle(), request.getRemoteAddr());

            String msg = currentUser.isAdmin()
                ? "Đăng tin phòng trọ thành công và đã hiển thị ngay!"
                : "Đăng tin thành công! Tin của bạn đang chờ quản trị viên duyệt hiển thị.";
            request.getSession(false).setAttribute("flashSuccess", msg);
            response.sendRedirect(request.getContextPath() + "/user/my-rooms");
        } catch (SQLException e) {
            throw new ServletException("Lỗi lưu tin phòng trọ.", e);
        }
    }
}
