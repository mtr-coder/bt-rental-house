package com.trotot.controller;

import com.trotot.dao.RoomDAO;
import com.trotot.model.Room;
import com.trotot.model.User;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class MyRoomsServlet extends HttpServlet {

    private final RoomDAO roomDAO = new RoomDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User currentUser = (User) request.getSession(false).getAttribute("currentUser");
        try {
            List<Room> rooms = roomDAO.findByOwner(currentUser.getId());
            request.setAttribute("rooms", rooms);
            request.getRequestDispatcher("/WEB-INF/views/my-rooms.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải danh sách tin đăng của bạn.", e);
        }
    }
}
