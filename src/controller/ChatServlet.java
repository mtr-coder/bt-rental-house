package controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.bean.ChatMessage;
import model.bean.Room;
import model.bean.User;
import model.bo.AuditLogBO;
import model.bo.ChatBO;
import model.bo.RoomBO;

/**
 * Xử lý chat trực tiếp 1-1 theo cặp (roomId, peerUserId) — bắt buộc đăng nhập.
 */
public class ChatServlet extends HttpServlet {

    private final ChatBO chatBO = new ChatBO();
    private final RoomBO roomBO = new RoomBO();
    private final AuditLogBO auditLogBO = new AuditLogBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String mode = request.getParameter("mode");
        if ("threads".equals(mode)) {
            handleThreads(request, response);
            return;
        }

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null) {
            writeMessagesJson(response, HttpServletResponse.SC_OK, Collections.emptyList());
            return;
        }

        int roomId;
        try {
            roomId = Integer.parseInt(request.getParameter("roomId"));
        } catch (Exception e) {
            sendJsonError(response, HttpServletResponse.SC_BAD_REQUEST, "Mã phòng không hợp lệ.");
            return;
        }

        try {
            Room room = roomBO.findById(roomId);
            if (room == null) {
                sendJsonError(response, HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy phòng trọ.");
                return;
            }

            boolean isOwnerOrAdmin = currentUser.getId() == room.getOwnerId() || currentUser.isAdmin();
            int peerUserId;
            if (isOwnerOrAdmin) {
                try {
                    peerUserId = Integer.parseInt(request.getParameter("peerUserId"));
                } catch (Exception e) {
                    writeMessagesJson(response, HttpServletResponse.SC_OK, Collections.emptyList());
                    return;
                }
            } else {
                // Khách thuê chỉ xem được đúng hội thoại 1-1 của chính mình (chống IDOR)
                peerUserId = currentUser.getId();
            }

            List<ChatMessage> messages = chatBO.findByRoomAndPeer(roomId, peerUserId);
            writeMessagesJson(response, HttpServletResponse.SC_OK, messages);
        } catch (SQLException e) {
            sendJsonError(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Không thể tải hội thoại.");
        }
    }

    private void handleThreads(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null) {
            response.setStatus(HttpServletResponse.SC_OK);
            response.setContentType("application/json; charset=UTF-8");
            try (PrintWriter out = response.getWriter()) {
                out.write("{\"ok\":true,\"loggedIn\":false,\"isAdmin\":false,\"threads\":[]}");
            }
            return;
        }

        Integer currentRoomId = null;
        String currentRoomParam = request.getParameter("currentRoomId");
        if (currentRoomParam != null && !currentRoomParam.isEmpty()) {
            try {
                currentRoomId = Integer.parseInt(currentRoomParam);
            } catch (NumberFormatException ignored) {}
        }

        try {
            List<Map<String, Object>> threads = chatBO.findThreadsForViewer(currentUser, currentRoomId);
            response.setStatus(HttpServletResponse.SC_OK);
            response.setContentType("application/json; charset=UTF-8");
            SimpleDateFormat fmt = new SimpleDateFormat("HH:mm dd/MM");
            StringBuilder sb = new StringBuilder();
            sb.append("{\"ok\":true,\"loggedIn\":true,\"isAdmin\":").append(currentUser.isAdmin())
              .append(",\"threads\":[");
            for (int i = 0; i < threads.size(); i++) {
                Map<String, Object> t = threads.get(i);
                if (i > 0) sb.append(',');
                Object ts = t.get("lastTime");
                String timeText = (ts instanceof java.util.Date) ? fmt.format((java.util.Date) ts) : "Mới";
                String lastMsg = t.get("lastMessage") != null ? String.valueOf(t.get("lastMessage")) : "Bắt đầu trò chuyện với chủ phòng...";
                int ownerId = ((Number) t.get("ownerId")).intValue();
                int peerUserId = ((Number) t.get("peerUserId")).intValue();
                String ownerName = String.valueOf(t.get("ownerName"));
                String tenantName = String.valueOf(t.get("tenantName"));
                boolean isViewerOwner = currentUser.getId() == ownerId;
                String partnerName;
                if (currentUser.isAdmin()) {
                    partnerName = tenantName + " -> " + ownerName;
                } else if (isViewerOwner) {
                    partnerName = tenantName;
                } else {
                    partnerName = ownerName;
                }
                sb.append('{')
                  .append("\"roomId\":").append(t.get("roomId")).append(',')
                  .append("\"peerUserId\":").append(peerUserId).append(',')
                  .append("\"isViewerOwner\":").append(isViewerOwner || currentUser.isAdmin()).append(',')
                  .append("\"roomTitle\":\"").append(escapeJson(String.valueOf(t.get("roomTitle")))).append("\",")
                  .append("\"partnerName\":\"").append(escapeJson(partnerName)).append("\",")
                  .append("\"msgCount\":").append(t.get("msgCount")).append(',')
                  .append("\"lastTime\":\"").append(escapeJson(timeText)).append("\",")
                  .append("\"lastMessage\":\"").append(escapeJson(lastMsg)).append('"')
                  .append('}');
            }
            sb.append("]}");
            try (PrintWriter out = response.getWriter()) {
                out.write(sb.toString());
            }
        } catch (SQLException e) {
            sendJsonError(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Không thể tải danh sách hội thoại.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        boolean isAjax = "XMLHttpRequest".equalsIgnoreCase(request.getHeader("X-Requested-With"))
                || (request.getHeader("Accept") != null && request.getHeader("Accept").contains("application/json"));

        int roomId;
        try {
            roomId = Integer.parseInt(request.getParameter("roomId"));
        } catch (Exception e) {
            if (isAjax) {
                sendJsonError(response, HttpServletResponse.SC_BAD_REQUEST, "Mã phòng không hợp lệ.");
            } else {
                response.sendRedirect(request.getContextPath() + "/home");
            }
            return;
        }

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null) {
            if (isAjax) {
                response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                response.setContentType("application/json; charset=UTF-8");
                try (PrintWriter out = response.getWriter()) {
                    out.write("{\"ok\":false,\"requireLogin\":true,\"error\":\"Vui lòng đăng nhập để nhắn tin với chủ phòng.\"}");
                }
            } else {
                HttpSession s = request.getSession(true);
                s.setAttribute("flashWarning", "Vui lòng đăng nhập để nhắn tin với chủ phòng.");
                s.setAttribute("returnUrl", request.getContextPath() + "/room?id=" + roomId);
                response.sendRedirect(request.getContextPath() + "/login");
            }
            return;
        }

        Integer requestedPeerUserId = null;
        try {
            String peerParam = request.getParameter("peerUserId");
            if (peerParam != null && !peerParam.isEmpty()) {
                requestedPeerUserId = Integer.parseInt(peerParam);
            }
        } catch (NumberFormatException ignored) {}

        String message = request.getParameter("message");

        try {
            Room room = roomBO.findById(roomId);
            if (room == null) {
                if (isAjax) {
                    sendJsonError(response, HttpServletResponse.SC_NOT_FOUND, "Phòng trọ không tồn tại.");
                } else {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                }
                return;
            }

            ChatMessage saved = chatBO.sendMessage(room, currentUser, requestedPeerUserId, message);
            auditLogBO.log(currentUser.getId(), currentUser.getUsername(),
                    "CHAT_SEND", "Gửi tin nhắn phòng #" + roomId, request.getRemoteAddr());

            if (isAjax) {
                List<ChatMessage> messages = chatBO.findByRoomAndPeer(roomId, saved.getPeerUserId());
                writeMessagesJson(response, HttpServletResponse.SC_OK, messages);
            } else {
                session.setAttribute("flashSuccess", "Đã gửi tin nhắn trực tiếp.");
                response.sendRedirect(request.getContextPath() + "/room?id=" + roomId);
            }
        } catch (IllegalArgumentException e) {
            if (isAjax) {
                sendJsonError(response, HttpServletResponse.SC_BAD_REQUEST, e.getMessage());
            } else {
                session.setAttribute("flashError", e.getMessage());
                response.sendRedirect(request.getContextPath() + "/room?id=" + roomId);
            }
        } catch (SQLException e) {
            throw new ServletException("Lỗi lưu tin nhắn chat.", e);
        }
    }

    private void writeMessagesJson(HttpServletResponse response, int status,
                                   List<ChatMessage> messages) throws IOException {
        response.setStatus(status);
        response.setContentType("application/json; charset=UTF-8");
        SimpleDateFormat fmt = new SimpleDateFormat("HH:mm dd/MM");
        StringBuilder sb = new StringBuilder();
        sb.append("{\"ok\":true,\"messages\":[");
        for (int i = 0; i < messages.size(); i++) {
            ChatMessage m = messages.get(i);
            if (i > 0) sb.append(',');
            String timeText = m.getCreatedAt() != null ? fmt.format(m.getCreatedAt()) : "Vừa xong";
            sb.append('{')
              .append("\"id\":").append(m.getId()).append(',')
              .append("\"senderName\":\"").append(escapeJson(m.getSenderName())).append("\",")
              .append("\"senderRole\":\"").append(escapeJson(m.getSenderRole())).append("\",")
              .append("\"message\":\"").append(escapeJson(m.getMessage())).append("\",")
              .append("\"time\":\"").append(escapeJson(timeText)).append('"')
              .append('}');
        }
        sb.append("]}");
        try (PrintWriter out = response.getWriter()) {
            out.write(sb.toString());
        }
    }

    private void sendJsonError(HttpServletResponse response, int status, String error) throws IOException {
        response.setStatus(status);
        response.setContentType("application/json; charset=UTF-8");
        try (PrintWriter out = response.getWriter()) {
            out.write("{\"ok\":false,\"error\":\"" + escapeJson(error) + "\"}");
        }
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        StringBuilder out = new StringBuilder(s.length() + 16);
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '"': out.append("\\\""); break;
                case '\\': out.append("\\\\"); break;
                case '\b': out.append("\\b"); break;
                case '\f': out.append("\\f"); break;
                case '\n': out.append("\\n"); break;
                case '\r': out.append("\\r"); break;
                case '\t': out.append("\\t"); break;
                default:
                    if (c < 0x20) {
                        out.append(String.format("\\u%04x", (int) c));
                    } else {
                        out.append(c);
                    }
            }
        }
        return out.toString();
    }
}
