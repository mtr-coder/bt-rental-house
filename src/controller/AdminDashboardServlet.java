package controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import model.bean.Booking;
import model.bean.District;
import model.bean.Room;
import model.bo.BookingBO;
import model.bo.DistrictBO;
import model.bo.RoomBO;
import model.bo.UserBO;

/**
 * Trang tổng quan quản trị (ADMIN): tập trung hoàn toàn vào nghiệp vụ vận hành
 * (thống kê phòng, tin chờ duyệt, phân bố theo quận, thành viên và lịch hẹn xem phòng).
 */
public class AdminDashboardServlet extends HttpServlet {

    private final RoomBO roomBO = new RoomBO();
    private final UserBO userBO = new UserBO();
    private final DistrictBO districtBO = new DistrictBO();
    private final BookingBO bookingBO = new BookingBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            Map<String, Integer> roomStats = roomBO.getStatusStats();
            int totalUsers = userBO.countAll();
            int totalBookings = bookingBO.countAll();
            List<District> districts = districtBO.findAllWithCounts();
            List<Room> pendingRooms = roomBO.searchAdmin(null, "PENDING", null);
            List<Booking> recentBookings = bookingBO.findRecent(10);

            request.setAttribute("roomStats", roomStats);
            request.setAttribute("totalUsers", totalUsers);
            request.setAttribute("totalBookings", totalBookings);
            request.setAttribute("districts", districts);
            request.setAttribute("pendingRooms", pendingRooms);
            request.setAttribute("recentBookings", recentBookings);

            request.getRequestDispatcher("/WEB-INF/views/admin-dashboard.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải dữ liệu bảng điều khiển quản trị.", e);
        }
    }
}
