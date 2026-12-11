package controller;

import model.bo.AuditLogBO;
import model.bo.UserBO;
import model.bean.User;
import model.bo.CsrfTokenUtil;
import model.bo.PasswordUtil;
import model.bo.RateLimiter;
import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Xác thực người dùng với chống Brute-Force (RateLimiter), PBKDF2 verify
 * và chống Session Fixation (hủy phiên cũ, cấp mới JSESSIONID khi đăng nhập).
 */
public class LoginServlet extends HttpServlet {

    private final UserBO userBO = new UserBO();
    private final AuditLogBO auditLogBO = new AuditLogBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("currentUser") != null) {
            response.sendRedirect(request.getContextPath() + "/home");
            return;
        }
        if ("1".equals(request.getParameter("locked"))) {
            request.setAttribute("error", "Tài khoản của bạn đã bị khóa. Vui lòng liên hệ quản trị viên.");
        }
        String next = request.getParameter("next");
        if (next != null && next.startsWith(request.getContextPath() + "/")) {
            HttpSession s = request.getSession(true);
            s.setAttribute("returnUrl", next);
            if ("chat".equals(request.getParameter("reason"))) {
                s.setAttribute("flashWarning", "Vui lòng đăng nhập để nhắn tin và lưu lại lịch sử chat với chủ phòng.");
            } else if ("saved".equals(request.getParameter("reason"))) {
                s.setAttribute("flashWarning", "Vui lòng đăng nhập để lưu và xem danh sách tin đã lưu.");
            }
        }
        request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String ip = getClientIp(request);
        String username = request.getParameter("username") != null ? request.getParameter("username").trim() : "";
        String password = request.getParameter("password") != null ? request.getParameter("password") : "";

        if (RateLimiter.isBlocked(ip)) {
            auditLogBO.log(null, username.isEmpty() ? "GUEST" : username, "LOGIN_BLOCKED",
                "IP bị tạm khóa do vượt quá số lần đăng nhập sai", ip);
            request.setAttribute("error", "Bạn đã nhập sai quá nhiều lần. Vui lòng thử lại sau 5 phút.");
            request.setAttribute("username", username);
            request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
            return;
        }

        if (username.isEmpty() || password.isEmpty()) {
            request.setAttribute("error", "Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu.");
            request.setAttribute("username", username);
            request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
            return;
        }

        try {
            User user = userBO.findByUsername(username);
            if (user == null || !PasswordUtil.verifyPassword(password, user.getPasswordHash())) {
                RateLimiter.recordFailure(ip);
                int remaining = RateLimiter.getRemainingAttempts(ip);
                auditLogBO.log(null, username, "LOGIN_FAILED",
                    "Sai thông tin đăng nhập (còn " + remaining + " lần thử)", ip);
                request.setAttribute("error", "Tên đăng nhập hoặc mật khẩu không chính xác."
                    + (remaining > 0 ? " (Còn " + remaining + " lần thử)" : ""));
                request.setAttribute("username", username);
                request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
                return;
            }

            if (!user.isActive()) {
                auditLogBO.log(user.getId(), user.getUsername(), "LOGIN_LOCKED",
                    "Đăng nhập bị từ chối do tài khoản bị khóa", ip);
                request.setAttribute("error", "Tài khoản này đang bị tạm khóa. Vui lòng liên hệ quản trị viên.");
                request.setAttribute("username", username);
                request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
                return;
            }

            // Đăng nhập thành công -> Xóa bộ đếm rate limit
            RateLimiter.clear(ip);

            // Chống Session Fixation: lưu returnUrl trước khi hủy session cũ
            HttpSession oldSession = request.getSession(false);
            String returnUrl = (oldSession != null) ? (String) oldSession.getAttribute("returnUrl") : null;
            if (oldSession != null) {
                oldSession.invalidate();
            }

            HttpSession newSession = request.getSession(true);
            newSession.setMaxInactiveInterval(30 * 60); // 30 phút
            newSession.setAttribute("currentUser", user);
            CsrfTokenUtil.getOrCreateToken(newSession);

            auditLogBO.log(user.getId(), user.getUsername(), "LOGIN_SUCCESS",
                "Đăng nhập thành công với vai trò " + user.getRole(), ip);

            // Chỉ redirect nội bộ (chống Open Redirect)
            if (returnUrl != null && returnUrl.startsWith(request.getContextPath() + "/")) {
                response.sendRedirect(returnUrl);
            } else if (user.isAdmin()) {
                response.sendRedirect(request.getContextPath() + "/admin/dashboard");
            } else {
                response.sendRedirect(request.getContextPath() + "/home");
            }
        } catch (SQLException e) {
            throw new ServletException("Lỗi hệ thống khi xác thực.", e);
        }
    }

    private String getClientIp(HttpServletRequest request) {
        String forwarded = request.getHeader("X-Forwarded-For");
        if (forwarded != null && !forwarded.isEmpty()) {
            return forwarded.split(",")[0].trim();
        }
        return request.getRemoteAddr();
    }
}
