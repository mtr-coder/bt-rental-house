package com.trotot.controller;

import com.trotot.dao.AuditLogDAO;
import com.trotot.dao.DistrictDAO;
import com.trotot.dao.RoomDAO;
import com.trotot.model.Room;
import com.trotot.model.User;
import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Cập nhật thông tin phòng trọ (có kiểm tra quyền sở hữu chống IDOR: chỉ chủ tin hoặc ADMIN).
 */
@MultipartConfig(
    fileSizeThreshold = 1024 * 512,
    maxFileSize = 3 * 1024 * 1024,
    maxRequestSize = 5 * 1024 * 1024
)
public class RoomEditServlet extends HttpServlet {

    private final RoomDAO roomDAO = new RoomDAO();
    private final DistrictDAO districtDAO = new DistrictDAO();
    private final AuditLogDAO auditLogDAO = new AuditLogDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User currentUser = (User) request.getSession(false).getAttribute("currentUser");
        int id = parseId(request.getParameter("id"));
        if (id <= 0) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        try {
            Room room = roomDAO.findById(id);
            if (room == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            if (!currentUser.isAdmin() && room.getOwnerId() != currentUser.getId()) {
                forwardForbidden(request, response);
                return;
            }
            request.setAttribute("room", room);
            request.setAttribute("districts", districtDAO.findAllWithCounts());
            request.setAttribute("formMode", "edit");
            request.getRequestDispatcher("/WEB-INF/views/room-form.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải thông tin phòng để chỉnh sửa.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User currentUser = (User) request.getSession(false).getAttribute("currentUser");
        int id = parseId(request.getParameter("id"));
        if (id <= 0) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        try {
            Room existing = roomDAO.findById(id);
            if (existing == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            if (!currentUser.isAdmin() && existing.getOwnerId() != currentUser.getId()) {
                auditLogDAO.log(currentUser.getId(), currentUser.getUsername(), "IDOR_BLOCKED",
                    "Cố gắng sửa trái phép phòng #" + id, request.getRemoteAddr());
                forwardForbidden(request, response);
                return;
            }

            String error = RoomFormHelper.populateAndValidate(request, existing, currentUser.isAdmin());
            if (error != null) {
                request.setAttribute("error", error);
                request.setAttribute("room", existing);
                request.setAttribute("districts", districtDAO.findAllWithCounts());
                request.setAttribute("formMode", "edit");
                request.getRequestDispatcher("/WEB-INF/views/room-form.jsp").forward(request, response);
                return;
            }

            roomDAO.update(existing);
            auditLogDAO.log(currentUser.getId(), currentUser.getUsername(), "ROOM_UPDATE",
                "Cập nhật phòng trọ #" + id + ": " + existing.getTitle(), request.getRemoteAddr());

            request.getSession(false).setAttribute("flashSuccess", "Đã cập nhật thông tin phòng trọ thành công.");
            String redirect = currentUser.isAdmin() && "admin".equals(request.getParameter("from"))
                ? "/admin/rooms"
                : "/user/my-rooms";
            response.sendRedirect(request.getContextPath() + redirect);
        } catch (SQLException e) {
            throw new ServletException("Lỗi cập nhật phòng trọ.", e);
        }
    }

    private int parseId(String val) {
        try {
            return Integer.parseInt(val);
        } catch (Exception e) {
            return -1;
        }
    }

    private void forwardForbidden(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("errorCode", 403);
        request.setAttribute("errorTitle", "Không có quyền chỉnh sửa");
        request.setAttribute("errorMessage", "Bạn chỉ có thể chỉnh sửa tin đăng do chính mình tạo ra.");
        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
        request.getRequestDispatcher("/WEB-INF/views/error.jsp").forward(request, response);
    }
}
