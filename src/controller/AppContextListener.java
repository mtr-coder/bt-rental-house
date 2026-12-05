package controller;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import model.bo.UserBO;
import model.dao.AppConfig;
import model.dao.ConnectionPool;

/**
 * Khởi tạo ConnectionPool, chuẩn hóa mật khẩu băm PBKDF2 cho tài khoản mẫu
 * khi khởi động ứng dụng và giải phóng kết nối khi dừng server.
 */
public class AppContextListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        System.out.println("[TroTot] Khởi động ứng dụng trên node: " + AppConfig.getNodeId());
        ConnectionPool.getInstance();
        new UserBO().ensureSeedPasswords();
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        ConnectionPool.getInstance().shutdown();
    }
}
