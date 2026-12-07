package controller;

import model.bean.Room;
import model.bo.HtmlSanitizer;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.regex.Pattern;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.Part;

/**
 * Xử lý validate dữ liệu phòng trọ & upload ảnh an toàn (kiểm tra magic bytes, dung lượng, UUID).
 */
final class RoomFormHelper {

    private static final Pattern PHONE_PATTERN = Pattern.compile("^0[0-9]{9,10}$");
    private static final Set<String> VALID_TYPES = new HashSet<>(Arrays.asList(
        "PHONG_TRO", "CAN_HO_MINI", "NGUYEN_CAN", "O_GHEP"
    ));
    private static final Set<String> VALID_STATUSES = new HashSet<>(Arrays.asList(
        "PENDING", "APPROVED", "RENTED", "HIDDEN"
    ));
    private static final String DEFAULT_IMAGE = "/trotot/assets/img/rooms/phong-tro-01.jpg";

    private RoomFormHelper() {}

    static String populateAndValidate(HttpServletRequest request, Room room, boolean isAdmin)
            throws IOException, ServletException {
        String title = HtmlSanitizer.cleanText(request.getParameter("title"), 180);
        String description = HtmlSanitizer.cleanText(request.getParameter("description"), 4000);
        String address = HtmlSanitizer.cleanText(request.getParameter("address"), 255);
        String roomType = HtmlSanitizer.cleanText(request.getParameter("roomType"), 30);
        String contactName = HtmlSanitizer.cleanText(request.getParameter("contactName"), 100);
        String contactPhone = HtmlSanitizer.cleanText(request.getParameter("contactPhone"), 20);
        String imageUrlInput = HtmlSanitizer.cleanText(request.getParameter("imageUrl"), 500);

        String[] amenityArr = request.getParameterValues("amenities");
        String amenities = (amenityArr != null)
            ? String.join(",", Arrays.stream(amenityArr)
                .map(s -> HtmlSanitizer.cleanText(s, 40))
                .filter(s -> !s.isEmpty())
                .toArray(String[]::new))
            : "";

        long price = 0;
        double area = 0;
        int districtId = 0;

        try {
            price = Long.parseLong(request.getParameter("price").trim().replace(".", "").replace(",", ""));
        } catch (Exception ignored) {}
        try {
            area = Double.parseDouble(request.getParameter("area").trim().replace(",", "."));
        } catch (Exception ignored) {}
        try {
            districtId = Integer.parseInt(request.getParameter("districtId").trim());
        } catch (Exception ignored) {}

        room.setTitle(title);
        room.setDescription(description);
        room.setPrice(price);
        room.setArea(area);
        room.setAddress(address);
        room.setDistrictId(districtId);
        room.setRoomType(VALID_TYPES.contains(roomType) ? roomType : "PHONG_TRO");
        room.setAmenities(amenities);
        room.setContactName(contactName);
        room.setContactPhone(contactPhone);

        if (isAdmin) {
            String st = request.getParameter("status");
            if (st != null && VALID_STATUSES.contains(st)) {
                room.setStatus(st);
            }
        } else {
            String st = request.getParameter("status");
            if ("RENTED".equals(st) || "APPROVED".equals(st)) {
                // Chủ tin được phép chuyển trạng thái phòng đã duyệt sang Đã cho thuê
                if ("APPROVED".equals(room.getStatus()) && "RENTED".equals(st)) {
                    room.setStatus("RENTED");
                }
            }
        }

        if (title.length() < 10) {
            return "Tiêu đề tin đăng phải có tối thiểu 10 ký tự.";
        }
        if (price < 300_000L || price > 200_000_000L) {
            return "Giá thuê hợp lệ từ 300.000đ đến 200.000.000đ/tháng.";
        }
        if (area < 5.0 || area > 1000.0) {
            return "Diện tích hợp lệ từ 5 m² đến 1000 m².";
        }
        if (districtId <= 0) {
            return "Vui lòng chọn quận / huyện.";
        }
        if (address.length() < 5) {
            return "Vui lòng nhập địa chỉ cụ thể.";
        }
        if (description.length() < 20) {
            return "Mô tả chi tiết cần ít nhất 20 ký tự.";
        }
        if (contactName.length() < 2) {
            return "Vui lòng nhập tên người liên hệ.";
        }
        if (!PHONE_PATTERN.matcher(contactPhone).matches()) {
            return "Số điện thoại liên hệ không hợp lệ (10–11 chữ số, bắt đầu bằng 0).";
        }

        // Xử lý ảnh: ưu tiên file upload (1 hoặc nhiều ảnh cùng phòng), sau đó URL hợp lệ, cuối cùng giữ nguyên/mặc định
        List<String> uploadedPaths = handleOptionalImageUploads(request);
        if (uploadedPaths != null && uploadedPaths.size() == 1 && "INVALID_FILE".equals(uploadedPaths.get(0))) {
            return "File ảnh không hợp lệ. Chỉ chấp nhận định dạng JPG, PNG hoặc WEBP (tối đa 3MB mỗi ảnh).";
        }
        if (uploadedPaths != null && !uploadedPaths.isEmpty()) {
            room.setImageUrl(uploadedPaths.get(0));
            room.setGalleryUrls(uploadedPaths.size() > 1
                ? String.join(",", uploadedPaths.subList(1, uploadedPaths.size()))
                : "");
        } else if (!imageUrlInput.isEmpty()) {
            if (!HtmlSanitizer.isSafeImageUrl(imageUrlInput)) {
                return "Đường dẫn ảnh phải bắt đầu bằng https:// hoặc http://.";
            }
            if (!imageUrlInput.equals(room.getImageUrl())) {
                room.setGalleryUrls("");
            }
            room.setImageUrl(imageUrlInput);
        } else if (room.getImageUrl() == null || room.getImageUrl().isEmpty()) {
            room.setImageUrl(DEFAULT_IMAGE);
            room.setGalleryUrls("");
        }

        return null;
    }

    private static List<String> handleOptionalImageUploads(HttpServletRequest request)
            throws IOException, ServletException {
        String contentType = request.getContentType();
        if (contentType == null || !contentType.toLowerCase().startsWith("multipart/")) {
            return null;
        }
        List<String> savedPaths = new ArrayList<>();
        String uploadsDir = request.getServletContext().getRealPath("/uploads");
        File dir = uploadsDir != null ? new File(uploadsDir) : null;
        if (dir != null && !dir.exists() && !dir.mkdirs()) {
            dir = null;
        }

        for (Part part : request.getParts()) {
            if (!"imageFile".equals(part.getName()) || part.getSize() == 0) {
                continue;
            }
            if (part.getSize() > 3 * 1024 * 1024) {
                return Arrays.asList("INVALID_FILE");
            }
            byte[] header = new byte[12];
            int read;
            try (InputStream is = part.getInputStream()) {
                read = is.read(header);
            }
            String ext = detectImageExtension(header, read);
            if (ext == null) {
                return Arrays.asList("INVALID_FILE");
            }
            if (dir != null) {
                String fileName = UUID.randomUUID().toString() + ext;
                File target = new File(dir, fileName);
                try (InputStream is = part.getInputStream()) {
                    Files.copy(is, target.toPath(), StandardCopyOption.REPLACE_EXISTING);
                }
                savedPaths.add(request.getContextPath() + "/uploads/" + fileName);
                if (savedPaths.size() >= 5) {
                    break;
                }
            }
        }
        return savedPaths;
    }

    private static String detectImageExtension(byte[] b, int len) {
        if (len < 4) return null;
        // JPEG: FF D8 FF
        if ((b[0] & 0xFF) == 0xFF && (b[1] & 0xFF) == 0xD8 && (b[2] & 0xFF) == 0xFF) {
            return ".jpg";
        }
        // PNG: 89 50 4E 47
        if ((b[0] & 0xFF) == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47) {
            return ".png";
        }
        // WEBP: RIFF....WEBP
        if (len >= 12 && b[0] == 'R' && b[1] == 'I' && b[2] == 'F' && b[3] == 'F'
                && b[8] == 'W' && b[9] == 'E' && b[10] == 'B' && b[11] == 'P') {
            return ".webp";
        }
        return null;
    }
}
