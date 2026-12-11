# TroTot3T — Hệ thống Tìm kiếm, Kết nối & Quản lý Nhà trọ Đà Nẵng (JSP-Servlet MVC)

Đồ án nhóm môn **Công nghệ Web**: Xây dựng nền tảng tìm kiếm, kết nối trực tiếp giữa người thuê và chủ trọ tại Đà Nẵng theo mô hình **Java Web (JSP - Servlet MVC thuần)**, sử dụng **MySQL / MariaDB (XAMPP)**, tích hợp **Phân quyền 3 cấp (RBAC)**, **Chat trực tiếp 1-1 kiểu Messenger**, **Custom Thread-Safe JDBC Connection Pool**, **Cân bằng tải Apache `mod_proxy_balancer` + 2 Node Tomcat** và **Bảo mật nhiều lớp chuẩn OWASP**.

---

## 1. Công nghệ & Kiến trúc sử dụng

| Thành phần | Công nghệ / Giải pháp |
| :--- | :--- |
| **Backend** | Java 11+, Servlet API, JSP + JSTL 1.2 (kiến trúc chuẩn **Controller -> BO -> DAO -> Bean**) |
| **Frontend** | HTML5, CSS3 thuần (Responsive, Sticky Sidebar, 3D Flip Card Auth, Floating Messenger Widget, Toast Notification), Vanilla JavaScript ES5/ES6 (không dùng thư viện JS nặng) |
| **Icon & Font** | Google Fonts (`Roboto`), **Flaticon UIcons** (`uicons-bold-rounded`, `uicons-solid-rounded`) |
| **Cơ sở dữ liệu** | MySQL / MariaDB (`utf8mb4_unicode_ci`) kết nối qua JDBC `mysql-connector-j` |
| **Quản lý kết nối DB** | Tự xây dựng `ConnectionPool` đa luồng dùng `LinkedBlockingQueue` + Java Dynamic Proxy |
| **Cân bằng tải (Cluster)** | Apache HTTP Server (`mod_proxy_balancer`, cổng `8080`) phân phối Round-Robin + Sticky Session sang 2 node Tomcat (`node1:8081`, `node2:8082`), hoặc chạy qua Tomcat XAMPP (`8888`) |
| **Bảo mật** | `PBKDF2WithHmacSHA256`, CSRF Synchronizer Token, RBAC Filter, Security Headers (CSP, `X-Frame-Options: DENY`, `nosniff`), Rate Limiter, PreparedStatement, Magic Bytes file upload check |

---

## 2. Cấu trúc thư mục dự án

```text
BTNhom/
├── src/
│   ├── controller/
│   │   ├── SecurityHeadersFilter.java   # Thiết lập UTF-8, CSP, X-Frame-Options, cấp CSRF Token, X-Served-By
│   │   ├── CsrfFilter.java              # Kiểm tra _csrf / X-CSRF-Token trên mọi POST/PUT/DELETE
│   │   ├── AuthFilter.java              # Phân quyền RBAC bảo vệ /user/* và /admin/*
│   │   ├── AppContextListener.java      # Khởi tạo ConnectionPool, mã hóa mật khẩu seed khi khởi động
│   │   ├── HomeServlet.java             # Trang chủ: tìm kiếm, lọc đa tiêu chí, sắp xếp, phân trang
│   │   ├── RoomDetailServlet.java       # Chi tiết phòng, bộ ảnh gallery, tăng lượt xem thật, chat 1-1
│   │   ├── ChatServlet.java             # API Chat trực tiếp (/chat GET/POST JSON, phân luồng theo cặp 1-1)
│   │   ├── LoginServlet.java            # Đăng nhập (hỗ trợ returnUrl, RateLimiter, chống Session Fixation)
│   │   ├── RegisterServlet.java         # Đăng ký tài khoản mới (ép quyền USER)
│   │   ├── LogoutServlet.java           # Đăng xuất (hủy session qua POST + CSRF)
│   │   ├── ProfileServlet.java          # Hồ sơ cá nhân (/user/profile): sửa thông tin, upload avatar, đổi mật khẩu
│   │   ├── MyRoomsServlet.java          # Danh sách tin phòng của thành viên (/user/my-rooms)
│   │   ├── RoomCreateServlet.java       # Đăng tin phòng trọ mới + upload ảnh kiểm tra Magic Bytes
│   │   ├── RoomEditServlet.java         # Cập nhật tin phòng + chuyển trạng thái Đã cho thuê
│   │   ├── RoomDeleteServlet.java       # Xóa tin phòng (kiểm tra quyền sở hữu chống IDOR)
│   │   ├── RoomFormHelper.java          # Helper đọc multipart & validate dữ liệu phòng trọ
│   │   ├── AdminDashboardServlet.java   # Tổng quan quản trị: KPI, phân bố quận, Pool stats, Audit Logs
│   │   ├── AdminRoomServlet.java        # Duyệt / Ẩn / Xóa / Lọc toàn bộ tin phòng
│   │   ├── AdminUserServlet.java        # Khóa / Mở khóa / Xóa tài khoản thành viên
│   │   └── HealthServlet.java           # Endpoint JSON (/health) giám sát node & Connection Pool
│   └── model/
│       ├── bean/                        # User, Room, District, ChatMessage, AuditLog
│       ├── bo/                          # Business Objects & Utils (PasswordUtil, CsrfTokenUtil, HtmlSanitizer, RateLimiter)
│       └── dao/                         # ConnectionPool, AppConfig, UserDAO, RoomDAO, DistrictDAO, ChatDAO, AuditLogDAO
├── web/
│   ├── assets/
│   │   ├── css/style.css                # Toàn bộ giao diện chuẩn Portal (không phụ thuộc framework CSS ngoài)
│   │   ├── js/app.js                    # Tương tác UI: Sort dropdown, Gallery, Saved Favorites, Messenger Widget, Toast
│   │   └── img/                         # Ảnh phòng trọ thực tế (28 phòng + ảnh góc phụ) và avatar chủ trọ
│   └── WEB-INF/
│       ├── web.xml                      # Đăng ký Filter chain & Servlet mapping
│       ├── lib/                         # JSTL & MySQL Connector JARs
│       └── views/
│           ├── fragments/               # header.jsp, footer.jsp (kèm Messenger Widget), brand-logo.jspf, auth-flip-card.jspf
│           ├── home.jsp                 # Trang chủ danh sách tin + bộ lọc + sắp xếp
│           ├── room-detail.jsp          # Chi tiết phòng + Card liên hệ chính chủ + Chat nhanh
│           ├── login.jsp / register.jsp # Thẻ lật 3D Đăng nhập <-> Tạo tài khoản
│           ├── profile.jsp              # Cập nhật hồ sơ, ảnh đại diện & đổi mật khẩu
│           ├── my-rooms.jsp             # Quản lý tin phòng đã đăng của thành viên
│           ├── room-form.jsp            # Form Đăng tin / Sửa tin phòng trọ
│           ├── admin-dashboard.jsp      # Dashboard quản trị & giám sát hiệu năng hệ thống
│           ├── admin-rooms.jsp          # Quản lý & kiểm duyệt toàn bộ tin phòng
│           ├── admin-users.jsp          # Quản lý thành viên (Khóa / Mở khóa / Xóa)
│           └── error.jsp                # Trang thông báo lỗi thân thiện (403, 404, 500)
├── database/schema.sql                  # Schema 5 bảng & dữ liệu mẫu 28 phòng phủ đều 6 quận Đà Nẵng
└── deploy/                              # Cấu hình Apache Load Balancer & script chạy cụm 2 Node Tomcat
```

---

## 3. Thiết kế Cơ sở dữ liệu (`trotot_db`)

Hệ thống sử dụng 5 bảng chính chuẩn `InnoDB` (`utf8mb4_unicode_ci`):

1. **`users`**: Lưu tài khoản hệ thống (`id`, `username`, `password_hash`, `full_name`, `phone`, `email`, `avatar_url`, `role` `ENUM('USER','ADMIN')`, `status` `ENUM('ACTIVE','LOCKED')`, `created_at`).
2. **`districts`**: 6 quận trọng điểm tại Đà Nẵng (`Hải Châu`, `Liên Chiểu`, `Thanh Khê`, `Sơn Trà`, `Ngũ Hành Sơn`, `Cẩm Lệ`).
3. **`rooms`**: Thông tin phòng trọ (`title`, `description`, `price`, `area`, `address`, `district_id`, `room_type`, `amenities`, `image_url`, `gallery_urls`, `contact_name`, `contact_phone`, `status` `PENDING|APPROVED|RENTED|HIDDEN`, `views`, `owner_id`, `created_at`, `updated_at`).
4. **`chat_messages`**: Lưu lịch sử nhắn tin trực tiếp 1-1 giữa khách thuê và chủ phòng (`room_id`, `owner_id`, `peer_user_id`, `sender_user_id`, `sender_name`, `sender_phone`, `sender_role` `TENANT|OWNER`, `message`, `created_at`).
   - *Thiết kế cặp `(room_id, peer_user_id)`*: Mỗi khách hàng nhắn hỏi cùng một phòng sẽ được tách thành một hội thoại 1-1 riêng biệt hoàn toàn; khách hàng chỉ xem được đoạn chat của chính mình, còn chủ trọ nhìn thấy từng hội thoại riêng với từng khách.
5. **`audit_logs`**: Nhật ký bảo mật & vận hành hệ thống (`user_id`, `username`, `action`, `detail`, `ip_address`, `node_id`, `created_at`).

---

## 4. Chi tiết Chức năng theo Phân quyền (RBAC 3 cấp)

Hệ thống gộp **Khách thuê** và **Chủ trọ** vào cùng một vai trò **`USER` (Thành viên)** — bất kỳ ai đăng ký mới đều có thể vừa đi tìm phòng (lưu tin, chat hỏi chủ phòng), vừa có thể đăng tin cho thuê phòng nếu có nhu cầu.

### A. `GUEST` (Khách vãng lai chưa đăng nhập)
- **Tìm kiếm & Lọc đa tiêu chí** (`/home`): tìm theo từ khóa (tên đường, gần trường ĐH, tiện ích), lọc theo loại hình (`Phòng trọ`, `Căn hộ mini`, `Nhà nguyên căn`, `Ở ghép`), quận/huyện Đà Nẵng, khoảng giá, diện tích.
- **Sắp xếp & Phân trang**: nút menu xổ xuống chọn `Tin mới nhất`, `Giá thấp trước`, `Giá cao trước`, `Diện tích lớn nhất`; giữ nguyên điều kiện lọc khi chuyển trang.
- **Xem chi tiết phòng** (`/room?id=...`):
  - Tự động **tăng lượt xem thật** (`UPDATE rooms SET views = views + 1`) trong MySQL.
  - Xem bộ ảnh nhiều góc chụp thực tế của phòng, tiện ích kèm icon Flaticon, mô tả chi tiết, danh sách phòng cùng khu vực.
  - **Card liên hệ chính chủ (Sticky Sidebar)**: bấm nút **Hiện số `090523 ***`** để xem đầy đủ số điện thoại và bấm tiếp để gọi trực tiếp (`tel:`).
- **Yêu cầu đăng nhập khi tương tác cá nhân**: Khi bấm **Chat / Chat nhanh**, **Lưu tin (trái tim)** hoặc truy cập `/user/*`, `/admin/*`, hệ thống tự động chuyển về `/login` kèm thông báo Toast và tự quay lại đúng trang cũ sau khi đăng nhập xong (`returnUrl`).
- **Đăng nhập / Đăng ký (`/login`, `/register`)**: giao diện thẻ lật 3D mượt mà với Material Underline Input và nút hiện/ẩn mật khẩu.

### B. `USER` (Thành viên — Khách thuê & Chủ trọ)
Bao gồm toàn bộ quyền của `GUEST`, cộng thêm:
- **Chat trực tiếp 1-1 & Floating Messenger Widget**:
  - Bấm **Chat** hoặc chọn câu hỏi **Chat nhanh** ngay trong Card liên hệ trên trang chi tiết phòng để gửi tin nhắn tức thì (AJAX + CSRF).
  - Mở **nút tròn Messenger** ở góc dưới bên phải để xem lại toàn bộ lịch sử hội thoại theo từng phòng, lưu vĩnh viễn theo tài khoản trong MySQL (không mất khi tải lại trang hoặc đăng xuất/đăng nhập lại).
  - Khi trả lời khách thuê cho phòng của mình, tin nhắn của mình tự động căn phải, tên đối phương hiển thị đúng tên khách hỏi phòng.
- **Tin đã lưu**: bấm trái tim để lưu/bỏ lưu phòng yêu thích, tách biệt dữ liệu theo từng `user_id` và xem nhanh từ Header.
- **Đăng tin & Quản lý tin phòng** (`/user/room/create`, `/user/my-rooms`, `/user/room/edit`, `/user/room/delete`):
  - Đăng tin mới kèm upload ảnh hoặc dán URL ảnh; tin mới mặc định ở trạng thái `PENDING` chờ Admin duyệt.
  - Xem danh sách tin đã đăng, lượt xem, trạng thái; sửa thông tin phòng, chuyển trạng thái **Đã cho thuê (`RENTED`)**, hoặc xóa tin (có hộp xác nhận và kiểm tra quyền sở hữu `owner_id == currentUser.id`).
- **Hồ sơ cá nhân (`/user/profile`)**: tự cập nhật họ tên, số điện thoại, email, tải lên ảnh đại diện mới (JPG/PNG/WEBP) và đổi mật khẩu.

### C. `ADMIN` (Quản trị viên)
- **Bảng điều khiển Quản trị (`/admin/dashboard`)**:
  - Theo dõi 4 chỉ số KPI: `Tin đang hiển thị`, `Tin chờ kiểm duyệt`, `Thành viên & Chủ trọ`, `Phòng đã cho thuê`.
  - Biểu đồ phân bố tin đăng theo 6 quận Đà Nẵng.
  - Duyệt nhanh / Ẩn các tin phòng đang chờ kiểm duyệt (`PENDING`).
  - **Giám sát hạ tầng**: xem thông số **Connection Pool thời gian thực** (`Active`, `Idle`, `Peak Active`, `Total Borrowed/Returned`, `Avg Wait ms`) và **Node Load Balancing** đang phục vụ (`node1`/`node2`), xem 10 dòng **Nhật ký bảo mật (`audit_logs`)** mới nhất.
- **Quản lý toàn bộ tin phòng (`/admin/rooms`)**: tìm kiếm, lọc theo trạng thái (`PENDING`, `APPROVED`, `RENTED`, `HIDDEN`), duyệt, ẩn, sửa hoặc xóa bất kỳ tin phòng nào.
- **Quản lý thành viên (`/admin/users`)**: tìm kiếm tài khoản, **Khóa / Mở khóa** tài khoản (`LOCKED` / `ACTIVE`), hoặc **Xóa** tài khoản (`ON DELETE CASCADE`).
- **Messenger Admin**: nút Messenger góc dưới phải hiển thị hội thoại của toàn hệ thống (hiển thị rõ `Khách -> Chủ trọ`).

---

## 5. Khả năng chịu tải (High Concurrency) & Cân bằng tải (Load Balancing)

### a. Custom Thread-Safe JDBC Connection Pool (`src/model/dao/ConnectionPool.java`)
- Khởi tạo sẵn `initialSize = 5` kết nối vật lý, mở rộng tối đa `maxPoolSize = 25` khi tải cao.
- Hàng đợi `LinkedBlockingQueue` giới hạn thời gian chờ `maxWaitMs = 5000ms` tránh nghẽn thread.
- Bọc `java.sql.Connection` bằng **Java Dynamic Proxy**: khi DAO đóng kết nối trong `try-with-resources`, proxy tự động trả kết nối về lại pool thay vì đóng TCP socket.
- Tự kiểm tra sức khỏe kết nối (`isValid`) và thu hồi kết nối nhàn rỗi quá hạn (`maxIdleMs`).
- Theo dõi chỉ số trực tiếp trên `/admin/dashboard` và API JSON `/health`.

### b. Cân bằng tải Apache `mod_proxy_balancer` + 2 Tomcat Nodes
- **Apache HTTP Server (cổng `8080`)** bật `mod_proxy`, `mod_proxy_http`, `mod_proxy_balancer`, `mod_lbmethod_byrequests`, `mod_slotmem_shm`.
- Phân phối request kiểu **Round-Robin** kèm **Sticky Session (`JSESSIONID`)** sang 2 cụm Tomcat độc lập:
  - **Node 1**: `127.0.0.1:8081` (`jvmRoute="node1"`, `-Dtrotot.node.id=node1`)
  - **Node 2**: `127.0.0.1:8082` (`jvmRoute="node2"`, `-Dtrotot.node.id=node2`)
- Header `X-Served-By: node1|node2` được gắn trên mọi response để chứng minh điều phối tải; giám sát cụm tại `http://localhost:8080/balancer-manager`.

---

## 6. Cơ chế An ninh & Bảo mật

- **Mã hóa mật khẩu**: `PBKDF2WithHmacSHA256` (65.536 vòng lặp + 16-byte `SecureRandom` salt + so sánh constant-time `MessageDigest.isEqual`).
- **Chống SQL Injection**: 100% câu truy vấn dùng `PreparedStatement`; `ORDER BY` ánh xạ qua whitelist cố định.
- **Chống XSS**: Escape toàn bộ dữ liệu xuất ra JSP bằng `<c:out>`, làm sạch chuỗi đầu vào bằng `HtmlSanitizer`, đặt DOM trong JS bằng `textContent`, bật header `Content-Security-Policy` (`style-src`, `font-src` chỉ mở cho `'self'`, Google Fonts và Flaticon UIcons).
- **Chống CSRF**: `CsrfFilter` xác thực Synchronizer Token (`_csrf` hoặc `X-CSRF-Token`) trên mọi `POST`/`PUT`/`DELETE` (bao gồm cả form `multipart/form-data`).
- **Chống Session Fixation & Brute-Force**: Cấp mới `JSESSIONID` khi đăng nhập thành công (`HttpOnly`, timeout 30 phút); `RateLimiter` khóa IP tạm thời 5 phút sau 5 lần đăng nhập sai liên tiếp.
- **Chống IDOR & Leo thang đặc quyền**: Kiểm tra quyền sở hữu `owner_id == currentUser.id || isAdmin` khi sửa/xóa phòng, ép cứng `peerUserId = currentUser.id` khi khách xem/gửi chat, đăng ký luôn gán `role = 'USER'`.
- **Upload file an toàn**: Kiểm tra **Magic Bytes** thực tế của file ảnh (JPEG/PNG/WEBP), giới hạn kích thước và đổi tên ngẫu nhiên bằng `UUID`.
- **Chống Clickjacking & Lộ thông tin**: `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff` và trang lỗi `error.jsp` không lộ stack trace.

---

## 7. Hướng dẫn Cài đặt & Tài khoản kiểm thử

### Tài khoản mẫu (dữ liệu seed sẵn trong `database/schema.sql`)

| Tài khoản | Mật khẩu | Vai trò | Ghi chú kiểm thử |
| :--- | :--- | :--- | :--- |
| `admin` | `Admin@123` | `ADMIN` | Quản trị viên hệ thống, duyệt tin, quản lý tài khoản |
| `chutro1` | `User@123` | `USER` | Thành viên có sẵn nhiều tin phòng & tin nhắn khách hỏi |
| `chutro2`, `chutro3`, `chutro4` | `User@123` | `USER` | Các thành viên/chủ trọ ở Hải Châu, Liên Chiểu, Sơn Trà |
| `khach1`, `khach2`, `khach3` | `User@123` | `USER` | Các thành viên đóng vai khách đi tìm phòng & chat 1-1 |

### Cách 1: Chạy trực tiếp trên Tomcat XAMPP (Cổng `8888`)
1. Khởi động **MySQL** và **Tomcat** (hoặc cấu hình cổng `8888`) trên XAMPP.
2. Import cơ sở dữ liệu:
   ```powershell
   cmd /c "C:\xampp\mysql\bin\mysql.exe -u root --default-character-set=utf8mb4 < database\schema.sql"
   ```
3. Truy cập ứng dụng tại: `http://localhost:8888/trotot/`

### Cách 2: Chạy cụm Load Balancing (Apache `8080` + Tomcat `node1:8081`, `node2:8082`)
1. Import `database\schema.sql` như bước trên.
2. Biên dịch & triển khai lên 2 Node Tomcat:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\deploy\build-and-deploy.ps1
   ```
3. Cấu hình Apache Load Balancer:
   - Sao chép `deploy\apache-loadbalancer.conf` vào `C:\xampp\apache\conf\extra\httpd-trotot-lb.conf`.
   - Mở `C:\xampp\apache\conf\httpd.conf`, bỏ comment 3 module `mod_lbmethod_byrequests.so`, `mod_proxy_balancer.so`, `mod_slotmem_shm.so` và thêm `Include "conf/extra/httpd-trotot-lb.conf"` vào cuối file, sau đó khởi động lại Apache.
4. Khởi động cụm 2 Node Tomcat:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\deploy\start-cluster.ps1
   ```
5. Truy cập:
   - Qua Load Balancer: `http://localhost:8080/trotot/`
   - Node 1 / Node 2 trực tiếp: `http://localhost:8081/trotot/` và `http://localhost:8082/trotot/`
   - Health & Pool JSON: `http://localhost:8080/trotot/health`
   - Apache Balancer Manager: `http://localhost:8080/balancer-manager`
