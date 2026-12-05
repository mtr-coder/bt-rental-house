# TroTot — Hệ thống Tìm kiếm & Quản lý Nhà trọ (JSP-Servlet MVC)

Bài tập nhóm môn **Công nghệ Web**: Xây dựng website tìm kiếm và quản lý phòng trọ theo mô hình **JSP - Servlet MVC**, kết nối **MySQL (MariaDB / XAMPP)**, tích hợp **Phân quyền 3 cấp (Guest, User, Admin)**, **Custom JDBC Connection Pool**, **Cân bằng tải (Apache `mod_proxy_balancer` + 2 Node Tomcat)** và **Bảo mật nhiều lớp chuẩn OWASP**.

---

## 1. Tính năng theo Phân quyền (RBAC)

| Vai trò | Quyền hạn & Chức năng |
| :--- | :--- |
| **GUEST** (Khách vãng lai) | Xem danh sách phòng trọ đã duyệt, tìm kiếm & lọc đa tiêu chí (từ khóa, quận/huyện, khoảng giá, loại hình, diện tích, sắp xếp), phân trang, xem chi tiết phòng, đăng ký tài khoản, đăng nhập. Bị chặn truy cập `/user/*` và `/admin/*`. |
| **USER** (Thành viên / Chủ trọ) | Tất cả quyền của Guest + **Chèn** (đăng tin phòng trọ mới kèm upload ảnh), **Xem** danh sách tin của tôi (`/user/my-rooms`), **Cập nhật** tin của mình (kèm đánh dấu đã cho thuê), **Xóa** tin của mình. Chống IDOR (không thể sửa/xóa tin người khác), bị trả `403` nếu vào `/admin/*`. |
| **ADMIN** (Quản trị viên) | Toàn quyền quản lý & kiểm duyệt tất cả phòng trọ (Duyệt / Ẩn / Sửa / Xóa / Tìm kiếm), quản lý tài khoản người dùng (đổi vai trò `USER` ↔ `ADMIN`, khóa/mở khóa, xóa), xem **Dashboard giám sát Connection Pool thời gian thực**, theo dõi **Node cân bằng tải** và **Nhật ký bảo mật (Audit Logs)**. |

### Tài khoản mẫu kiểm thử
- **Admin**: `admin` / `Admin@123`
- **User 1**: `chutro1` / `User@123`
- **User 2**: `chutro2` / `User@123`

---

## 2. Đảm bảo tải truy cập lớn (High Concurrency)

### a. Custom Thread-Safe JDBC Connection Pool
- Tự xây dựng hoàn toàn trong `src/model/dao/ConnectionPool.java`:

## 0. Cấu trúc thư mục chuẩn MVC (`src` & `web`)

```text
BTNhom/
├── src/
│   ├── controller/           # Các Servlet MVC, Security Filters (RBAC, CSRF, Headers) & Listener
│   └── model/
│       ├── bean/             # JavaBeans: User, District, Room, AuditLog
│       ├── bo/               # Business Objects: UserBO, RoomBO, DistrictBO, AuditLogBO & Security Utils
│       └── dao/              # Data Access Objects: ConnectionPool, AppConfig, UserDAO, RoomDAO, DistrictDAO, AuditLogDAO
├── web/                      # JSP Views (WEB-INF/views), web.xml, WEB-INF/lib & static assets (CSS/JS)
├── database/schema.sql       # Schema & dữ liệu mẫu MySQL/MariaDB
└── deploy/                   # Cấu hình Apache Load Balancer & script build/chạy cụm 2 Node Tomcat
```
  - Khởi tạo sẵn `initialSize = 5` kết nối, tự động mở rộng lên `maxPoolSize = 25` kết nối vật lý khi tải cao.
  - Hàng đợi `LinkedBlockingQueue` có giới hạn thời gian chờ (`maxWaitMs = 5000ms`) tránh treo thread.
  - Sử dụng **Java Dynamic Proxy** bọc `java.sql.Connection`: khi DAO gọi `conn.close()` trong `try-with-resources`, kết nối tự động trả về pool thay vì đóng TCP socket.
  - Tự kiểm tra sức khỏe kết nối (`isValid`) và thu hồi kết nối nhàn rỗi quá hạn (`maxIdleMs`).
  - Cung cấp chỉ số trực tiếp (Active, Idle, Peak Active, Total Borrowed/Returned, Avg Wait ms, Timeouts) trên `/admin/dashboard` và endpoint JSON `/health`.

### b. Cân bằng tải (Load Balancing) với Apache + 2 Tomcat Nodes
- **Apache HTTP Server (XAMPP, cổng `8080`)** bật các module `mod_proxy`, `mod_proxy_http`, `mod_proxy_balancer`, `mod_lbmethod_byrequests`, `mod_slotmem_shm`.
- Phân phối tải **Round-Robin** có **Sticky Session (`JSESSIONID`)** sang 2 cụm Tomcat độc lập:
  - **Node 1**: `127.0.0.1:8081` (`jvmRoute="node1"`, `-Dtrotot.node.id=node1`)
  - **Node 2**: `127.0.0.1:8082` (`jvmRoute="node2"`, `-Dtrotot.node.id=node2`)
- Mỗi response đính kèm header `X-Served-By: node1|node2` và hiển thị ở Footer + Admin Dashboard.
- Giám sát trạng thái cụm trực tiếp tại `http://localhost:8080/balancer-manager`.

---

## 3. Chế độ An ninh & Bảo mật

- **Mã hóa mật khẩu**: `PBKDF2WithHmacSHA256` (65.536 vòng lặp + 16-byte `SecureRandom` salt + so sánh constant-time `MessageDigest.isEqual`).
- **Chống SQL Injection**: 100% truy vấn dùng `PreparedStatement`; tham số sắp xếp `ORDER BY` được kiểm soát bằng whitelist.
- **Chống XSS**: Escape toàn bộ dữ liệu xuất ra JSP bằng `<c:out>` + `HtmlSanitizer`, kiểm tra URL ảnh an toàn (chặn `javascript:`), bật header `Content-Security-Policy`, `X-Content-Type-Options: nosniff`.
- **Chống CSRF**: `CsrfFilter` kiểm tra **Synchronizer Token** (`_csrf`) trên mọi request `POST`/`PUT`/`DELETE`.
- **Chống Session Fixation & Hijacking**: Hủy session cũ và cấp mới `JSESSIONID` ngay sau khi đăng nhập thành công, cookie bật `HttpOnly`, timeout 30 phút.
- **Chống Brute-Force**: `RateLimiter` chặn IP tạm thời sau 5 lần đăng nhập sai trong 5 phút.
- **Chống IDOR & Leo thang đặc quyền**: Kiểm tra quyền sở hữu (`owner_id == currentUser.id || isAdmin`) trước khi sửa/xóa; đăng ký luôn ép cứng vai trò `USER`.
- **Upload ảnh an toàn**: Kiểm tra **Magic Bytes** (JPEG/PNG/WEBP), giới hạn 3MB, đổi tên file ngẫu nhiên bằng `UUID`.
- **Chống Clickjacking & Lộ lỗi**: Header `X-Frame-Options: DENY` và trang lỗi tùy chỉnh `error.jsp` (không lộ stack trace).

---

## 4. Hướng dẫn Cài đặt & Chạy trên XAMPP (Windows)

1. **Khởi động MySQL & Apache** trên XAMPP Control Panel.
2. **Import cơ sở dữ liệu**:
   ```powershell
   Get-Content .\database\schema.sql -Raw -Encoding UTF8 | C:\xampp\mysql\bin\mysql.exe -u root --default-character-set=utf8mb4
   ```
3. **Biên dịch & triển khai lên 2 Node Tomcat**:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\deploy\build-and-deploy.ps1
   ```
4. **Cấu hình Apache Load Balancer**:
   - Sao chép `deploy/apache-loadbalancer.conf` vào `C:\xampp\apache\conf\extra\httpd-trotot-lb.conf`.
   - Mở `C:\xampp\apache\conf\httpd.conf`, bỏ dấu `#` ở 3 dòng:
     - `LoadModule lbmethod_byrequests_module modules/mod_lbmethod_byrequests.so`
     - `LoadModule proxy_balancer_module modules/mod_proxy_balancer.so`
     - `LoadModule slotmem_shm_module modules/mod_slotmem_shm.so`
   - Thêm dòng `Include "conf/extra/httpd-trotot-lb.conf"` vào cuối `httpd.conf` và khởi động lại Apache.
5. **Khởi động cụm 2 Node Tomcat**:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\deploy\start-cluster.ps1
   ```
6. **Truy cập ứng dụng**:
   - Website qua Load Balancer: `http://localhost:8080/trotot/`
   - Trực tiếp Node 1: `http://localhost:8081/trotot/`
   - Trực tiếp Node 2: `http://localhost:8082/trotot/`
   - Health & Pool JSON: `http://localhost:8080/trotot/health`
   - Apache Balancer Manager: `http://localhost:8080/balancer-manager`
