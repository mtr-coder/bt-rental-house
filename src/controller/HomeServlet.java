package controller;

import model.bo.DistrictBO;
import model.bo.RoomBO;
import model.bean.District;
import model.bean.Room;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Trang chủ & Tìm kiếm / Lọc phòng trọ (Guest, User, Admin đều truy cập được).
 */
public class HomeServlet extends HttpServlet {

    private static final int PAGE_SIZE = 7;
    private final RoomBO roomBO = new RoomBO();
    private final DistrictBO districtBO = new DistrictBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = trimOrNull(request.getParameter("q"));
        Integer districtId = parseIntOrNull(request.getParameter("districtId"));
        String roomType = trimOrNull(request.getParameter("roomType"));
        String priceRange = trimOrNull(request.getParameter("priceRange"));
        String areaRange = trimOrNull(request.getParameter("areaRange"));
        Double minArea = parseDoubleOrNull(request.getParameter("minArea"));
        Double maxArea = null;
        String sort = trimOrNull(request.getParameter("sort"));
        if (sort == null) {
            sort = "newest";
        }
        int page = parseIntOrDefault(request.getParameter("page"), 1);
        if (page < 1) page = 1;

        Long minPrice = null;
        Long maxPrice = null;
        if (priceRange != null) {
            switch (priceRange) {
                case "under2":
                    maxPrice = 2_000_000L;
                    break;
                case "2to3.5":
                    minPrice = 2_000_000L;
                    maxPrice = 3_500_000L;
                    break;
                case "3.5to5":
                    minPrice = 3_500_000L;
                    maxPrice = 5_000_000L;
                    break;
                case "over5":
                    minPrice = 5_000_000L;
                    break;
                default:
                    break;
            }
        }

        if (areaRange != null) {
            switch (areaRange) {
                case "under20":
                    maxArea = 20.0;
                    break;
                case "20to30":
                    minArea = 20.0;
                    maxArea = 30.0;
                    break;
                case "30to50":
                    minArea = 30.0;
                    maxArea = 50.0;
                    break;
                case "over50":
                    minArea = 50.0;
                    break;
                default:
                    break;
            }
        }

        try {
            List<District> districts = districtBO.findAllWithCounts();
            int totalRooms = roomBO.countPublic(keyword, districtId, roomType, minPrice, maxPrice, minArea, maxArea);
            int totalPages = Math.max(1, (int) Math.ceil(totalRooms / (double) PAGE_SIZE));
            if (page > totalPages) page = totalPages;

            List<Room> rooms = roomBO.searchPublic(
                keyword, districtId, roomType, minPrice, maxPrice, minArea, maxArea, sort, page, PAGE_SIZE);
            List<Room> latestRooms = roomBO.findLatestPublic(5);

            request.setAttribute("districts", districts);
            request.setAttribute("rooms", rooms);
            request.setAttribute("latestRooms", latestRooms);
            request.setAttribute("totalRooms", totalRooms);
            request.setAttribute("currentPage", page);
            request.setAttribute("totalPages", totalPages);

            request.setAttribute("q", keyword != null ? keyword : "");
            request.setAttribute("districtId", districtId);
            request.setAttribute("roomType", roomType != null ? roomType : "");
            request.setAttribute("priceRange", priceRange != null ? priceRange : "");
            request.setAttribute("areaRange", areaRange != null ? areaRange : "");
            request.setAttribute("minArea", minArea);
            request.setAttribute("sort", sort);

            request.getRequestDispatcher("/WEB-INF/views/home.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException("Lỗi truy vấn danh sách phòng trọ.", e);
        }
    }

    private String trimOrNull(String val) {
        if (val == null) return null;
        String t = val.trim();
        return t.isEmpty() ? null : t;
    }

    private Integer parseIntOrNull(String val) {
        try {
            return (val != null && !val.trim().isEmpty()) ? Integer.valueOf(val.trim()) : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private int parseIntOrDefault(String val, int def) {
        Integer n = parseIntOrNull(val);
        return n != null ? n : def;
    }

    private Double parseDoubleOrNull(String val) {
        try {
            return (val != null && !val.trim().isEmpty()) ? Double.valueOf(val.trim()) : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
