-- ============================================================================
-- TroTot - Hệ thống Tìm kiếm & Quản lý Nhà trọ (JSP-Servlet MVC)
-- Database Schema & Seed Data (MySQL / MariaDB - UTF8MB4)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS trotot_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE trotot_db;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS audit_logs;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS districts;
DROP TABLE IF EXISTS users;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Bảng người dùng (Phân quyền: USER, ADMIN; khách vãng lai là GUEST)
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    role ENUM('USER', 'ADMIN') NOT NULL DEFAULT 'USER',
    status ENUM('ACTIVE', 'LOCKED') NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_users_role (role),
    INDEX idx_users_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Bảng quận / huyện
CREATE TABLE districts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(80) NOT NULL UNIQUE,
    city VARCHAR(80) NOT NULL DEFAULT 'Đà Nẵng'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Bảng phòng trọ
CREATE TABLE rooms (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(180) NOT NULL,
    description TEXT NOT NULL,
    price BIGINT NOT NULL COMMENT 'Giá thuê theo tháng (VNĐ)',
    area DECIMAL(6,1) NOT NULL COMMENT 'Diện tích (m2)',
    address VARCHAR(255) NOT NULL,
    district_id INT NOT NULL,
    room_type ENUM('PHONG_TRO', 'CAN_HO_MINI', 'NGUYEN_CAN', 'O_GHEP') NOT NULL DEFAULT 'PHONG_TRO',
    amenities VARCHAR(500) DEFAULT '',
    image_url VARCHAR(500) NOT NULL,
    contact_name VARCHAR(100) NOT NULL,
    contact_phone VARCHAR(20) NOT NULL,
    status ENUM('PENDING', 'APPROVED', 'RENTED', 'HIDDEN') NOT NULL DEFAULT 'PENDING',
    views INT NOT NULL DEFAULT 0,
    owner_id INT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_rooms_district FOREIGN KEY (district_id) REFERENCES districts(id) ON DELETE RESTRICT,
    CONSTRAINT fk_rooms_owner FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_rooms_status_created (status, created_at DESC),
    INDEX idx_rooms_district (district_id),
    INDEX idx_rooms_price (price),
    INDEX idx_rooms_area (area),
    INDEX idx_rooms_type (room_type),
    INDEX idx_rooms_owner (owner_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Bảng nhật ký bảo mật & hệ thống (Audit Logs)
CREATE TABLE audit_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL,
    username VARCHAR(50) NOT NULL DEFAULT 'GUEST',
    action VARCHAR(60) NOT NULL,
    detail VARCHAR(500) NOT NULL,
    ip_address VARCHAR(45) NOT NULL,
    node_id VARCHAR(30) NOT NULL DEFAULT 'node1',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_audit_created (created_at DESC),
    INDEX idx_audit_action (action)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- Dữ liệu mẫu Quận / Huyện
-- ============================================================================
INSERT INTO districts (id, name, city) VALUES
(1, 'Hải Châu', 'Đà Nẵng'),
(2, 'Liên Chiểu', 'Đà Nẵng'),
(3, 'Thanh Khê', 'Đà Nẵng'),
(4, 'Sơn Trà', 'Đà Nẵng'),
(5, 'Ngũ Hành Sơn', 'Đà Nẵng'),
(6, 'Cẩm Lệ', 'Đà Nẵng');

-- ============================================================================
-- Tài khoản mẫu (password_hash sẽ được AppContextListener tự cập nhật bằng
-- PBKDF2WithHmacSHA256 khi khởi động nếu đang là placeholder)
--   admin    / Admin@123  (ADMIN)
--   chutro1  / User@123   (USER)
--   chutro2  / User@123   (USER)
-- ============================================================================
INSERT INTO users (id, username, password_hash, full_name, phone, email, role, status) VALUES
(1, 'admin',   'SEED_ADMIN', 'Quản trị viên TroTot', '0905100100', 'admin@trotot.vn', 'ADMIN', 'ACTIVE'),
(2, 'chutro1', 'SEED_USER',  'Nguyễn Minh Hoàng',    '0905234567', 'hoang.nguyen@trotot.vn', 'USER', 'ACTIVE'),
(3, 'chutro2', 'SEED_USER',  'Trần Thị Thu Thảo',    '0914876543', 'thao.tran@trotot.vn', 'USER', 'ACTIVE');

-- ============================================================================
-- Dữ liệu mẫu Phòng trọ (12 tin thực tế, ảnh nội thất sắc nét)
-- ============================================================================
INSERT INTO rooms (title, description, price, area, address, district_id, room_type, amenities, image_url, contact_name, contact_phone, status, views, owner_id) VALUES
(
    'Phòng trọ mới xây có gác lửng, ban công thoáng gần ĐH Bách Khoa',
    'Phòng mới hoàn thiện 100%, không gian rộng rãi có gác lửng đúc thật, cửa sổ lớn đón gió tự nhiên. Khu vực an ninh tuyệt đối, khóa cổng vân tay 2 lớp, camera hành lang 24/7, giờ giấc tự do không chung chủ. Điện 3.500đ/kWh, nước 10.000đ/m3, giữ xe tầng trệt miễn phí.',
    2800000, 24.0, '54 Nguyễn Lương Bằng, Hòa Khánh Bắc', 2, 'PHONG_TRO',
    'Điều hòa,Nóng lạnh,Wifi,Gác lửng,Chỗ để xe,Khóa vân tay,Giờ tự do',
    'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=900&q=80',
    'Nguyễn Minh Hoàng', '0905234567', 'APPROVED', 142, 2
),
(
    'Căn hộ mini full nội thất phong cách tối giản trung tâm Hải Châu',
    'Căn hộ studio 35m2 đầy đủ nội thất cao cấp: giường nệm lò xo, tủ quần áo âm tường, bàn làm việc, bếp từ âm, tủ lạnh 180L, máy giặt riêng trong phòng. Có thang máy tốc độ cao, dọn vệ sinh hành lang mỗi ngày. Cách cầu Rồng 5 phút chạy xe.',
    5200000, 35.0, '118 Hoàng Diệu, Phước Ninh', 1, 'CAN_HO_MINI',
    'Điều hòa,Nóng lạnh,Wifi,Nội thất đầy đủ,Máy giặt,Thang máy,Tủ lạnh,Khóa vân tay',
    'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?auto=format&fit=crop&w=900&q=80',
    'Trần Thị Thu Thảo', '0914876543', 'APPROVED', 238, 3
),
(
    'Phòng trọ khép kín sạch sẽ, kệ bếp riêng gần biển Mỹ Khê',
    'Phòng rộng 22m2 lát gạch men sáng, có khu bếp nấu ăn riêng biệt và nhà vệ sinh khép kín thiết bị Inax. Ban công phơi đồ thoáng nắng, khu dân cư văn minh yên tĩnh. Rất phù hợp cho nhân viên văn phòng hoặc sinh viên ĐH Kinh Tế.',
    3200000, 22.0, '32 An Thượng 15, Mỹ An', 5, 'PHONG_TRO',
    'Điều hòa,Nóng lạnh,Wifi,Ban công,Chỗ để xe,Giờ tự do',
    'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?auto=format&fit=crop&w=900&q=80',
    'Trần Thị Thu Thảo', '0914876543', 'APPROVED', 189, 3
),
(
    'Phòng trọ sinh viên giá mềm gần chợ Hòa Khánh, lối đi riêng',
    'Phòng thoáng mát, sạch sẽ, không ngập lụt mùa mưa. Có sẵn quạt trần, kệ bếp, wifi tốc độ cao. Gần chợ Hòa Khánh, bến xe trung tâm và các trường đại học khu vực Liên Chiểu. Chủ nhà thân thiện, hỗ trợ đăng ký tạm trú nhanh chóng.',
    1850000, 18.0, 'K48/12 Ngô Sĩ Liên, Hòa Khánh Bắc', 2, 'PHONG_TRO',
    'Wifi,Chỗ để xe,Giờ tự do,Gác lửng',
    'https://images.unsplash.com/photo-1598928506311-c55ded91a20c?auto=format&fit=crop&w=900&q=80',
    'Nguyễn Minh Hoàng', '0905234567', 'APPROVED', 315, 2
),
(
    'Căn hộ 1 phòng ngủ tách bếp, ban công hướng sông Hàn',
    'Căn hộ 42m2 thiết kế phòng khách và phòng ngủ tách biệt, nhiều ánh sáng tự nhiên. Đầy đủ sofa, TV thông minh, bếp hồng ngoại, hút mùi, máy giặt cửa trước. Tòa nhà có bảo vệ trực 24/24, hầm để xe rộng rãi, hệ thống PCCC đạt chuẩn.',
    6800000, 42.0, '245 Trần Hưng Đạo, An Hải Tây', 4, 'CAN_HO_MINI',
    'Điều hòa,Nóng lạnh,Wifi,Nội thất đầy đủ,Máy giặt,Thang máy,Ban công,Tủ lạnh,Khóa vân tay',
    'https://images.unsplash.com/photo-1493809842364-78817add7ffb?auto=format&fit=crop&w=900&q=80',
    'Trần Thị Thu Thảo', '0914876543', 'APPROVED', 274, 3
),
(
    'Nhà nguyên căn 2 tầng 2 phòng ngủ hẻm ô tô quận Thanh Khê',
    'Nhà nguyên căn kiên cố diện tích sử dụng 75m2 gồm phòng khách, bếp rộng, 2 phòng ngủ có điều hòa, 2 WC và sân phơi tầng thượng. Hẻm thông 4.5m sạch sẽ, gần siêu thị Co.opmart và công viên 29/3. Thích hợp gia đình trẻ hoặc nhóm 3-4 sinh viên.',
    7500000, 75.0, '76/8 Điện Biên Phủ, Chính Gián', 3, 'NGUYEN_CAN',
    'Điều hòa,Nóng lạnh,Wifi,Ban công,Chỗ để xe,Giờ tự do,Tủ lạnh',
    'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=900&q=80',
    'Nguyễn Minh Hoàng', '0905234567', 'APPROVED', 196, 2
),
(
    'Phòng ở ghép cao cấp cho nữ sinh viên/nhân viên văn phòng',
    'Phòng rộng 30m2 chỉ ở tối đa 2 người, đã có sẵn 2 giường đơn, bàn học riêng, tủ đồ khóa riêng. Không gian cực kỳ gọn gàng, sạch sẽ, có điều hòa và máy giặt dùng chung. Tiền điện nước chia đều theo hóa đơn nhà nước.',
    1400000, 30.0, '19 Lê Duẩn, Hải Châu 1', 1, 'O_GHEP',
    'Điều hòa,Nóng lạnh,Wifi,Nội thất đầy đủ,Máy giặt,Giờ tự do',
    'https://images.unsplash.com/photo-1554995207-c18c203602cb?auto=format&fit=crop&w=900&q=80',
    'Trần Thị Thu Thảo', '0914876543', 'APPROVED', 164, 3
),
(
    'Studio ánh sáng tự nhiên, bàn làm việc rộng gần cầu Trần Thị Lý',
    'Thiết kế tối giản tone gỗ sáng, cửa kính lớn nhìn ra mảng xanh yên tĩnh. Trang bị sẵn ghế công thái học, wifi cáp quang riêng từng tầng, thích hợp cho lập trình viên hoặc freelancer làm việc từ xa. Hợp đồng linh hoạt từ 6 tháng.',
    4600000, 32.0, '88 Chương Dương, Mỹ An', 5, 'CAN_HO_MINI',
    'Điều hòa,Nóng lạnh,Wifi,Nội thất đầy đủ,Ban công,Thang máy,Khóa vân tay,Tủ lạnh',
    'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=900&q=80',
    'Nguyễn Minh Hoàng', '0905234567', 'APPROVED', 210, 2
),
(
    'Phòng trọ mới có máy lạnh, sân để xe rộng khu đô thị Hòa Xuân',
    'Khu vực đường rộng, cây xanh thoáng mát, cách trung tâm 10 phút qua cầu Nguyễn Tri Phương. Phòng có điều hòa inverter tiết kiệm điện, nóng lạnh năng lượng mặt trời, kệ bếp đá hoa cương. Không chung chủ, ra vào bằng thẻ từ.',
    2500000, 23.5, '142 Nguyễn Phước Lan, Hòa Xuân', 6, 'PHONG_TRO',
    'Điều hòa,Nóng lạnh,Wifi,Chỗ để xe,Khóa vân tay,Giờ tự do',
    'https://images.unsplash.com/photo-1536376072261-38c75010e6c9?auto=format&fit=crop&w=900&q=80',
    'Nguyễn Minh Hoàng', '0905234567', 'APPROVED', 128, 2
),
(
    'Phòng trọ ban công view thoáng gần ĐH Sư Phạm Kỹ Thuật',
    'Vị trí đắc địa ngay trung tâm quận Hải Châu, đi bộ 5 phút tới ĐH Sư Phạm Kỹ Thuật. Phòng vuông vức 20m2, có gác ngủ và khu vực học tập riêng. Nhà xe có camera giám sát, khu vực xung quanh nhiều quán ăn bình dân.',
    2600000, 20.0, '41 Cao Thắng, Thanh Bình', 1, 'PHONG_TRO',
    'Điều hòa,Wifi,Gác lửng,Ban công,Chỗ để xe,Giờ tự do',
    'https://images.unsplash.com/photo-1524758631624-e2822e304c36?auto=format&fit=crop&w=900&q=80',
    'Trần Thị Thu Thảo', '0914876543', 'APPROVED', 153, 3
),
(
    'Căn hộ dịch vụ mới 100% gần bãi biển Phạm Văn Đồng',
    'Căn hộ thiết kế hiện đại, trang bị đầy đủ tiện nghi cao cấp, dọn phòng miễn phí 1 lần/tuần. Cách biển Phạm Văn Đồng 400m, thuận tiện tập thể dục và thư giãn mỗi sáng. Có chỗ đậu ô tô trước nhà.',
    5900000, 38.0, '27 Hồ Nghinh, Phước Mỹ', 4, 'CAN_HO_MINI',
    'Điều hòa,Nóng lạnh,Wifi,Nội thất đầy đủ,Máy giặt,Thang máy,Ban công,Tủ lạnh',
    'https://images.unsplash.com/photo-1560185007-cde436f6a4d0?auto=format&fit=crop&w=900&q=80',
    'Trần Thị Thu Thảo', '0914876543', 'PENDING', 12, 3
),
(
    'Phòng trọ giá rẻ có gác lửng gần Khu công nghiệp Hòa Cầm',
    'Phòng mới sơn sửa sạch đẹp, diện tích 21m2 có gác lửng, phù hợp cho công nhân hoặc gia đình nhỏ làm việc tại KCN Hòa Cầm. Điện nước giá nhà nước, an ninh đảm bảo.',
    1700000, 21.0, '210 Cách Mạng Tháng 8, Khuê Trung', 6, 'PHONG_TRO',
    'Wifi,Gác lửng,Chỗ để xe,Giờ tự do',
    'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?auto=format&fit=crop&w=900&q=80',
    'Nguyễn Minh Hoàng', '0905234567', 'PENDING', 8, 2
);

-- 5. Bảng lịch hẹn xem phòng (Bookings)
CREATE TABLE bookings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    visitor_name VARCHAR(100) NOT NULL,
    visitor_phone VARCHAR(20) NOT NULL,
    visit_date DATE NOT NULL,
    guests INT NOT NULL DEFAULT 1,
    note VARCHAR(300) DEFAULT '',
    status ENUM('PENDING', 'CONFIRMED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_bookings_room FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE CASCADE,
    INDEX idx_bookings_room (room_id),
    INDEX idx_bookings_created (created_at DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO bookings (room_id, visitor_name, visitor_phone, visit_date, guests, note, status) VALUES
(1, 'Lê Quốc Bảo', '0935112233', DATE_ADD(CURDATE(), INTERVAL 1 DAY), 2, 'Xem phòng khoảng 17h chiều sau giờ học', 'PENDING'),
(2, 'Phạm Ngọc Anh', '0988445566', DATE_ADD(CURDATE(), INTERVAL 2 DAY), 1, 'Muốn thuê lâu dài từ tháng sau', 'CONFIRMED');
