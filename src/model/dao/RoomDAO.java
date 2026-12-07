package model.dao;

import model.bean.Room;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class RoomDAO {

    private static final String BASE_SELECT =
        "SELECT r.id, r.title, r.description, r.price, r.area, r.address, "
      + "r.district_id, d.name AS district_name, r.room_type, r.amenities, "
      + "r.image_url, r.gallery_urls, r.contact_name, r.contact_phone, r.status, r.views, "
      + "r.owner_id, u.full_name AS owner_name, u.avatar_url AS owner_avatar, r.created_at, r.updated_at "
      + "FROM rooms r "
      + "JOIN districts d ON r.district_id = d.id "
      + "JOIN users u ON r.owner_id = u.id ";

    public List<Room> searchPublic(String keyword, Integer districtId, String roomType,
                                   Long minPrice, Long maxPrice, Double minArea, Double maxArea,
                                   String sort, int page, int pageSize) throws SQLException {
        StringBuilder sql = new StringBuilder(BASE_SELECT).append(" WHERE r.status = 'APPROVED'");
        List<Object> params = new ArrayList<>();
        appendFilters(sql, params, keyword, districtId, roomType, minPrice, maxPrice, minArea, maxArea);

        // Whitelist ORDER BY chống SQL Injection
        String orderBy;
        if ("price_asc".equals(sort)) {
            orderBy = " ORDER BY r.price ASC, r.created_at DESC";
        } else if ("price_desc".equals(sort)) {
            orderBy = " ORDER BY r.price DESC, r.created_at DESC";
        } else if ("area_desc".equals(sort)) {
            orderBy = " ORDER BY r.area DESC, r.created_at DESC";
        } else if ("views_desc".equals(sort)) {
            orderBy = " ORDER BY r.views DESC, r.created_at DESC";
        } else {
            orderBy = " ORDER BY r.created_at DESC, r.id DESC";
        }
        sql.append(orderBy).append(" LIMIT ? OFFSET ?");
        params.add(pageSize);
        params.add((page - 1) * pageSize);

        List<Room> list = new ArrayList<>();
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            bindParams(ps, params);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public int countPublic(String keyword, Integer districtId, String roomType,
                           Long minPrice, Long maxPrice, Double minArea, Double maxArea) throws SQLException {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM rooms r WHERE r.status = 'APPROVED'");
        List<Object> params = new ArrayList<>();
        appendFilters(sql, params, keyword, districtId, roomType, minPrice, maxPrice, minArea, maxArea);

        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            bindParams(ps, params);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    public List<Room> searchAdmin(String keyword, String status, Integer districtId) throws SQLException {
        StringBuilder sql = new StringBuilder(BASE_SELECT).append(" WHERE 1=1");
        List<Object> params = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND (r.title LIKE ? OR r.address LIKE ? OR u.full_name LIKE ? OR r.contact_phone LIKE ?)");
            String pat = "%" + keyword.trim() + "%";
            params.add(pat);
            params.add(pat);
            params.add(pat);
            params.add(pat);
        }
        if (status != null && !status.trim().isEmpty()) {
            sql.append(" AND r.status = ?");
            params.add(status.trim());
        }
        if (districtId != null && districtId > 0) {
            sql.append(" AND r.district_id = ?");
            params.add(districtId);
        }
        sql.append(" ORDER BY FIELD(r.status, 'PENDING', 'APPROVED', 'RENTED', 'HIDDEN'), r.created_at DESC");

        List<Room> list = new ArrayList<>();
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            bindParams(ps, params);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<Room> findByOwner(int ownerId) throws SQLException {
        String sql = BASE_SELECT + " WHERE r.owner_id = ? ORDER BY r.created_at DESC";
        List<Room> list = new ArrayList<>();
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, ownerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public Room findById(int id) throws SQLException {
        String sql = BASE_SELECT + " WHERE r.id = ? LIMIT 1";
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public List<Room> findLatestPublic(int limit) throws SQLException {
        String sql = BASE_SELECT + " WHERE r.status = 'APPROVED' ORDER BY r.created_at DESC, r.id DESC LIMIT ?";
        List<Room> list = new ArrayList<>();
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<Room> findRelated(int districtId, int excludeRoomId, int limit) throws SQLException {
        String sql = BASE_SELECT
                   + " WHERE r.status = 'APPROVED' AND r.district_id = ? AND r.id <> ? "
                   + " ORDER BY r.created_at DESC LIMIT ?";
        List<Room> list = new ArrayList<>();
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, districtId);
            ps.setInt(2, excludeRoomId);
            ps.setInt(3, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public void incrementViews(int roomId) throws SQLException {
        String sql = "UPDATE rooms SET views = views + 1 WHERE id = ?";
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            ps.executeUpdate();
        }
    }

    public int insert(Room room) throws SQLException {
        String sql = "INSERT INTO rooms (title, description, price, area, address, district_id, room_type, "
                   + "amenities, image_url, gallery_urls, contact_name, contact_phone, status, owner_id) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, room.getTitle());
            ps.setString(2, room.getDescription());
            ps.setLong(3, room.getPrice());
            ps.setDouble(4, room.getArea());
            ps.setString(5, room.getAddress());
            ps.setInt(6, room.getDistrictId());
            ps.setString(7, room.getRoomType());
            ps.setString(8, room.getAmenities());
            ps.setString(9, room.getImageUrl());
            ps.setString(10, room.getGalleryUrls() != null ? room.getGalleryUrls() : "");
            ps.setString(11, room.getContactName());
            ps.setString(12, room.getContactPhone());
            ps.setString(13, room.getStatus());
            ps.setInt(14, room.getOwnerId());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                return keys.next() ? keys.getInt(1) : -1;
            }
        }
    }

    public boolean update(Room room) throws SQLException {
        String sql = "UPDATE rooms SET title = ?, description = ?, price = ?, area = ?, address = ?, "
                   + "district_id = ?, room_type = ?, amenities = ?, image_url = ?, gallery_urls = ?, "
                   + "contact_name = ?, contact_phone = ?, status = ? "
                   + "WHERE id = ?";
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, room.getTitle());
            ps.setString(2, room.getDescription());
            ps.setLong(3, room.getPrice());
            ps.setDouble(4, room.getArea());
            ps.setString(5, room.getAddress());
            ps.setInt(6, room.getDistrictId());
            ps.setString(7, room.getRoomType());
            ps.setString(8, room.getAmenities());
            ps.setString(9, room.getImageUrl());
            ps.setString(10, room.getGalleryUrls() != null ? room.getGalleryUrls() : "");
            ps.setString(11, room.getContactName());
            ps.setString(12, room.getContactPhone());
            ps.setString(13, room.getStatus());
            ps.setInt(14, room.getId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean updateStatus(int roomId, String status) throws SQLException {
        String sql = "UPDATE rooms SET status = ? WHERE id = ?";
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, roomId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean deleteById(int roomId) throws SQLException {
        String sql = "DELETE FROM rooms WHERE id = ?";
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, roomId);
            return ps.executeUpdate() > 0;
        }
    }

    public Map<String, Integer> getStatusStats() throws SQLException {
        Map<String, Integer> map = new HashMap<>();
        map.put("TOTAL", 0);
        map.put("APPROVED", 0);
        map.put("PENDING", 0);
        map.put("RENTED", 0);
        map.put("HIDDEN", 0);

        String sql = "SELECT status, COUNT(*) AS cnt FROM rooms GROUP BY status";
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            int total = 0;
            while (rs.next()) {
                String st = rs.getString("status");
                int cnt = rs.getInt("cnt");
                map.put(st, cnt);
                total += cnt;
            }
            map.put("TOTAL", total);
        }
        return map;
    }

    private void appendFilters(StringBuilder sql, List<Object> params,
                               String keyword, Integer districtId, String roomType,
                               Long minPrice, Long maxPrice, Double minArea, Double maxArea) {
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND (r.title LIKE ? OR r.address LIKE ? OR r.description LIKE ? OR r.amenities LIKE ?)");
            String pat = "%" + keyword.trim() + "%";
            params.add(pat);
            params.add(pat);
            params.add(pat);
            params.add(pat);
        }
        if (districtId != null && districtId > 0) {
            sql.append(" AND r.district_id = ?");
            params.add(districtId);
        }
        if (roomType != null && !roomType.trim().isEmpty()) {
            sql.append(" AND r.room_type = ?");
            params.add(roomType.trim());
        }
        if (minPrice != null && minPrice > 0) {
            sql.append(" AND r.price >= ?");
            params.add(minPrice);
        }
        if (maxPrice != null && maxPrice > 0) {
            sql.append(" AND r.price <= ?");
            params.add(maxPrice);
        }
        if (minArea != null && minArea > 0) {
            sql.append(" AND r.area >= ?");
            params.add(minArea);
        }
        if (maxArea != null && maxArea > 0) {
            sql.append(" AND r.area <= ?");
            params.add(maxArea);
        }
    }

    private void bindParams(PreparedStatement ps, List<Object> params) throws SQLException {
        for (int i = 0; i < params.size(); i++) {
            Object val = params.get(i);
            if (val instanceof String) {
                ps.setString(i + 1, (String) val);
            } else if (val instanceof Integer) {
                ps.setInt(i + 1, (Integer) val);
            } else if (val instanceof Long) {
                ps.setLong(i + 1, (Long) val);
            } else if (val instanceof Double) {
                ps.setDouble(i + 1, (Double) val);
            }
        }
    }

    private Room mapRow(ResultSet rs) throws SQLException {
        Room r = new Room();
        r.setId(rs.getInt("id"));
        r.setTitle(rs.getString("title"));
        r.setDescription(rs.getString("description"));
        r.setPrice(rs.getLong("price"));
        r.setArea(rs.getDouble("area"));
        r.setAddress(rs.getString("address"));
        r.setDistrictId(rs.getInt("district_id"));
        r.setDistrictName(rs.getString("district_name"));
        r.setRoomType(rs.getString("room_type"));
        r.setAmenities(rs.getString("amenities"));
        r.setImageUrl(rs.getString("image_url"));
        r.setGalleryUrls(rs.getString("gallery_urls"));
        r.setContactName(rs.getString("contact_name"));
        r.setContactPhone(rs.getString("contact_phone"));
        r.setStatus(rs.getString("status"));
        r.setViews(rs.getInt("views"));
        r.setOwnerId(rs.getInt("owner_id"));
        r.setOwnerName(rs.getString("owner_name"));
        r.setOwnerAvatar(rs.getString("owner_avatar"));
        r.setCreatedAt(rs.getTimestamp("created_at"));
        r.setUpdatedAt(rs.getTimestamp("updated_at"));
        return r;
    }
}
