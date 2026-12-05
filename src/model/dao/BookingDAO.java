package model.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.bean.Booking;

public class BookingDAO {

    private static final String BASE_SELECT =
        "SELECT b.id, b.room_id, r.title AS room_title, r.owner_id, b.visitor_name, b.visitor_phone, "
      + "b.visit_date, b.guests, b.note, b.status, b.created_at "
      + "FROM bookings b JOIN rooms r ON b.room_id = r.id ";

    public int insert(Booking b) throws SQLException {
        String sql = "INSERT INTO bookings (room_id, visitor_name, visitor_phone, visit_date, guests, note, status) "
                   + "VALUES (?, ?, ?, ?, ?, ?, 'PENDING')";
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, b.getRoomId());
            ps.setString(2, b.getVisitorName());
            ps.setString(3, b.getVisitorPhone());
            ps.setDate(4, b.getVisitDate());
            ps.setInt(5, b.getGuests());
            ps.setString(6, b.getNote());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                return keys.next() ? keys.getInt(1) : -1;
            }
        }
    }

    public List<Booking> findByOwner(int ownerId) throws SQLException {
        String sql = BASE_SELECT + " WHERE r.owner_id = ? ORDER BY b.created_at DESC";
        List<Booking> list = new ArrayList<>();
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, ownerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<Booking> findRecent(int limit) throws SQLException {
        String sql = BASE_SELECT + " ORDER BY b.created_at DESC LIMIT ?";
        List<Booking> list = new ArrayList<>();
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public Booking findById(int id) throws SQLException {
        String sql = BASE_SELECT + " WHERE b.id = ? LIMIT 1";
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public boolean updateStatus(int id, String status) throws SQLException {
        String sql = "UPDATE bookings SET status = ? WHERE id = ?";
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        }
    }

    public int countAll() throws SQLException {
        String sql = "SELECT COUNT(*) FROM bookings";
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    private Booking mapRow(ResultSet rs) throws SQLException {
        Booking b = new Booking();
        b.setId(rs.getInt("id"));
        b.setRoomId(rs.getInt("room_id"));
        b.setRoomTitle(rs.getString("room_title"));
        b.setOwnerId(rs.getInt("owner_id"));
        b.setVisitorName(rs.getString("visitor_name"));
        b.setVisitorPhone(rs.getString("visitor_phone"));
        b.setVisitDate(rs.getDate("visit_date"));
        b.setGuests(rs.getInt("guests"));
        b.setNote(rs.getString("note"));
        b.setStatus(rs.getString("status"));
        b.setCreatedAt(rs.getTimestamp("created_at"));
        return b;
    }
}
