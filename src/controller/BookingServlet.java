package controller;

import java.io.IOException;
import java.sql.Date;
import java.sql.SQLException;
import java.util.regex.Pattern;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.bean.Booking;
import model.bean.Room;
import model.bean.User;
import model.bo.BookingBO;
import model.bo.HtmlSanitizer;
import model.bo.RoomBO;

/**
 * Xử lý đặt lịch xem phòng (Khách/Thành viên gửi yêu cầu) và xác nhận/hủy lịch hẹn (Chủ trọ/Admin).
 */
public class BookingServlet extends HttpServlet {

    private static final Pattern PHONE_PATTERN = Pattern.compile("^0[0-9]{9,10}$");
    private final BookingBO bookingBO = new BookingBO();
    private final RoomBO roomBO = new RoomBO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("confirm".equals(action) || "cancel".equals(action)) {
            handleStatusChange(request, response, action);
            return;
        }
        handleCreateBooking(request, response);
    }

    private void handleCreateBooking(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int roomId;
        try {
            roomId = Integer.parseInt(request.getParameter("roomId"));
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/home");
            return;
        }

        String visitorName = HtmlSanitizer.cleanText(request.getParameter("visitorName"), 100);
        String visitorPhone = HtmlSanitizer.cleanText(request.getParameter("visitorPhone"), 20);
        String visitDateStr = request.getParameter("visitDate");
        String note = HtmlSanitizer.cleanText(request.getParameter("note"), 300);
        int guests = 1;
        try {
            guests = Math.max(1, Math.min(6, Integer.parseInt(request.getParameter("guests"))));
        } catch (Exception ignored) {}

        HttpSession session = request.getSession(true);
        if (visitorName.length() < 2 || !PHONE_PATTERN.matcher(visitorPhone).matches()) {
            session.setAttribute("flashWarning", "Vui lòng nhập họ tên và số điện thoại hợp lệ (10–11 số) để đặt lịch xem phòng.");
            response.sendRedirect(request.getContextPath() + "/room?id=" + roomId);
            return;
        }

        Date visitDate;
        try {
            visitDate = (visitDateStr != null && !visitDateStr.isEmpty())
                ? Date.valueOf(visitDateStr)
                : new Date(System.currentTimeMillis() + 86_400_000L);
        } catch (IllegalArgumentException e) {
            visitDate = new Date(System.currentTimeMillis() + 86_400_000L);
        }

        try {
            Room room = roomBO.findById(roomId);
            if (room == null) {
                response.sendRedirect(request.getContextPath() + "/home");
                return;
            }
            Booking b = new Booking();
            b.setRoomId(roomId);
            b.setVisitorName(visitorName);
            b.setVisitorPhone(visitorPhone);
            b.setVisitDate(visitDate);
            b.setGuests(guests);
            b.setNote(note);
            bookingBO.createBooking(b);

            session.setAttribute("flashSuccess",
                "Đã gửi lịch hẹn xem phòng thành công! Chủ trọ " + room.getContactName() + " sẽ liên hệ lại với bạn sớm.");
            response.sendRedirect(request.getContextPath() + "/room?id=" + roomId);
        } catch (SQLException e) {
            throw new ServletException("Lỗi lưu lịch hẹn xem phòng.", e);
        }
    }

    private void handleStatusChange(HttpServletRequest request, HttpServletResponse response, String action)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        int bookingId;
        try {
            bookingId = Integer.parseInt(request.getParameter("id"));
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/user/my-rooms");
            return;
        }

        try {
            Booking b = bookingBO.findById(bookingId);
            if (b != null && (currentUser.isAdmin() || b.getOwnerId() == currentUser.getId())) {
                String next = "confirm".equals(action) ? "CONFIRMED" : "CANCELLED";
                bookingBO.updateStatus(bookingId, next);
                session.setAttribute("flashSuccess",
                    "confirm".equals(action) ? "Đã xác nhận lịch hẹn xem phòng." : "Đã hủy lịch hẹn xem phòng.");
            }
            String from = request.getParameter("from");
            if (currentUser.isAdmin() && "admin".equals(from)) {
                response.sendRedirect(request.getContextPath() + "/admin/dashboard");
            } else {
                response.sendRedirect(request.getContextPath() + "/user/my-rooms");
            }
        } catch (SQLException e) {
            throw new ServletException("Lỗi cập nhật lịch hẹn.", e);
        }
    }
}
