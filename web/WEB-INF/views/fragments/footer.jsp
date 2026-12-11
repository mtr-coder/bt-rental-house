<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
</main>
<footer class="site-footer">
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
                    <h3 class="footer-col-title">Khám phá phòng trọ</h3>
                    <ul class="footer-link-list">
                        <li><a href="${pageContext.request.contextPath}/home?roomType=PHONG_TRO">Phòng trọ Đà Nẵng</a></li>
                        <li><a href="${pageContext.request.contextPath}/home?roomType=CAN_HO_MINI">Căn hộ mini &amp; Studio</a></li>
                        <li><a href="${pageContext.request.contextPath}/home?roomType=NGUYEN_CAN">Nhà nguyên căn cho thuê</a></li>
                        <li><a href="${pageContext.request.contextPath}/home?priceRange=under2">Phòng giá rẻ dưới 2 triệu</a></li>
                    </ul>
                </div>

                <div>
                    <h3 class="footer-col-title">Dành cho chủ trọ</h3>
                    <ul class="footer-link-list">
                        <li><a href="${pageContext.request.contextPath}/user/room/create">Đăng tin cho thuê miễn phí</a></li>
                        <li><a href="${pageContext.request.contextPath}/user/my-rooms">Quản lý phòng &amp; tin nhắn</a></li>
                        <li><a href="${pageContext.request.contextPath}/login">Đăng nhập quản lý tin</a></li>
                        <li><a href="${pageContext.request.contextPath}/register">Đăng ký tài khoản chủ trọ</a></li>
                    </ul>
                </div>

                <div>
                    <h3 class="footer-col-title">Hỗ trợ &amp; Kết nối</h3>
                    <ul class="footer-contact-list">
                        <li>
                            <i class="fi fi-br-phone-call" style="color:var(--blue);" aria-hidden="true"></i>
                            <span>Hotline: <strong>0905 000 000</strong></span>
                        </li>
                        <li>
                            <i class="fi fi-br-envelope" style="color:var(--blue);" aria-hidden="true"></i>
                            <span>Email: thangngu123@gmail.com</span>
                        </li>
                        <li>
                            <i class="fi fi-br-marker" style="color:var(--blue);" aria-hidden="true"></i>
                            <span>54 Nguyễn Lương Bằng, Đà Nẵng</span>
                        </li>
                    </ul>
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

<!-- Floating Messenger Widget (Khách, Chủ trọ & Admin) -->
<div id="messengerWidget" class="messenger-widget"
     data-chat-url="${pageContext.request.contextPath}/chat"
     data-login-url="${pageContext.request.contextPath}/login"
     data-room-base="${pageContext.request.contextPath}/room?id="
     data-csrf="${sessionScope.CSRF_TOKEN}"
     data-logged-in="${not empty sessionScope.currentUser}"
     data-is-admin="${not empty sessionScope.currentUser and sessionScope.currentUser.admin}">
    <button type="button" id="messengerFab" class="messenger-fab" aria-label="Mở hộp thoại chat" aria-expanded="false" title="Tin nhắn">
        <i class="fi fi-sr-messages" aria-hidden="true"></i>
        <span id="messengerBadge" class="messenger-badge" hidden>0</span>
    </button>

    <div id="messengerBox" class="messenger-box" hidden role="dialog" aria-label="Hộp thoại tin nhắn">
        <div class="messenger-head">
            <div class="messenger-head-title">
                <i class="fi fi-br-comments" aria-hidden="true"></i>
                <span>${not empty sessionScope.currentUser and sessionScope.currentUser.admin ? 'Tin nhắn toàn hệ thống (Admin)' : 'Tin nhắn trực tiếp'}</span>
            </div>
            <button type="button" id="messengerCloseBtn" class="messenger-close-btn" aria-label="Đóng">×</button>
        </div>

        <div class="messenger-body">
            <div class="messenger-threads" id="messengerThreads">
                <div class="messenger-empty-note">Đang tải hội thoại...</div>
            </div>

            <div class="messenger-convo">
                <div class="messenger-convo-head" id="messengerConvoHead">
                    <span class="messenger-convo-title">Chọn một hội thoại</span>
                    <a id="messengerRoomLink" href="#" class="messenger-room-link" hidden>Xem phòng</a>
                </div>

                <div class="messenger-messages" id="messengerMessages">
                    <div class="messenger-empty-note">Chọn phòng ở bên trái để xem và nhắn tin trực tiếp.</div>
                </div>

                <form id="messengerForm" class="messenger-form" hidden>
                    <input type="text" id="messengerInput" maxlength="500" required placeholder="Nhập tin nhắn...">
                    <button type="submit" class="messenger-send-btn">Gửi</button>
                </form>
            </div>
        </div>
    </div>
</div>

<script charset="UTF-8" src="${pageContext.request.contextPath}/assets/js/app.js?v=23"></script>
</body>
</html>
