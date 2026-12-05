package com.trotot.dao;

import com.trotot.config.ConnectionPool;
import com.trotot.model.District;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class DistrictDAO {

    public List<District> findAllWithCounts() throws SQLException {
        String sql = "SELECT d.id, d.name, d.city, "
                   + "  (SELECT COUNT(*) FROM rooms r WHERE r.district_id = d.id AND r.status = 'APPROVED') AS room_count "
                   + "FROM districts d ORDER BY d.name ASC";
        List<District> list = new ArrayList<>();
        try (Connection conn = ConnectionPool.getInstance().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                District d = new District();
                d.setId(rs.getInt("id"));
                d.setName(rs.getString("name"));
                d.setCity(rs.getString("city"));
                d.setRoomCount(rs.getInt("room_count"));
                list.add(d);
            }
        }
        return list;
    }
}
