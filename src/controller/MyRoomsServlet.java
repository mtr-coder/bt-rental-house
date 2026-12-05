package controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import model.bean.Booking;
import model.bean.Room;
import model.bean.User;
import model.bo.BookingBO;
import model.bo.RoomBO;

public class MyRoomsServlet extends HttpServlet {

    private final RoomBO roomBO = new RoomBO();
    private final BookingBO bookingBO = new BookingBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User currentUser = (User) request.getSession(false).getAttribute("currentUser");
        try {
            List<Room> rooms = roomBO.findByOwner(currentUser.getId());
            List<Booking> bookings = bookingBO.findByOwner(currentUser.getId());
            request.setAttribute("rooms", rooms);
            request.setAttribute("bookings", bookings);
            request.getRequestDispatcher("/WEB-INF/views/my-rooms.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải danh sách tin đăng của bạn.", e);
        }
    }
}
