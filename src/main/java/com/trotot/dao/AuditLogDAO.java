package com.trotot.dao;

import com.trotot.config.AppConfig;
import com.trotot.config.ConnectionPool;
import com.trotot.model.AuditLog;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

public class AuditLogDAO {

    public void log(Integer userId, String username, String action, String detail, String ipAddress) {
        String sql = "INSERT INTO audit_logs (user_id, username, action, detail, ip_address, node_id) "
                   + "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (userId != null) {
                ps.setInt(1, userId);
            } else {
                ps.setNull(1, Types.INTEGER);
            }
            ps.setString(2, username != null ? username : "GUEST");
            ps.setString(3, action);
            ps.setString(4, detail != null && detail.length() > 490 ? detail.substring(0, 490) : detail);
            ps.setString(5, ipAddress != null ? ipAddress : "unknown");
            ps.setString(6, AppConfig.getNodeId());
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("[AuditLogDAO] Không thể ghi log: " + e.getMessage());
        }
    }

    public List<AuditLog> findRecent(int limit) throws SQLException {
        String sql = "SELECT id, user_id, username, action, detail, ip_address, node_id, created_at "
                   + "FROM audit_logs ORDER BY id DESC LIMIT ?";
        List<AuditLog> list = new ArrayList<>();
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    AuditLog log = new AuditLog();
                    log.setId(rs.getInt("id"));
                    int uid = rs.getInt("user_id");
                    log.setUserId(rs.wasNull() ? null : uid);
                    log.setUsername(rs.getString("username"));
                    log.setAction(rs.getString("action"));
                    log.setDetail(rs.getString("detail"));
                    log.setIpAddress(rs.getString("ip_address"));
                    log.setNodeId(rs.getString("node_id"));
                    log.setCreatedAt(rs.getTimestamp("created_at"));
                    list.add(log);
                }
            }
        }
        return list;
    }
}
