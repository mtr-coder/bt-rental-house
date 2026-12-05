package controller;

import model.bo.AuditLogBO;
import model.bo.UserBO;
import model.bean.User;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class AdminUserServlet extends HttpServlet {

    private final UserBO userBO = new UserBO();
    private final AuditLogBO auditLogBO = new AuditLogBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String q = request.getParameter("q");
        try {
            List<User> users = userBO.findAll(q);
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
                String change = userBO.toggleStatus(targetId);
                if (change != null) {
                    auditLogBO.log(admin.getId(), admin.getUsername(), "ADMIN_USER_STATUS",
                        "Đổi trạng thái tài khoản " + change, request.getRemoteAddr());
                    request.getSession(false).setAttribute("flashSuccess",
                        "Đã cập nhật trạng thái tài khoản " + change + ".");
                }
            } else if ("toggleRole".equals(action)) {
                String change = userBO.toggleRole(targetId);
                if (change != null) {
                    auditLogBO.log(admin.getId(), admin.getUsername(), "ADMIN_USER_ROLE",
                        "Đổi vai trò tài khoản " + change, request.getRemoteAddr());
                    request.getSession(false).setAttribute("flashSuccess",
                        "Đã đổi vai trò tài khoản " + change + ".");
                }
            } else if ("delete".equals(action)) {
                String deletedUsername = userBO.deleteUser(targetId);
                if (deletedUsername != null) {
                    auditLogBO.log(admin.getId(), admin.getUsername(), "ADMIN_DELETE_USER",
                        "Xóa tài khoản " + deletedUsername, request.getRemoteAddr());
                    request.getSession(false).setAttribute("flashSuccess",
                        "Đã xóa tài khoản " + deletedUsername + ".");
                }
            }
            response.sendRedirect(request.getContextPath() + "/admin/users");
        } catch (SQLException e) {
            throw new ServletException("Lỗi quản lý tài khoản.", e);
        }
    }
}
