package model.bean;

import java.io.Serializable;
import java.sql.Timestamp;
import java.text.DecimalFormat;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

public class Room implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private String title;
    private String description;
    private long price;
    private double area;
    private String address;
    private int districtId;
    private String districtName;
    private String roomType; // PHONG_TRO, CAN_HO_MINI, NGUYEN_CAN, O_GHEP
    private String amenities;
    private String imageUrl;
    private String galleryUrls;
    private String contactName;
    private String contactPhone;
    private String status;   // PENDING, APPROVED, RENTED, HIDDEN
    private int views;
    private int ownerId;
    private String ownerName;
    private String ownerAvatar;
    private Timestamp createdAt;
    private Timestamp updatedAt;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public long getPrice() { return price; }
    public void setPrice(long price) { this.price = price; }

    public double getArea() { return area; }
    public void setArea(double area) { this.area = area; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public int getDistrictId() { return districtId; }
    public void setDistrictId(int districtId) { this.districtId = districtId; }

    public String getDistrictName() { return districtName; }
    public void setDistrictName(String districtName) { this.districtName = districtName; }

    public String getRoomType() { return roomType; }
    public void setRoomType(String roomType) { this.roomType = roomType; }

    public String getAmenities() { return amenities; }
    public void setAmenities(String amenities) { this.amenities = amenities; }

    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }

    public String getGalleryUrls() { return galleryUrls; }
    public void setGalleryUrls(String galleryUrls) { this.galleryUrls = galleryUrls; }

    public String getContactName() { return contactName; }
    public void setContactName(String contactName) { this.contactName = contactName; }

    public String getContactPhone() { return contactPhone; }
    public void setContactPhone(String contactPhone) { this.contactPhone = contactPhone; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public int getViews() { return views; }
    public void setViews(int views) { this.views = views; }

    public int getOwnerId() { return ownerId; }
    public void setOwnerId(int ownerId) { this.ownerId = ownerId; }

    public String getOwnerName() { return ownerName; }
    public void setOwnerName(String ownerName) { this.ownerName = ownerName; }

    public String getOwnerAvatar() { return ownerAvatar; }
    public void setOwnerAvatar(String ownerAvatar) { this.ownerAvatar = ownerAvatar; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }

    public String getFormattedPrice() {
        if (price >= 1_000_000L) {
            double millions = price / 1_000_000.0;
            DecimalFormat df = new DecimalFormat("#.##");
            return df.format(millions).replace('.', ',') + " triệu/tháng";
        }
        DecimalFormat df = new DecimalFormat("#,###");
        return df.format(price).replace(',', '.') + " đ/tháng";
    }

    public String getRoomTypeLabel() {
        if (roomType == null) return "Phòng trọ";
        switch (roomType) {
            case "CAN_HO_MINI": return "Căn hộ mini";
            case "NGUYEN_CAN":  return "Nhà nguyên căn";
            case "O_GHEP":      return "Ở ghép";
            default:            return "Phòng trọ";
        }
    }

    public String getStatusLabel() {
        if (status == null) return "Chờ duyệt";
        switch (status) {
            case "APPROVED": return "Đang hiển thị";
            case "RENTED":   return "Đã cho thuê";
            case "HIDDEN":   return "Đã ẩn";
            default:         return "Chờ duyệt";
        }
    }

    public List<String> getAmenityList() {
        if (amenities == null || amenities.trim().isEmpty()) {
            return Collections.emptyList();
        }
        return Arrays.stream(amenities.split(","))
            .map(String::trim)
            .filter(s -> !s.isEmpty())
            .collect(Collectors.toList());
    }

    public List<String> getGalleryList() {
        Set<String> urls = new LinkedHashSet<>();
        if (imageUrl != null && !imageUrl.trim().isEmpty()) {
            urls.add(imageUrl.trim());
        }
        if (galleryUrls != null && !galleryUrls.trim().isEmpty()) {
            for (String item : galleryUrls.split(",")) {
                String trimmed = item.trim();
                if (!trimmed.isEmpty()) {
                    urls.add(trimmed);
                }
            }
        }
        return urls.isEmpty() ? Collections.emptyList() : new ArrayList<>(urls);
    }
}
