package model.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import model.bean.ChatMessage;

public class ChatDAO {

    public int insert(ChatMessage msg) throws SQLException {
        String sql = "INSERT INTO chat_messages (room_id, owner_id, peer_user_id, sender_user_id, sender_name, sender_phone, sender_role, message) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, msg.getRoomId());
            ps.setInt(2, msg.getOwnerId());
            ps.setInt(3, msg.getPeerUserId());
            ps.setInt(4, msg.getSenderUserId() != null ? msg.getSenderUserId() : msg.getPeerUserId());
            ps.setString(5, msg.getSenderName());
            ps.setString(6, msg.getSenderPhone() == null ? "" : msg.getSenderPhone());
            ps.setString(7, msg.getSenderRole());
            ps.setString(8, msg.getMessage());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    public List<ChatMessage> findByRoomAndPeer(int roomId, int peerUserId, int limit) throws SQLException {
        String sql = "SELECT c.*, r.title AS room_title "
                   + "FROM chat_messages c "
                   + "JOIN rooms r ON c.room_id = r.id "
                   + "WHERE c.room_id = ? AND c.peer_user_id = ? "
                   + "ORDER BY c.created_at ASC, c.id ASC "
                   + "LIMIT ?";
        List<ChatMessage> list = new ArrayList<>();
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            ps.setInt(2, peerUserId);
            ps.setInt(3, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<Map<String, Object>> findThreadsAll() throws SQLException {
        String sql = "SELECT r.id AS room_id, r.owner_id, c.peer_user_id, r.title AS room_title, r.contact_name AS owner_name, "
                   + "u.full_name AS tenant_name, "
                   + "COUNT(c.id) AS msg_count, MAX(c.created_at) AS last_time, "
                   + "(SELECT c2.message FROM chat_messages c2 WHERE c2.room_id = r.id AND c2.peer_user_id = c.peer_user_id "
                   + " ORDER BY c2.created_at DESC, c2.id DESC LIMIT 1) AS last_message "
                   + "FROM chat_messages c "
                   + "JOIN rooms r ON c.room_id = r.id "
                   + "JOIN users u ON c.peer_user_id = u.id "
                   + "GROUP BY r.id, r.owner_id, c.peer_user_id, r.title, r.contact_name, u.full_name "
                   + "ORDER BY last_time DESC LIMIT 40";
        return queryThreads(sql, null);
    }

    public List<Map<String, Object>> findThreadsByUser(int userId) throws SQLException {
        String sql = "SELECT r.id AS room_id, r.owner_id, c.peer_user_id, r.title AS room_title, r.contact_name AS owner_name, "
                   + "u.full_name AS tenant_name, "
                   + "COUNT(c.id) AS msg_count, MAX(c.created_at) AS last_time, "
                   + "(SELECT c2.message FROM chat_messages c2 WHERE c2.room_id = r.id AND c2.peer_user_id = c.peer_user_id "
                   + " ORDER BY c2.created_at DESC, c2.id DESC LIMIT 1) AS last_message "
                   + "FROM chat_messages c "
                   + "JOIN rooms r ON c.room_id = r.id "
                   + "JOIN users u ON c.peer_user_id = u.id "
                   + "WHERE c.owner_id = ? OR c.peer_user_id = ? "
                   + "GROUP BY r.id, r.owner_id, c.peer_user_id, r.title, r.contact_name, u.full_name "
                   + "ORDER BY last_time DESC LIMIT 40";
        return queryThreads(sql, ps -> {
            ps.setInt(1, userId);
            ps.setInt(2, userId);
        });
    }

    public Map<String, Object> findEmptyRoomThread(int roomId, int viewerId, String viewerName) throws SQLException {
        String sql = "SELECT r.id AS room_id, r.owner_id, r.title AS room_title, r.contact_name AS owner_name "
                   + "FROM rooms r WHERE r.id = ? LIMIT 1";
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("roomId", rs.getInt("room_id"));
                    row.put("ownerId", rs.getInt("owner_id"));
                    row.put("peerUserId", viewerId);
                    row.put("roomTitle", rs.getString("room_title"));
                    row.put("ownerName", rs.getString("owner_name"));
                    row.put("tenantName", viewerName);
                    row.put("msgCount", 0);
                    row.put("lastTime", null);
                    row.put("lastMessage", null);
                    return row;
                }
            }
        }
        return null;
    }

    public int countByOwnerId(int ownerId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM rooms WHERE owner_id = ? AND status IN ('APPROVED', 'RENTED')";
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, ownerId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 1;
    }

    private interface ParamSetter {
        void apply(PreparedStatement ps) throws SQLException;
    }

    private List<Map<String, Object>> queryThreads(String sql, ParamSetter setter) throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (setter != null) {
                setter.apply(ps);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("roomId", rs.getInt("room_id"));
                    row.put("ownerId", rs.getInt("owner_id"));
                    row.put("peerUserId", rs.getInt("peer_user_id"));
                    row.put("roomTitle", rs.getString("room_title"));
                    row.put("ownerName", rs.getString("owner_name"));
                    row.put("tenantName", rs.getString("tenant_name"));
                    row.put("msgCount", rs.getInt("msg_count"));
                    row.put("lastTime", rs.getTimestamp("last_time"));
                    row.put("lastMessage", rs.getString("last_message"));
                    list.add(row);
                }
            }
        }
        return list;
    }

    private ChatMessage mapRow(ResultSet rs) throws SQLException {
        ChatMessage m = new ChatMessage();
        m.setId(rs.getInt("id"));
        m.setRoomId(rs.getInt("room_id"));
        m.setRoomTitle(rs.getString("room_title"));
        m.setOwnerId(rs.getInt("owner_id"));
        m.setPeerUserId(rs.getInt("peer_user_id"));
        int uid = rs.getInt("sender_user_id");
        m.setSenderUserId(rs.wasNull() ? null : uid);
        m.setSenderName(rs.getString("sender_name"));
        m.setSenderPhone(rs.getString("sender_phone"));
        m.setSenderRole(rs.getString("sender_role"));
        m.setMessage(rs.getString("message"));
        m.setCreatedAt(rs.getTimestamp("created_at"));
        return m;
    }
}
