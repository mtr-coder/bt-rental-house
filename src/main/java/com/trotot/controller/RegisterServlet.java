package com.trotot.controller;

import com.trotot.dao.AuditLogDAO;
import com.trotot.dao.UserDAO;
import com.trotot.model.User;
import com.trotot.security.HtmlSanitizer;
import com.trotot.security.PasswordUtil;
import java.io.IOException;
import java.sql.SQLException;
import java.util.regex.Pattern;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Đăng ký tài khoản mới (luôn gán vai trò USER, không nhận role từ client để chống Privilege Escalation).
 */
public class RegisterServlet extends HttpServlet {

    private static final Pattern USERNAME_PATTERN = Pattern.compile("^[a-zA-Z0-9_]{4,30}$");
    private static final Pattern PHONE_PATTERN = Pattern.compile("^0[0-9]{9,10}$");
    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");

    private final UserDAO userDAO = new UserDAO();
    private final AuditLogDAO auditLogDAO = new AuditLogDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = HtmlSanitizer.cleanText(request.getParameter("username"), 30);
        String fullName = HtmlSanitizer.cleanText(request.getParameter("fullName"), 100);
        String phone = HtmlSanitizer.cleanText(request.getParameter("phone"), 20);
        String email = HtmlSanitizer.cleanText(request.getParameter("email"), 120);
        String password = request.getParameter("password") != null ? request.getParameter("password") : "";
        String confirmPassword = request.getParameter("confirmPassword") != null ? request.getParameter("confirmPassword") : "";

        request.setAttribute("username", username);
        request.setAttribute("fullName", fullName);
        request.setAttribute("phone", phone);
        request.setAttribute("email", email);

        String error = validate(username, fullName, phone, email, password, confirmPassword);
        if (error != null) {
            request.setAttribute("error", error);
            request.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(request, response);
            return;
        }

        try {
            if (userDAO.existsByUsernameOrEmail(username, email)) {
                request.setAttribute("error", "Tên đăng nhập hoặc email đã tồn tại trong hệ thống.");
                request.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(request, response);
                return;
            }

            User user = new User();
            user.setUsername(username);
            user.setPasswordHash(PasswordUtil.hashPassword(password));
            user.setFullName(fullName);
            user.setPhone(phone);
            user.setEmail(email);
            user.setRole("USER");
            user.setStatus("ACTIVE");

            int newId = userDAO.create(user);
            auditLogDAO.log(newId, username, "REGISTER", "Đăng ký tài khoản thành viên mới", request.getRemoteAddr());

            request.getSession(true).setAttribute("flashSuccess",
                "Đăng ký tài khoản thành công! Bạn có thể đăng nhập ngay bây giờ.");
            response.sendRedirect(request.getContextPath() + "/login");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tạo tài khoản mới.", e);
        }
    }

    private String validate(String username, String fullName, String phone, String email,
                            String password, String confirmPassword) {
        if (!USERNAME_PATTERN.matcher(username).matches()) {
            return "Tên đăng nhập từ 4–30 ký tự, chỉ gồm chữ cái, số và dấu gạch dưới (_).";
        }
        if (fullName.length() < 2) {
            return "Vui lòng nhập họ và tên hợp lệ.";
        }
        if (!PHONE_PATTERN.matcher(phone).matches()) {
            return "Số điện thoại phải bắt đầu bằng số 0 và gồm 10–11 chữ số.";
        }
        if (!EMAIL_PATTERN.matcher(email).matches()) {
            return "Địa chỉ email không đúng định dạng.";
        }
        if (password.length() < 8) {
            return "Mật khẩu phải có tối thiểu 8 ký tự.";
        }
        if (!password.equals(confirmPassword)) {
            return "Mật khẩu nhập lại không khớp.";
        }
        return null;
    }
}
