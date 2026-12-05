package com.trotot.controller;

import com.trotot.dao.AuditLogDAO;
import com.trotot.dao.UserDAO;
import com.trotot.model.User;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class AdminUserServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final AuditLogDAO auditLogDAO = new AuditLogDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String q = request.getParameter("q");
        try {
            List<User> users = userDAO.findAll(q);
            request.setAttribute("users", users);
            request.setAttribute("q", q != null ? q : "");
            request.getRequestDispatcher("/WEB-INF/views/admin-users.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải danh sách tài khoản.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User admin = (User) request.getSession(false).getAttribute("currentUser");
        String action = request.getParameter("action");
        int targetId;
        try {
            targetId = Integer.parseInt(request.getParameter("id"));
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/admin/users");
            return;
        }

        if (targetId == admin.getId()) {
            request.getSession(false).setAttribute("flashWarning", "Bạn không thể tự khóa, hạ quyền hoặc xóa chính mình.");
            response.sendRedirect(request.getContextPath() + "/admin/users");
            return;
        }

        try {
            if ("toggleStatus".equals(action)) {
                User target = userDAO.findById(targetId);
                if (target != null) {
                    String nextStatus = "ACTIVE".equals(target.getStatus()) ? "LOCKED" : "ACTIVE";
                    userDAO.updateStatus(targetId, nextStatus);
                    auditLogDAO.log(admin.getId(), admin.getUsername(), "ADMIN_USER_STATUS",
                        "Đổi trạng thái tài khoản " + target.getUsername() + " -> " + nextStatus, request.getRemoteAddr());
                    request.getSession(false).setAttribute("flashSuccess",
                        "Đã cập nhật trạng thái tài khoản " + target.getUsername() + " thành " + nextStatus + ".");
                }
            } else if ("toggleRole".equals(action)) {
                User target = userDAO.findById(targetId);
                if (target != null) {
                    String nextRole = "ADMIN".equals(target.getRole()) ? "USER" : "ADMIN";
                    userDAO.updateRole(targetId, nextRole);
                    auditLogDAO.log(admin.getId(), admin.getUsername(), "ADMIN_USER_ROLE",
                        "Đổi vai trò tài khoản " + target.getUsername() + " -> " + nextRole, request.getRemoteAddr());
                    request.getSession(false).setAttribute("flashSuccess",
                        "Đã đổi vai trò tài khoản " + target.getUsername() + " sang " + nextRole + ".");
                }
            } else if ("delete".equals(action)) {
                User target = userDAO.findById(targetId);
                if (target != null) {
                    userDAO.deleteById(targetId);
                    auditLogDAO.log(admin.getId(), admin.getUsername(), "ADMIN_DELETE_USER",
                        "Xóa tài khoản " + target.getUsername(), request.getRemoteAddr());
                    request.getSession(false).setAttribute("flashSuccess",
                        "Đã xóa tài khoản " + target.getUsername() + ".");
                }
            }
            response.sendRedirect(request.getContextPath() + "/admin/users");
        } catch (SQLException e) {
            throw new ServletException("Lỗi quản lý tài khoản.", e);
        }
    }
}
