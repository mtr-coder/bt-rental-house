package model.bo;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import model.bean.ChatMessage;
import model.bean.Room;
import model.bean.User;
import model.dao.ChatDAO;

public class ChatBO {

    private final ChatDAO chatDAO = new ChatDAO();

    public List<ChatMessage> findByRoomAndPeer(int roomId, int peerUserId) throws SQLException {
        return chatDAO.findByRoomAndPeer(roomId, peerUserId, 60);
    }

    public List<Map<String, Object>> findThreadsForViewer(User currentUser, Integer currentRoomId)
            throws SQLException {
        if (currentUser == null) {
            return new ArrayList<>();
        }
        List<Map<String, Object>> list = currentUser.isAdmin()
                ? chatDAO.findThreadsAll()
                : chatDAO.findThreadsByUser(currentUser.getId());

        if (currentRoomId != null && currentRoomId > 0) {
            boolean hasMyThread = false;
            for (Map<String, Object> t : list) {
                int rid = ((Number) t.get("roomId")).intValue();
                int pid = ((Number) t.get("peerUserId")).intValue();
                int oid = ((Number) t.get("ownerId")).intValue();
                if (rid == currentRoomId && (pid == currentUser.getId() || oid == currentUser.getId() || currentUser.isAdmin())) {
                    hasMyThread = true;
                    break;
                }
            }
            if (!hasMyThread) {
                Map<String, Object> extra = chatDAO.findEmptyRoomThread(currentRoomId, currentUser.getId(), currentUser.getFullName());
                if (extra != null && ((Number) extra.get("ownerId")).intValue() != currentUser.getId()) {
                    list.add(0, extra);
                }
            }
        }
        return list;
    }

    public int countOwnerActiveRooms(int ownerId) throws SQLException {
        return chatDAO.countByOwnerId(ownerId);
    }

    public ChatMessage sendMessage(Room room, User currentUser, Integer requestedPeerUserId, String rawMessage)
            throws SQLException {
        if (currentUser == null) {
            throw new IllegalArgumentException("Vui lòng đăng nhập để gửi tin nhắn.");
        }
        String cleanMessage = HtmlSanitizer.cleanText(rawMessage, 500);
        if (cleanMessage.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng nhập nội dung tin nhắn.");
        }

        boolean isOwnerOrAdmin = currentUser.getId() == room.getOwnerId() || currentUser.isAdmin();
        int peerUserId;
        String role;
        if (isOwnerOrAdmin) {
            if (requestedPeerUserId == null || requestedPeerUserId <= 0 || requestedPeerUserId == room.getOwnerId()) {
                throw new IllegalArgumentException("Vui lòng chọn hội thoại với khách thuê cần trả lời.");
            }
            peerUserId = requestedPeerUserId;
            role = "OWNER";
        } else {
            peerUserId = currentUser.getId();
            role = "TENANT";
        }

        ChatMessage msg = new ChatMessage();
        msg.setRoomId(room.getId());
        msg.setOwnerId(room.getOwnerId());
        msg.setPeerUserId(peerUserId);
        msg.setSenderUserId(currentUser.getId());
        msg.setSenderName(currentUser.getFullName());
        msg.setSenderPhone(currentUser.getPhone());
        msg.setSenderRole(role);
        msg.setMessage(cleanMessage);

        int newId = chatDAO.insert(msg);
        msg.setId(newId);
        return msg;
    }
}
