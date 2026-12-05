package com.trotot.listener;

import com.trotot.config.AppConfig;
import com.trotot.config.ConnectionPool;
import com.trotot.dao.UserDAO;
import com.trotot.model.User;
import com.trotot.security.PasswordUtil;
import java.sql.SQLException;
import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;

/**
 * Khởi tạo ConnectionPool, chuẩn hóa mật khẩu băm PBKDF2 cho tài khoản mẫu
 * khi khởi động ứng dụng và giải phóng kết nối khi dừng server.
 */
public class AppContextListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        System.out.println("[TroTot] Khởi động ứng dụng trên node: " + AppConfig.getNodeId());
        ConnectionPool.getInstance();
        ensureSeedPasswords();
    }

    private void ensureSeedPasswords() {
        UserDAO userDAO = new UserDAO();
        try {
            User admin = userDAO.findByUsername("admin");
            if (admin != null && "SEED_ADMIN".equals(admin.getPasswordHash())) {
                userDAO.updatePasswordHash(admin.getId(), PasswordUtil.hashPassword("Admin@123"));
            }
            for (String u : new String[]{"chutro1", "chutro2"}) {
                User user = userDAO.findByUsername(u);
                if (user != null && "SEED_USER".equals(user.getPasswordHash())) {
                    userDAO.updatePasswordHash(user.getId(), PasswordUtil.hashPassword("User@123"));
                }
            }
        } catch (SQLException e) {
            System.err.println("[TroTot] Lỗi chuẩn hóa mật khẩu mẫu: " + e.getMessage());
        }
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        ConnectionPool.getInstance().shutdown();
    }
}
