package model.bo;

import java.sql.SQLException;
import java.util.List;
import model.bean.Booking;
import model.dao.BookingDAO;

public class BookingBO {

    private final BookingDAO bookingDAO = new BookingDAO();

    public int createBooking(Booking booking) throws SQLException {
        return bookingDAO.insert(booking);
    }

    public List<Booking> findByOwner(int ownerId) throws SQLException {
        return bookingDAO.findByOwner(ownerId);
    }

    public List<Booking> findRecent(int limit) throws SQLException {
        return bookingDAO.findRecent(limit);
    }

    public Booking findById(int id) throws SQLException {
        return bookingDAO.findById(id);
    }

    public boolean updateStatus(int id, String status) throws SQLException {
        return bookingDAO.updateStatus(id, status);
    }

    public int countAll() throws SQLException {
        return bookingDAO.countAll();
    }
}
