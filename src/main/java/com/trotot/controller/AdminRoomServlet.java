package com.trotot.controller;

import com.trotot.dao.AuditLogDAO;
import com.trotot.dao.DistrictDAO;
import com.trotot.dao.RoomDAO;
import com.trotot.model.Room;
import com.trotot.model.User;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class AdminRoomServlet extends HttpServlet {

    private final RoomDAO roomDAO = new RoomDAO();
    private final DistrictDAO districtDAO = new DistrictDAO();
    private final AuditLogDAO auditLogDAO = new AuditLogDAO();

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
            List<Room> rooms = roomDAO.searchAdmin(q, status, districtId);
            request.setAttribute("rooms", rooms);
            request.setAttribute("districts", districtDAO.findAllWithCounts());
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
                roomDAO.updateStatus(roomId, "APPROVED");
                auditLogDAO.log(admin.getId(), admin.getUsername(), "ADMIN_APPROVE_ROOM",
                    "Duyệt hiển thị tin phòng #" + roomId, request.getRemoteAddr());
                request.getSession(false).setAttribute("flashSuccess", "Đã duyệt hiển thị tin #" + roomId + ".");
            } else if ("hide".equals(action)) {
                roomDAO.updateStatus(roomId, "HIDDEN");
                auditLogDAO.log(admin.getId(), admin.getUsername(), "ADMIN_HIDE_ROOM",
                    "Ẩn tin phòng #" + roomId, request.getRemoteAddr());
                request.getSession(false).setAttribute("flashSuccess", "Đã ẩn tin #" + roomId + ".");
            } else if ("rented".equals(action)) {
                roomDAO.updateStatus(roomId, "RENTED");
                auditLogDAO.log(admin.getId(), admin.getUsername(), "ADMIN_RENTED_ROOM",
                    "Đánh dấu đã cho thuê tin #" + roomId, request.getRemoteAddr());
                request.getSession(false).setAttribute("flashSuccess", "Đã cập nhật trạng thái đã cho thuê cho tin #" + roomId + ".");
            } else if ("delete".equals(action)) {
                roomDAO.deleteById(roomId);
                auditLogDAO.log(admin.getId(), admin.getUsername(), "ADMIN_DELETE_ROOM",
                    "Xóa tin phòng #" + roomId, request.getRemoteAddr());
                request.getSession(false).setAttribute("flashSuccess", "Đã xóa vĩnh viễn tin #" + roomId + ".");
            }
            response.sendRedirect(request.getContextPath() + "/admin/rooms");
        } catch (SQLException e) {
            throw new ServletException("Lỗi xử lý thao tác quản trị phòng.", e);
        }
    }
}
