-- ============================================================================
-- TroTot3T - Hệ thống Tìm kiếm & Quản lý Nhà trọ Đà Nẵng (JSP-Servlet MVC)
-- Database Schema & Dữ liệu thực tế 28 phòng trọ phủ đều 6 quận (UTF8MB4)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS trotot_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE trotot_db;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS chat_messages;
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
    avatar_url VARCHAR(500) NOT NULL DEFAULT '',
    role ENUM('USER', 'ADMIN') NOT NULL DEFAULT 'USER',
    status ENUM('ACTIVE', 'LOCKED') NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_users_role (role),
    INDEX idx_users_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Bảng quận / huyện tại Đà Nẵng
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
    gallery_urls VARCHAR(1500) NOT NULL DEFAULT '',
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

-- 5. Bảng tin nhắn chat trực tiếp giữa khách thuê và chủ phòng
CREATE TABLE chat_messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    owner_id INT NOT NULL,
    peer_user_id INT NOT NULL,
    sender_user_id INT NOT NULL,
    sender_name VARCHAR(100) NOT NULL,
    sender_phone VARCHAR(20) NOT NULL DEFAULT '',
    sender_role ENUM('TENANT', 'OWNER') NOT NULL DEFAULT 'TENANT',
    message VARCHAR(600) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_chat_room FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE CASCADE,
    CONSTRAINT fk_chat_owner FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_chat_peer FOREIGN KEY (peer_user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_chat_room_peer_created (room_id, peer_user_id, created_at ASC),
    INDEX idx_chat_owner_created (owner_id, created_at DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- Dữ liệu mẫu Quận / Huyện Đà Nẵng
-- ============================================================================
INSERT INTO districts (id, name, city) VALUES
(1, 'Hải Châu', 'Đà Nẵng'),
(2, 'Liên Chiểu', 'Đà Nẵng'),
(3, 'Thanh Khê', 'Đà Nẵng'),
(4, 'Sơn Trà', 'Đà Nẵng'),
(5, 'Ngũ Hành Sơn', 'Đà Nẵng'),
(6, 'Cẩm Lệ', 'Đà Nẵng');

-- ============================================================================
-- Tài khoản mẫu (password_hash tự động chuyển sang PBKDF2WithHmacSHA256 khi chạy app)
--   admin   / Admin@123
--   chutro1 / User@123
--   chutro2 / User@123
--   chutro3 / User@123
--   chutro4 / User@123
--   khach1, khach2, khach3 / User@123
-- ============================================================================
INSERT INTO users (id, username, password_hash, full_name, phone, email, avatar_url, role, status) VALUES
(1, 'admin',   'SEED_ADMIN', 'Admin TROTOT', '0905100100', 'admin@gmail.com',        '/trotot/assets/img/avatars/avatar-admin.jpg', 'ADMIN', 'ACTIVE'),
(2, 'chutro1', 'SEED_USER',  'Nguyễn Minh Hoàng',      '0905234567', 'hoang.nguyen@gmail.com', '/trotot/assets/img/avatars/avatar-hoang.jpg', 'USER', 'ACTIVE'),
(3, 'chutro2', 'SEED_USER',  'Trần Thị Thu Thảo',      '0914876543', 'thao.tran@gmail.com',    '/trotot/assets/img/avatars/avatar-thao.jpg',  'USER', 'ACTIVE'),
(4, 'chutro3', 'SEED_USER',  'Lê Văn Nam',             '0935678910', 'nam.le@gmail.com',       '/trotot/assets/img/avatars/avatar-nam.jpg',   'USER', 'ACTIVE'),
(5, 'chutro4', 'SEED_USER',  'Phạm Thị Hương',         '0983456789', 'huong.pham@gmail.com',   '/trotot/assets/img/avatars/avatar-huong.jpg', 'USER', 'ACTIVE'),
(6, 'khach1',  'SEED_USER',  'Trần Minh Quân',         '0905889911', 'quan.tran@gmail.com',    '', 'USER', 'ACTIVE'),
(7, 'khach2',  'SEED_USER',  'Nguyễn Thảo Vy',         '0935443322', 'vy.nguyen@gmail.com',     '', 'USER', 'ACTIVE'),
(8, 'khach3',  'SEED_USER',  'Phạm Đức Anh',           '0912345678', 'anh.pham@gmail.com',      '', 'USER', 'ACTIVE');

-- ============================================================================
-- 28 tin đăng phòng trọ thực tế tại Đà Nẵng (26 APPROVED + 2 PENDING)
-- ============================================================================
INSERT INTO rooms (title, description, price, area, address, district_id, room_type, amenities, image_url, contact_name, contact_phone, status, views, owner_id) VALUES
(
    'Phòng trọ mới xây có gác lửng, kệ bếp riêng gần ĐH Bách Khoa',
    'Phòng mới hoàn thiện 100% tại kiệt rộng 4m Nguyễn Lương Bằng, đi bộ 4 phút tới cổng chính ĐH Bách Khoa. Có gác lửng đúc, bồn rửa chén đá granite, cửa sổ lớn đón gió thoáng. Khóa cổng vân tay, camera 24/7, giờ giấc tự do không chung chủ. Điện 3.500đ/kWh, nước 50k/người.',
    2200000, 22.0, 'K82/83B Nguyễn Lương Bằng, Hòa Khánh Bắc', 2, 'PHONG_TRO',
    'Wifi,Gác lửng,Chỗ để xe,Khóa vân tay,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-01.jpg',
    'Nguyễn Minh Hoàng', '0905234567', 'APPROVED', 342, 2
),
(
    'Phòng trọ sinh viên sạch sẽ có điều hòa, bàn học gần ĐH Sư Phạm',
    'Phòng nằm ngay khu dân cư an ninh gần chợ Hòa Khánh và ĐH Sư Phạm Đà Nẵng. Trang bị sẵn giường gỗ, bàn học, điều hòa inverter, quạt trần, wifi cáp quang từng tầng. Sân để xe tầng trệt rộng rãi có mái che, khu vực cao ráo không ngập nước mùa mưa.',
    1850000, 18.0, 'K34/35 Âu Cơ, Hòa Khánh Bắc', 2, 'PHONG_TRO',
    'Điều hòa,Wifi,Chỗ để xe,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-02.jpg',
    'Lê Văn Nam', '0935678910', 'APPROVED', 289, 4
),
(
    'Căn hộ mini full nội thất, có sofa và bếp từ trung tâm Hải Châu',
    'Căn hộ studio 35m² ngay trục Hoàng Diệu, cách cầu Rồng 5 phút chạy xe. Đầy đủ nội thất: giường nệm, tủ đồ lớn, sofa thư giãn, bếp từ, tủ lạnh, điều hòa, thang máy. Dọn vệ sinh hành lang mỗi ngày, phù hợp nhân viên văn phòng hoặc cặp đôi.',
    5200000, 35.0, '118 Hoàng Diệu, Phước Ninh', 1, 'CAN_HO_MINI',
    'Điều hòa,Nóng lạnh,Wifi,Nội thất đầy đủ,Máy giặt,Thang máy,Tủ lạnh,Khóa vân tay',
    '/trotot/assets/img/rooms/phong-tro-03.webp',
    'Trần Thị Thu Thảo', '0914876543', 'APPROVED', 418, 3
),
(
    'Phòng trọ gác lửng gỗ ban công ngập nắng khu Thanh Vinh',
    'Phòng thiết kế gác lửng gỗ ấm cúng, cửa kính ban công thoáng mát cả ngày. Có sẵn bồn rửa chén, WC khép kín sạch sẽ, wifi tốc độ cao miễn phí. Gần trường ĐH Bách Khoa, CĐ Kinh tế Kế hoạch và KCN Hòa Khánh.',
    2600000, 24.0, 'Đường Thanh Vinh 10, Hòa Khánh Bắc', 2, 'PHONG_TRO',
    'Điều hòa,Nóng lạnh,Wifi,Gác lửng,Ban công,Chỗ để xe,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-04.webp',
    'Nguyễn Minh Hoàng', '0905234567', 'APPROVED', 267, 2
),
(
    'Căn hộ studio có bếp riêng gần biển Mỹ Khê, đường An Thượng',
    'Studio sáng sủa 28m² cách biển Mỹ Khê 5 phút đi bộ. Đầy đủ tủ bếp trên dưới, giường nệm lò xo, máy lạnh, máy nước nóng, cửa sổ lớn thoáng gió biển. Khu vực tập trung nhiều quán cà phê, siêu thị mini và an ninh tốt.',
    4300000, 28.0, '32 An Thượng 15, Mỹ An', 5, 'CAN_HO_MINI',
    'Điều hòa,Nóng lạnh,Wifi,Nội thất đầy đủ,Tủ lạnh,Ban công,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-05.webp',
    'Phạm Thị Hương', '0983456789', 'APPROVED', 312, 5
),
(
    'Phòng trọ gác lửng mới sơn sửa kiệt 129 Phạm Như Xương',
    'Phòng diện tích 21m² gồm trệt 14m² và gác 7m², rất gọn gàng cho 1-2 sinh viên ở. Khu trọ yên tĩnh, lối đi riêng không chung chủ, cổng khóa vân tay an toàn, camera giám sát 24/24.',
    1650000, 21.0, 'K129/42 Phạm Như Xương, Hòa Khánh Nam', 2, 'PHONG_TRO',
    'Wifi,Gác lửng,Chỗ để xe,Khóa vân tay,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-06.webp',
    'Lê Văn Nam', '0935678910', 'APPROVED', 194, 4
),
(
    'Căn hộ mini ban công thoáng đường Nguyễn Văn Linh trung tâm',
    'Vị trí vàng ngay tuyến Nguyễn Văn Linh gần ĐH Duy Tân, sân bay và cầu Rồng. Nội thất mới 100%, khóa thẻ từ, có máy giặt riêng, hầm để xe rộng. Hợp đồng 6 tháng hoặc 1 năm minh bạch.',
    5800000, 36.0, '84 Nguyễn Văn Linh, Nam Dương', 1, 'CAN_HO_MINI',
    'Điều hòa,Nóng lạnh,Wifi,Nội thất đầy đủ,Máy giặt,Thang máy,Ban công,Tủ lạnh',
    '/trotot/assets/img/rooms/phong-tro-07.webp',
    'Trần Thị Thu Thảo', '0914876543', 'APPROVED', 355, 3
),
(
    'Phòng trọ khép kín giá mềm gần ĐH Kinh Tế, đường Châu Thị Vĩnh Tế',
    'Phòng rộng 20m² có kệ bếp nấu ăn và toilet khép kín. Đi bộ 3 phút tới ĐH Kinh Tế Đà Nẵng, gần chợ Bắc Mỹ An ăn uống cực rẻ. Có chỗ để xe miễn phí, giờ giấc thoải mái.',
    2100000, 20.0, 'K45 Châu Thị Vĩnh Tế, Mỹ An', 5, 'PHONG_TRO',
    'Nóng lạnh,Wifi,Chỗ để xe,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-08.webp',
    'Phạm Thị Hương', '0983456789', 'APPROVED', 278, 5
),
(
    'Phòng trọ bình dân kiệt Tôn Đức Thắng gần Bến xe Trung Tâm',
    'Phòng giá sinh viên 1,45 triệu/tháng, sạch sẽ, lát gạch men sáng, có quạt treo tường và kệ bếp. Rất gần Bến xe Trung Tâm và ngã ba Huế, thuận tiện đi lại khắp thành phố.',
    1450000, 16.0, 'K243 Tôn Đức Thắng, Hòa Minh', 2, 'PHONG_TRO',
    'Wifi,Chỗ để xe,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-09.webp',
    'Lê Văn Nam', '0935678910', 'APPROVED', 221, 4
),
(
    'Căn hộ 1 phòng ngủ tách bếp view sông Hàn đường Trần Hưng Đạo',
    'Căn hộ 42m² tách biệt phòng khách và phòng ngủ, ban công rộng nhìn ra cầu Sông Hàn. Trang bị đầy đủ sofa, TV thông minh, bếp hồng ngoại, hút mùi, máy giặt cửa trước. Tòa nhà có bảo vệ trực 24/24 và PCCC đạt chuẩn.',
    6800000, 42.0, '245 Trần Hưng Đạo, An Hải Tây', 4, 'CAN_HO_MINI',
    'Điều hòa,Nóng lạnh,Wifi,Nội thất đầy đủ,Máy giặt,Thang máy,Ban công,Tủ lạnh,Khóa vân tay',
    '/trotot/assets/img/rooms/phong-tro-10.webp',
    'Trần Thị Thu Thảo', '0914876543', 'APPROVED', 402, 3
),
(
    'Nhà nguyên căn 2 tầng 2 phòng ngủ hẻm ô tô đường Điện Biên Phủ',
    'Nhà nguyên căn kiên cố 75m² gồm phòng khách, bếp rộng, 2 phòng ngủ đều có điều hòa, 2 WC và sân phơi tầng thượng. Hẻm thông 4.5m gần Co.opmart và công viên 29/3. Thích hợp gia đình trẻ hoặc nhóm 4 sinh viên.',
    7500000, 75.0, '76/8 Điện Biên Phủ, Chính Gián', 3, 'NGUYEN_CAN',
    'Điều hòa,Nóng lạnh,Wifi,Ban công,Chỗ để xe,Giờ tự do,Tủ lạnh',
    '/trotot/assets/img/rooms/phong-tro-11.webp',
    'Nguyễn Minh Hoàng', '0905234567', 'APPROVED', 319, 2
),
(
    'Phòng ở ghép cao cấp cho nữ sinh viên/văn phòng đường Lê Duẩn',
    'Phòng rộng 30m² ở tối đa 2 bạn nữ, đã có sẵn 2 giường đơn, bàn học riêng, tủ khóa riêng. Phòng mát mẻ, có điều hòa, máy giặt dùng chung, chia điện nước theo hóa đơn nhà nước.',
    1350000, 30.0, '19 Lê Duẩn, Hải Châu 1', 1, 'O_GHEP',
    'Điều hòa,Nóng lạnh,Wifi,Nội thất đầy đủ,Máy giặt,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-12.webp',
    'Trần Thị Thu Thảo', '0914876543', 'APPROVED', 198, 3
),
(
    'Studio ánh sáng tự nhiên, bàn làm việc rộng gần cầu Trần Thị Lý',
    'Thiết kế tối giản tone gỗ sáng, cửa kính lớn nhìn ra mảng xanh yên tĩnh. Trang bị ghế công thái học, wifi cáp quang riêng từng tầng, thích hợp lập trình viên hoặc freelancer. Hợp đồng linh hoạt từ 6 tháng.',
    4600000, 32.0, '88 Chương Dương, Mỹ An', 5, 'CAN_HO_MINI',
    'Điều hòa,Nóng lạnh,Wifi,Nội thất đầy đủ,Ban công,Thang máy,Khóa vân tay,Tủ lạnh',
    '/trotot/assets/img/rooms/phong-tro-13.webp',
    'Nguyễn Minh Hoàng', '0905234567', 'APPROVED', 264, 2
),
(
    'Phòng trọ mới có máy lạnh, sân để xe rộng khu đô thị Hòa Xuân',
    'Đường rộng rãi nhiều cây xanh, cách trung tâm 10 phút qua cầu Nguyễn Tri Phương. Phòng có điều hòa inverter tiết kiệm điện, nóng lạnh năng lượng mặt trời, kệ bếp đá hoa cương, ra vào thẻ từ.',
    2500000, 23.5, '142 Nguyễn Phước Lan, Hòa Xuân', 6, 'PHONG_TRO',
    'Điều hòa,Nóng lạnh,Wifi,Chỗ để xe,Khóa vân tay,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-14.webp',
    'Nguyễn Minh Hoàng', '0905234567', 'APPROVED', 175, 2
),
(
    'Phòng trọ ban công view thoáng gần ĐH Sư Phạm Kỹ Thuật',
    'Ngay trung tâm Hải Châu, đi bộ 5 phút tới ĐH Sư Phạm Kỹ Thuật. Phòng vuông vức 20m², có gác ngủ và góc học tập riêng. Nhà xe có camera giám sát, xung quanh nhiều quán ăn sinh viên.',
    2600000, 20.0, '41 Cao Thắng, Thanh Bình', 1, 'PHONG_TRO',
    'Điều hòa,Wifi,Gác lửng,Ban công,Chỗ để xe,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-15.webp',
    'Trần Thị Thu Thảo', '0914876543', 'APPROVED', 243, 3
),
(
    'Căn hộ dịch vụ mới 100% gần bãi biển Phạm Văn Đồng',
    'Căn hộ hiện đại đầy đủ tiện nghi cao cấp, dọn phòng miễn phí 1 lần/tuần. Cách biển Phạm Văn Đồng 400m, thuận tiện tập thể dục và đi làm trung tâm. Có chỗ đậu xe thoải mái.',
    5900000, 38.0, '27 Hồ Nghinh, Phước Mỹ', 4, 'CAN_HO_MINI',
    'Điều hòa,Nóng lạnh,Wifi,Nội thất đầy đủ,Máy giặt,Thang máy,Ban công,Tủ lạnh',
    '/trotot/assets/img/rooms/phong-tro-16.webp',
    'Phạm Thị Hương', '0983456789', 'APPROVED', 231, 5
),
(
    'Phòng trọ giá rẻ gần Khu công nghiệp Hòa Cầm, lối đi riêng',
    'Phòng mới sơn sửa sạch đẹp, diện tích 21m² có gác lửng, phù hợp công nhân hoặc gia đình nhỏ làm việc tại KCN Hòa Cầm. Điện nước giá nhà nước, khu dân cư an ninh.',
    1600000, 21.0, '210 Cách Mạng Tháng 8, Khuê Trung', 6, 'PHONG_TRO',
    'Wifi,Gác lửng,Chỗ để xe,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-17.webp',
    'Lê Văn Nam', '0935678910', 'APPROVED', 184, 4
),
(
    'Phòng trọ khép kín có điều hòa kiệt Hải Hồ, quận Hải Châu',
    'Khu vực trung tâm gần nhiều trường đại học, bệnh viện và chợ Đống Đa. Phòng 19m² sạch sẽ, có sẵn điều hòa, bình nóng lạnh, gác lửng gỗ, giờ giấc tự do 24/24.',
    2300000, 19.0, 'K18/6 Hải Hồ, Thanh Bình', 1, 'PHONG_TRO',
    'Điều hòa,Nóng lạnh,Wifi,Gác lửng,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-18.webp',
    'Trần Thị Thu Thảo', '0914876543', 'APPROVED', 209, 3
),
(
    'Căn hộ mini khu Dương Đình Nghệ, gần cầu Sông Hàn và Vincom',
    'Phòng rộng 33m² thiết kế trẻ trung, có tủ bếp riêng, tủ lạnh, máy giặt chung sân thượng, thang máy. Gần tuyến Võ Nguyên Giáp và Phạm Văn Đồng, rất tiện cho nhân viên văn phòng hoặc người nước ngoài.',
    4400000, 33.0, '95 Dương Đình Nghệ, An Hải Bắc', 4, 'CAN_HO_MINI',
    'Điều hòa,Nóng lạnh,Wifi,Nội thất đầy đủ,Thang máy,Tủ lạnh,Khóa vân tay',
    '/trotot/assets/img/rooms/phong-tro-19.webp',
    'Phạm Thị Hương', '0983456789', 'APPROVED', 187, 5
),
(
    'Phòng studio tone gỗ ấm áp tại khu đô thị FPT City Đà Nẵng',
    'Phòng mới bàn giao cách ĐH FPT và khu phức hợp FPT Complex chỉ 3 phút di chuyển. Nội thất gỗ sồi đồng bộ, điều hòa, nóng lạnh, ban công đón nắng sáng, môi trường cực kỳ yên tĩnh.',
    3800000, 30.0, 'Lô 18 Khu Đô Thị FPT City, Hòa Hải', 5, 'CAN_HO_MINI',
    'Điều hòa,Nóng lạnh,Wifi,Nội thất đầy đủ,Ban công,Chỗ để xe,Khóa vân tay',
    '/trotot/assets/img/rooms/phong-tro-20.webp',
    'Phạm Thị Hương', '0983456789', 'APPROVED', 295, 5
),
(
    'Nhà nguyên căn 3 phòng ngủ gần biển Sơn Trà, đường Võ Nguyên Giáp',
    'Nhà mặt kiệt lớn 60m² gồm 1 trệt 1 lầu, 3 phòng ngủ máy lạnh, phòng khách rộng và bếp đầy đủ tủ kệ. Phù hợp gia đình đông người hoặc nhóm bạn đi làm thuê lâu dài.',
    8200000, 60.0, '140/12 Võ Nguyên Giáp, Mân Thái', 4, 'NGUYEN_CAN',
    'Điều hòa,Nóng lạnh,Wifi,Ban công,Chỗ để xe,Máy giặt,Tủ lạnh',
    '/trotot/assets/img/rooms/phong-tro-21.webp',
    'Nguyễn Minh Hoàng', '0905234567', 'APPROVED', 228, 2
),
(
    'Phòng trọ mới có kệ bếp đá, tủ lạnh mini đường Lê Độ Thanh Khê',
    'Phòng 22m² ngay trung tâm Thanh Khê gần biển Nguyễn Tất Thành. Đã trang bị sẵn kệ bếp riêng, điều hòa, nóng lạnh, wifi mạnh. Chủ nhà thân thiện, hỗ trợ đăng ký tạm trú.',
    2400000, 22.0, '134 Lê Độ, Chính Gián', 3, 'PHONG_TRO',
    'Điều hòa,Nóng lạnh,Wifi,Tủ lạnh,Chỗ để xe,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-22.webp',
    'Lê Văn Nam', '0935678910', 'APPROVED', 162, 4
),
(
    'Tìm nam ở ghép phòng rộng 26m² gần cổng ĐH Bách Khoa Đà Nẵng',
    'Hiện phòng có 1 bạn sinh viên năm 3 Bách Khoa ở gọn gàng, sạch sẽ, cần tìm thêm 1 bạn nam ở ghép chia sẻ tiền phòng. Phòng có gác lửng, wifi, để xe miễn phí, điện 3.5k/số.',
    950000, 26.0, 'K12 Ngô Sĩ Liên, Hòa Khánh Bắc', 2, 'O_GHEP',
    'Wifi,Gác lửng,Chỗ để xe,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-23.webp',
    'Lê Văn Nam', '0935678910', 'APPROVED', 153, 4
),
(
    'Phòng trọ cao cấp đường Ông Ích Khiêm, trung tâm quận Hải Châu',
    'Phòng mới sửa rộng 26m², nội thất cơ bản gồm giường, tủ đồ, máy lạnh, kệ bếp nhỏ. Khu dân cư yên tĩnh gần chợ Cồn và siêu thị BigC/GO!. Lối đi riêng hoàn toàn.',
    3400000, 26.0, '215/4 Ông Ích Khiêm, Hải Châu 2', 1, 'PHONG_TRO',
    'Điều hòa,Nóng lạnh,Wifi,Nội thất đầy đủ,Khóa vân tay,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-24.webp',
    'Trần Thị Thu Thảo', '0914876543', 'APPROVED', 214, 3
),
(
    'Phòng trọ ban công phơi đồ riêng đường Bùi Tá Hán, Ngũ Hành Sơn',
    'Cách đường Ngũ Hành Sơn 100m, tiện di chuyển ĐH Kinh Tế và biển Mỹ Khê. Phòng 25m² có điều hòa, nóng lạnh, ban công riêng, chỗ để xe có bảo vệ trông coi.',
    2900000, 25.0, '112 Bùi Tá Hán, Khuê Mỹ', 5, 'PHONG_TRO',
    'Điều hòa,Nóng lạnh,Wifi,Ban công,Chỗ để xe,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-25.webp',
    'Phạm Thị Hương', '0983456789', 'APPROVED', 176, 5
),
(
    'Nhà nguyên căn 2 phòng ngủ sân rộng gần cầu Cẩm Lệ, Ông Ích Đường',
    'Nhà cấp 4 có gác lửng rộng 80m², sân trước đậu được nhiều xe máy và ô tô nhỏ. 2 phòng ngủ riêng biệt, bếp rộng, khu vực thoáng mát phù hợp hộ gia đình ở lâu dài.',
    7200000, 80.0, '46 Ông Ích Đường, Hòa Thọ Đông', 6, 'NGUYEN_CAN',
    'Điều hòa,Nóng lạnh,Wifi,Chỗ để xe,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-26.webp',
    'Nguyễn Minh Hoàng', '0905234567', 'APPROVED', 148, 2
),
(
    'Phòng trọ giá rẻ đường Hà Huy Tập quận Thanh Khê (tin chờ duyệt)',
    'Phòng 17m² sạch sẽ, gần công viên và chợ Thanh Khê, giờ giấc tự do, wifi miễn phí. Phù hợp sinh viên hoặc người đi làm độc thân cần tiết kiệm chi phí.',
    1750000, 17.0, '58/14 Hà Huy Tập, Hòa Khê', 3, 'PHONG_TRO',
    'Wifi,Chỗ để xe,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-27.webp',
    'Lê Văn Nam', '0935678910', 'PENDING', 15, 4
),
(
    'Phòng trọ sinh viên đường Ngô Quyền quận Sơn Trà (tin chờ duyệt)',
    'Phòng 20m² mới quét vôi sạch sẽ, gần cầu Sông Hàn và chợ Nại Hiên Đông, có chỗ để xe riêng và camera an ninh.',
    2100000, 20.0, 'K62 Ngô Quyền, An Hải Bắc', 4, 'PHONG_TRO',
    'Nóng lạnh,Wifi,Chỗ để xe,Giờ tự do',
    '/trotot/assets/img/rooms/phong-tro-28.jpg',
    'Phạm Thị Hương', '0983456789', 'PENDING', 9, 5
);

UPDATE rooms SET created_at = DATE_SUB(NOW(), INTERVAL ((id - 1) * 6) HOUR) WHERE id > 5;

-- Gắn bộ ảnh các góc chụp thật của cùng một phòng trọ (tin 1 ảnh giữ rỗng để chỉ hiện 1 ảnh)
UPDATE rooms SET gallery_urls = '/trotot/assets/img/rooms/phong-tro-04-2.webp,/trotot/assets/img/rooms/phong-tro-04-3.webp' WHERE id = 4;
UPDATE rooms SET gallery_urls = '/trotot/assets/img/rooms/phong-tro-06-2.webp,/trotot/assets/img/rooms/phong-tro-06-3.webp' WHERE id = 6;
UPDATE rooms SET gallery_urls = '/trotot/assets/img/rooms/phong-tro-08-2.webp,/trotot/assets/img/rooms/phong-tro-08-3.webp' WHERE id = 8;
UPDATE rooms SET gallery_urls = '/trotot/assets/img/rooms/phong-tro-10-2.webp,/trotot/assets/img/rooms/phong-tro-10-3.webp' WHERE id = 10;
UPDATE rooms SET gallery_urls = '/trotot/assets/img/rooms/phong-tro-12-2.webp,/trotot/assets/img/rooms/phong-tro-12-3.webp' WHERE id = 12;
UPDATE rooms SET gallery_urls = '/trotot/assets/img/rooms/phong-tro-13-2.webp,/trotot/assets/img/rooms/phong-tro-13-3.webp' WHERE id = 13;
UPDATE rooms SET gallery_urls = '/trotot/assets/img/rooms/phong-tro-15-2.webp' WHERE id = 15;
UPDATE rooms SET gallery_urls = '/trotot/assets/img/rooms/phong-tro-22-2.webp,/trotot/assets/img/rooms/phong-tro-22-3.webp' WHERE id = 22;
UPDATE rooms SET gallery_urls = '/trotot/assets/img/rooms/phong-tro-23-2.webp,/trotot/assets/img/rooms/phong-tro-23-3.webp' WHERE id = 23;
UPDATE rooms SET gallery_urls = '/trotot/assets/img/rooms/phong-tro-24-2.webp' WHERE id = 24;

-- Dữ liệu mẫu tin nhắn chat 1-1 giữa khách thuê (peer_user_id) và chủ trọ (owner_id)
INSERT INTO chat_messages (room_id, owner_id, peer_user_id, sender_user_id, sender_name, sender_phone, sender_role, message, created_at) VALUES
(6, 4, 6, 6, 'Trần Minh Quân', '0905889911', 'TENANT', 'Chào anh Nam, phòng gác lửng kiệt 129 Phạm Như Xương còn trống không ạ?', DATE_SUB(NOW(), INTERVAL 45 MINUTE)),
(6, 4, 6, 4, 'Lê Văn Nam', '0935678910', 'OWNER', 'Chào bạn, phòng vẫn còn nhé. Điện 3.5k/số, nước 60k/người, giờ giấc tự do không chung chủ ạ.', DATE_SUB(NOW(), INTERVAL 32 MINUTE)),
(1, 2, 7, 7, 'Nguyễn Thảo Vy', '0935443322', 'TENANT', 'Anh Hoàng ơi cho em hỏi phòng này có chỗ nấu ăn và để xe riêng không ạ?', DATE_SUB(NOW(), INTERVAL 2 HOUR)),
(1, 2, 7, 2, 'Nguyễn Minh Hoàng', '0905234567', 'OWNER', 'Có đầy đủ kệ bếp riêng và sân để xe có khóa vân tay nha em.', DATE_SUB(NOW(), INTERVAL 95 MINUTE)),
(4, 2, 8, 8, 'Phạm Đức Anh', '0912345678', 'TENANT', 'Phòng gác lửng gỗ này khi nào có thể qua xem trực tiếp được ạ?', DATE_SUB(NOW(), INTERVAL 20 MINUTE));
