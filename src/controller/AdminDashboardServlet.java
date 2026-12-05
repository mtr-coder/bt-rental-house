package controller;

import model.dao.AppConfig;
import model.dao.ConnectionPool;
import model.bo.AuditLogBO;
import model.bo.RoomBO;
import model.bo.UserBO;
import model.bean.AuditLog;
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

    private final RoomBO roomBO = new RoomBO();
    private final UserBO userBO = new UserBO();
    private final AuditLogBO auditLogBO = new AuditLogBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            Map<String, Integer> roomStats = roomBO.getStatusStats();
            int totalUsers = userBO.countAll();
            List<AuditLog> recentLogs = auditLogBO.findRecent(15);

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
