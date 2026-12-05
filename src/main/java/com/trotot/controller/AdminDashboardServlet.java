package com.trotot.controller;

import com.trotot.config.AppConfig;
import com.trotot.config.ConnectionPool;
import com.trotot.dao.AuditLogDAO;
import com.trotot.dao.RoomDAO;
import com.trotot.dao.UserDAO;
import com.trotot.model.AuditLog;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Trang tổng quan quản trị (ADMIN): thống kê phòng, tài khoản, giám sát Connection Pool
 * thời gian thực, Node cân bằng tải hiện tại và Nhật ký bảo mật (Audit Logs).
 */
public class AdminDashboardServlet extends HttpServlet {

    private final RoomDAO roomDAO = new RoomDAO();
    private final UserDAO userDAO = new UserDAO();
    private final AuditLogDAO auditLogDAO = new AuditLogDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            Map<String, Integer> roomStats = roomDAO.getStatusStats();
            int totalUsers = userDAO.countAll();
            List<AuditLog> recentLogs = auditLogDAO.findRecent(15);

            ConnectionPool pool = ConnectionPool.getInstance();

            request.setAttribute("roomStats", roomStats);
            request.setAttribute("totalUsers", totalUsers);
            request.setAttribute("recentLogs", recentLogs);
            request.setAttribute("pool", pool);
            request.setAttribute("nodeId", AppConfig.getNodeId());
            request.setAttribute("jvmMemoryUsedMb",
                (Runtime.getRuntime().totalMemory() - Runtime.getRuntime().freeMemory()) / (1024 * 1024));
            request.setAttribute("jvmMemoryMaxMb", Runtime.getRuntime().maxMemory() / (1024 * 1024));

            request.getRequestDispatcher("/WEB-INF/views/admin-dashboard.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải dữ liệu bảng điều khiển quản trị.", e);
        }
    }
}
