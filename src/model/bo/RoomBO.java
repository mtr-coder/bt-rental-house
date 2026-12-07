package model.bo;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;
import model.bean.Room;
import model.dao.RoomDAO;

/**
 * Business Object xử lý nghiệp vụ tìm kiếm, kiểm duyệt và CRUD phòng trọ.
 */
public class RoomBO {

    private final RoomDAO roomDAO = new RoomDAO();

    public List<Room> searchPublic(String keyword, Integer districtId, String roomType,
                                   Long minPrice, Long maxPrice, Double minArea, Double maxArea,
                                   String sort, int page, int pageSize) throws SQLException {
        return roomDAO.searchPublic(keyword, districtId, roomType, minPrice, maxPrice, minArea, maxArea, sort, page, pageSize);
    }

    public int countPublic(String keyword, Integer districtId, String roomType,
                           Long minPrice, Long maxPrice, Double minArea, Double maxArea) throws SQLException {
        return roomDAO.countPublic(keyword, districtId, roomType, minPrice, maxPrice, minArea, maxArea);
    }

    public List<Room> findLatestPublic(int limit) throws SQLException {
        return roomDAO.findLatestPublic(limit);
    }

    public List<Room> searchAdmin(String keyword, String status, Integer districtId) throws SQLException {
        return roomDAO.searchAdmin(keyword, status, districtId);
    }

    public List<Room> findByOwner(int ownerId) throws SQLException {
        return roomDAO.findByOwner(ownerId);
    }

    public Room findById(int id) throws SQLException {
        return roomDAO.findById(id);
    }

    public List<Room> findRelated(int districtId, int excludeRoomId, int limit) throws SQLException {
        return roomDAO.findRelated(districtId, excludeRoomId, limit);
    }

    public void incrementViews(int roomId) throws SQLException {
        roomDAO.incrementViews(roomId);
    }

    public int createRoom(Room room) throws SQLException {
        return roomDAO.insert(room);
    }

    public boolean updateRoom(Room room) throws SQLException {
        return roomDAO.update(room);
    }

    public boolean updateStatus(int roomId, String status) throws SQLException {
        return roomDAO.updateStatus(roomId, status);
    }

    public boolean deleteRoom(int roomId) throws SQLException {
        return roomDAO.deleteById(roomId);
    }

    public Map<String, Integer> getStatusStats() throws SQLException {
        return roomDAO.getStatusStats();
    }
}
