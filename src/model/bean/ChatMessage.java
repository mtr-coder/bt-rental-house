package model.bean;

import java.sql.Timestamp;

public class ChatMessage {
    private int id;
    private int roomId;
    private String roomTitle;
    private int ownerId;
    private int peerUserId;
    private Integer senderUserId;
    private String senderName;
    private String senderPhone;
    private String senderRole; // TENANT | OWNER
    private String message;
    private Timestamp createdAt;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getRoomId() { return roomId; }
    public void setRoomId(int roomId) { this.roomId = roomId; }

    public String getRoomTitle() { return roomTitle; }
    public void setRoomTitle(String roomTitle) { this.roomTitle = roomTitle; }

    public int getOwnerId() { return ownerId; }
    public void setOwnerId(int ownerId) { this.ownerId = ownerId; }

    public int getPeerUserId() { return peerUserId; }
    public void setPeerUserId(int peerUserId) { this.peerUserId = peerUserId; }

    public Integer getSenderUserId() { return senderUserId; }
    public void setSenderUserId(Integer senderUserId) { this.senderUserId = senderUserId; }

    public String getSenderName() { return senderName; }
    public void setSenderName(String senderName) { this.senderName = senderName; }

    public String getSenderPhone() { return senderPhone; }
    public void setSenderPhone(String senderPhone) { this.senderPhone = senderPhone; }

    public String getSenderRole() { return senderRole; }
    public void setSenderRole(String senderRole) { this.senderRole = senderRole; }

    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public boolean isOwnerMessage() {
        return "OWNER".equalsIgnoreCase(senderRole);
    }
}
