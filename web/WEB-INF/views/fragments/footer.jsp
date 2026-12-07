<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
</main>
<footer class="site-footer">
    <div class="footer-directory">
        <div class="container">
            <div class="footer-dir-grid">
                <div>
                    <h3 class="footer-col-title">Phòng trọ Đà Nẵng</h3>
                    <ul class="footer-link-list">
                        <li><a href="${pageContext.request.contextPath}/home?roomType=PHONG_TRO&districtId=2">Phòng trọ Liên Chiểu (ĐH Bách Khoa)</a></li>
                        <li><a href="${pageContext.request.contextPath}/home?roomType=PHONG_TRO&districtId=1">Phòng trọ Hải Châu (Trung tâm)</a></li>
                        <li><a href="${pageContext.request.contextPath}/home?roomType=PHONG_TRO&districtId=5">Phòng trọ Ngũ Hành Sơn (ĐH Kinh Tế)</a></li>
                        <li><a href="${pageContext.request.contextPath}/home?roomType=PHONG_TRO&districtId=3">Phòng trọ Thanh Khê &amp; Cẩm Lệ</a></li>
                    </ul>
                </div>

                <div>
                    <h3 class="footer-col-title">Căn hộ mini &amp; Studio</h3>
                    <ul class="footer-link-list">
                        <li><a href="${pageContext.request.contextPath}/home?roomType=CAN_HO_MINI&districtId=1">Căn hộ mini Hải Châu</a></li>
                        <li><a href="${pageContext.request.contextPath}/home?roomType=CAN_HO_MINI&districtId=4">Căn hộ gần biển Sơn Trà</a></li>
                        <li><a href="${pageContext.request.contextPath}/home?roomType=CAN_HO_MINI&districtId=5">Studio khu An Thượng</a></li>
                        <li><a href="${pageContext.request.contextPath}/home?roomType=CAN_HO_MINI">Tất cả căn hộ dịch vụ</a></li>
                    </ul>
                </div>

                <div>
                    <h3 class="footer-col-title">Nhà nguyên căn &amp; Ở ghép</h3>
                    <ul class="footer-link-list">
                        <li><a href="${pageContext.request.contextPath}/home?roomType=NGUYEN_CAN">Nhà nguyên căn Đà Nẵng</a></li>
                        <li><a href="${pageContext.request.contextPath}/home?roomType=NGUYEN_CAN&districtId=3">Nhà nguyên căn Thanh Khê</a></li>
                        <li><a href="${pageContext.request.contextPath}/home?roomType=O_GHEP">Tìm người ở ghép Đà Nẵng</a></li>
                        <li><a href="${pageContext.request.contextPath}/home?roomType=O_GHEP&districtId=2">Ở ghép khu Hòa Khánh</a></li>
                    </ul>
                </div>

                <div>
                    <h3 class="footer-col-title">Tìm nhanh theo giá &amp; diện tích</h3>
                    <ul class="footer-link-list">
                        <li><a href="${pageContext.request.contextPath}/home?priceRange=under2">Phòng trọ giá rẻ dưới 2 triệu</a></li>
                        <li><a href="${pageContext.request.contextPath}/home?priceRange=2to3.5">Phòng trọ từ 2 – 3,5 triệu</a></li>
                        <li><a href="${pageContext.request.contextPath}/home?areaRange=20to30">Phòng diện tích 20 – 30 m²</a></li>
                        <li><a href="${pageContext.request.contextPath}/home?areaRange=over50">Không gian rộng trên 50 m²</a></li>
                    </ul>
                </div>
            </div>
        </div>
    </div>

    <div class="footer-main">
        <div class="container">
            <div class="footer-main-grid">
                <div>
                    <a href="${pageContext.request.contextPath}/home" class="brand-link" style="margin-bottom:6px;" title="TroTot — Kênh thông tin phòng trọ Đà Nẵng">
                        <%@ include file="brand-logo.jspf" %>
                        <span class="brand-sub">Kênh thông tin phòng trọ Đà Nẵng</span>
                    </a>
                    <p class="footer-brand-desc">
                        TroTot kết nối trực tiếp sinh viên, người đi làm với chủ trọ chính chủ tại Đà Nẵng. Thông tin giá phòng, diện tích và tiện ích được kiểm duyệt rõ ràng trước khi hiển thị.
                    </p>
                </div>

                <div>
                    <h3 class="footer-col-title">Dành cho khách thuê</h3>
                    <ul class="footer-link-list">
                        <li><a href="${pageContext.request.contextPath}/home">Tìm kiếm phòng trọ</a></li>
                        <li><a href="${pageContext.request.contextPath}/home?sort=price_asc">Phòng giá tốt nhất</a></li>
                        <li><a href="${pageContext.request.contextPath}/home?sort=newest">Tin mới cập nhật hôm nay</a></li>
                        <li><a href="${pageContext.request.contextPath}/register">Tạo tài khoản thành viên</a></li>
                    </ul>
                </div>

                <div>
                    <h3 class="footer-col-title">Dành cho chủ trọ</h3>
                    <ul class="footer-link-list">
                        <li><a href="${pageContext.request.contextPath}/user/room/create">Đăng tin cho thuê miễn phí</a></li>
                        <li><a href="${pageContext.request.contextPath}/user/my-rooms">Quản lý phòng &amp; lịch hẹn</a></li>
                        <li><a href="${pageContext.request.contextPath}/login">Đăng nhập quản lý tin</a></li>
                        <li><a href="${pageContext.request.contextPath}/register">Đăng ký tài khoản chủ trọ</a></li>
                    </ul>
                </div>

                <div>
                    <h3 class="footer-col-title">Hỗ trợ &amp; Kết nối</h3>
                    <ul class="footer-contact-list">
                        <li>
                            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="var(--blue)" stroke-width="2"><path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z"></path></svg>
                            <span>Hotline: <strong>0905 100 100</strong></span>
                        </li>
                        <li>
                            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="var(--blue)" stroke-width="2"><path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"></path><polyline points="22,6 12,13 2,6"></polyline></svg>
                            <span>Email: hotro@trotot.vn</span>
                        </li>
                        <li>
                            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="var(--blue)" stroke-width="2"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path><circle cx="12" cy="10" r="3"></circle></svg>
                            <span>54 Nguyễn Lương Bằng, Đà Nẵng</span>
                        </li>
                    </ul>
                    <div class="footer-socials" aria-label="Mạng xã hội">
                        <a href="${pageContext.request.contextPath}/home" class="footer-social-btn" aria-label="Facebook">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor"><path d="M14 13.5h2.5l1-4H14v-2c0-1.03 0-2 2-2h1.5V2.14c-.326-.043-1.557-.14-2.857-.14C11.928 2 10 3.657 10 6.7v2.8H7v4h3V22h4v-8.5z"/></svg>
                        </a>
                        <a href="${pageContext.request.contextPath}/home" class="footer-social-btn" aria-label="YouTube">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor"><path d="M21.58 7.19a2.75 2.75 0 0 0-1.94-1.94C17.93 4.8 12 4.8 12 4.8s-5.93 0-7.64.45A2.75 2.75 0 0 0 2.42 7.19 28.9 28.9 0 0 0 2 12a28.9 28.9 0 0 0 .42 4.81 2.75 2.75 0 0 0 1.94 1.94c1.71.45 7.64.45 7.64.45s5.93 0 7.64-.45a2.75 2.75 0 0 0 1.94-1.94A28.9 28.9 0 0 0 22 12a28.9 28.9 0 0 0-.42-4.81zM10 15.1V8.9l5.2 3.1-5.2 3.1z"/></svg>
                        </a>
                        <a href="${pageContext.request.contextPath}/home" class="footer-social-btn" aria-label="Liên hệ điện thoại">
                            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"></path></svg>
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="footer-bottom">
        <div class="container footer-bottom-inner">
            <span>© 2026 TroTot — Hệ thống Tìm kiếm &amp; Quản lý Nhà trọ Đà Nẵng.</span>
            <span>Miễn phí đăng tin cho chủ trọ chính chủ · Xem phòng an toàn, minh bạch.</span>
        </div>
    </div>
</footer>
<script charset="UTF-8" src="${pageContext.request.contextPath}/assets/js/app.js?v=6"></script>
</body>
</html>
