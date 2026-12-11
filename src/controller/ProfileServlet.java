package controller;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.sql.SQLException;
import java.util.Arrays;
import java.util.List;
import java.util.UUID;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;
import model.bean.User;
import model.bo.AuditLogBO;
import model.bo.HtmlSanitizer;
import model.bo.PasswordUtil;
import model.bo.UserBO;

@MultipartConfig(
    fileSizeThreshold = 1024 * 512,
    maxFileSize = 5 * 1024 * 1024,
    maxRequestSize = 6 * 1024 * 1024
)
public class ProfileServlet extends HttpServlet {

    private static final List<String> ALLOWED_EXT = Arrays.asList(".jpg", ".jpeg", ".png", ".webp");
    private final UserBO userBO = new UserBO();
    private final AuditLogBO auditLogBO = new AuditLogBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");
        try {
            if ("changePassword".equals(action)) {
                handleChangePassword(request, response, session, currentUser);
            } else {
                handleUpdateInfo(request, response, session, currentUser);
            }
        } catch (SQLException e) {
            throw new ServletException("Lỗi cập nhật thông tin tài khoản.", e);
        }
    }

    private void handleUpdateInfo(HttpServletRequest request, HttpServletResponse response,
                                  HttpSession session, User currentUser)
            throws IOException, ServletException, SQLException {
        String fullName = HtmlSanitizer.cleanText(request.getParameter("fullName"), 100);
        String phone = HtmlSanitizer.cleanText(request.getParameter("phone"), 20);
        String email = HtmlSanitizer.cleanText(request.getParameter("email"), 120);
        String avatarUrl = currentUser.getAvatarUrl() != null ? currentUser.getAvatarUrl() : "";

        if (fullName.isEmpty() || !phone.matches("0[0-9]{9,10}") || !email.contains("@")) {
            session.setAttribute("flashWarning", "Vui lòng nhập đầy đủ họ tên, số điện thoại (10-11 số) và email hợp lệ.");
            response.sendRedirect(request.getContextPath() + "/user/profile");
            return;
        }

        if (userBO.existsEmailForOtherUser(email, currentUser.getId())) {
            session.setAttribute("flashWarning", "Email này đã được tài khoản khác sử dụng.");
            response.sendRedirect(request.getContextPath() + "/user/profile");
            return;
        }

        Part filePart = request.getPart("avatarFile");
        if (filePart != null && filePart.getSize() > 0) {
            String submitted = filePart.getSubmittedFileName();
            String ext = "";
            if (submitted != null && submitted.lastIndexOf('.') >= 0) {
                ext = submitted.substring(submitted.lastIndexOf('.')).toLowerCase();
            }
            if (!ALLOWED_EXT.contains(ext)) {
                session.setAttribute("flashWarning", "Chỉ hỗ trợ ảnh JPG, PNG hoặc WEBP.");
                response.sendRedirect(request.getContextPath() + "/user/profile");
                return;
            }
            String fileName = "avatar-" + currentUser.getId() + "-" + UUID.randomUUID().toString().substring(0, 8) + ext;
            String uploadDirPath = getServletContext().getRealPath("/uploads/avatars");
            if (uploadDirPath != null) {
                File dir = new File(uploadDirPath);
                if (!dir.exists()) dir.mkdirs();
                File dest = new File(dir, fileName);
                try (InputStream in = filePart.getInputStream()) {
                    Files.copy(in, dest.toPath(), StandardCopyOption.REPLACE_EXISTING);
                }
                avatarUrl = request.getContextPath() + "/uploads/avatars/" + fileName;
            }
        }

        userBO.updateProfile(currentUser.getId(), fullName, phone, email, avatarUrl);
        User refreshed = userBO.findById(currentUser.getId());
        if (refreshed != null) {
            session.setAttribute("currentUser", refreshed);
        }
        auditLogBO.log(currentUser.getId(), currentUser.getUsername(), "PROFILE_UPDATE",
                "Cập nhật thông tin cá nhân", request.getRemoteAddr());
        session.setAttribute("flashSuccess", "Đã cập nhật thông tin tài khoản.");
        response.sendRedirect(request.getContextPath() + "/user/profile");
    }

    private void handleChangePassword(HttpServletRequest request, HttpServletResponse response,
                                      HttpSession session, User currentUser)
            throws IOException, SQLException {
        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        User dbUser = userBO.findById(currentUser.getId());
        if (dbUser == null || currentPassword == null
                || !PasswordUtil.verifyPassword(currentPassword, dbUser.getPasswordHash())) {
            session.setAttribute("flashWarning", "Mật khẩu hiện tại không chính xác.");
            response.sendRedirect(request.getContextPath() + "/user/profile");
            return;
        }
        if (newPassword == null || newPassword.length() < 8) {
            session.setAttribute("flashWarning", "Mật khẩu mới phải có ít nhất 8 ký tự.");
            response.sendRedirect(request.getContextPath() + "/user/profile");
            return;
        }
        if (!newPassword.equals(confirmPassword)) {
            session.setAttribute("flashWarning", "Xác nhận mật khẩu mới không khớp.");
            response.sendRedirect(request.getContextPath() + "/user/profile");
            return;
        }

        userBO.resetPassword(currentUser.getId(), newPassword);
        auditLogBO.log(currentUser.getId(), currentUser.getUsername(), "PASSWORD_CHANGE",
                "Đổi mật khẩu tài khoản", request.getRemoteAddr());
        session.setAttribute("flashSuccess", "Đã đổi mật khẩu thành công.");
        response.sendRedirect(request.getContextPath() + "/user/profile");
    }
}
