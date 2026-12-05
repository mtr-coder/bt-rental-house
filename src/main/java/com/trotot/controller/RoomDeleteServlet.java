package com.trotot.controller;

import com.trotot.dao.AuditLogDAO;
import com.trotot.dao.RoomDAO;
import com.trotot.model.Room;
import com.trotot.model.User;
import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Xóa tin phòng trọ (chỉ POST + CSRF + kiểm tra quyền sở hữu chống IDOR).
 */
public class RoomDeleteServlet extends HttpServlet {

    private final RoomDAO roomDAO = new RoomDAO();
    private final AuditLogDAO auditLogDAO = new AuditLogDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User currentUser = (User) request.getSession(false).getAttribute("currentUser");
        int id;
        try {
            id = Integer.parseInt(request.getParameter("id"));
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/user/my-rooms");
            return;
        }

        try {
            Room room = roomDAO.findById(id);
            if (room == null) {
                response.sendRedirect(request.getContextPath() + "/user/my-rooms");
                return;
            }
            if (!currentUser.isAdmin() && room.getOwnerId() != currentUser.getId()) {
                auditLogDAO.log(currentUser.getId(), currentUser.getUsername(), "IDOR_BLOCKED",
                    "Cố gắng xóa trái phép phòng #" + id, request.getRemoteAddr());
                request.setAttribute("errorCode", 403);
                request.setAttribute("errorTitle", "Không có quyền xóa tin");
                request.setAttribute("errorMessage", "Bạn không có quyền xóa tin đăng của người khác.");
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                request.getRequestDispatcher("/WEB-INF/views/error.jsp").forward(request, response);
                return;
            }

            roomDAO.deleteById(id);
            auditLogDAO.log(currentUser.getId(), currentUser.getUsername(), "ROOM_DELETE",
                "Xóa phòng trọ #" + id + ": " + room.getTitle(), request.getRemoteAddr());

            request.getSession(false).setAttribute("flashSuccess", "Đã xóa tin phòng trọ #" + id + ".");
            String from = request.getParameter("from");
            if (currentUser.isAdmin() && "admin".equals(from)) {
                response.sendRedirect(request.getContextPath() + "/admin/rooms");
            } else {
                response.sendRedirect(request.getContextPath() + "/user/my-rooms");
            }
        } catch (SQLException e) {
            throw new ServletException("Lỗi xóa tin phòng trọ.", e);
        }
    }
}
