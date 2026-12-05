<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Đăng ký thành viên — TroTot" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<div class="auth-center">
    <div class="auth-panel" style="max-width:500px;">
        <h1>Trở thành thành viên</h1>
        <p class="sub">Đăng tin cho thuê phòng miễn phí và tiếp nhận lịch hẹn xem phòng trực tuyến.</p>

        <c:if test="${not empty error}">
            <div class="alert alert-danger"><c:out value="${error}"/></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/register" method="post">
            <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">

            <div class="form-grid-2">
                <div class="form-group">
                    <label class="form-label" for="username">Tên đăng nhập *</label>
                    <input type="text" id="username" name="username" class="form-control"
                           value="<c:out value='${username}'/>" required pattern="[a-zA-Z0-9_]{4,30}" placeholder="nguyenvana">
                </div>
                <div class="form-group">
                    <label class="form-label" for="phone">Số điện thoại *</label>
                    <input type="tel" id="phone" name="phone" class="form-control"
                           value="<c:out value='${phone}'/>" required pattern="0[0-9]{9,10}" placeholder="0905xxxxxx">
                </div>
            </div>

            <div class="form-group">
                <label class="form-label" for="fullName">Họ và tên *</label>
                <input type="text" id="fullName" name="fullName" class="form-control"
                       value="<c:out value='${fullName}'/>" required placeholder="Nguyễn Văn A">
            </div>

            <div class="form-group">
                <label class="form-label" for="email">Địa chỉ email *</label>
                <input type="email" id="email" name="email" class="form-control"
                       value="<c:out value='${email}'/>" required placeholder="email@example.com">
            </div>

            <div class="form-grid-2">
                <div class="form-group">
                    <label class="form-label" for="password">Mật khẩu *</label>
                    <input type="password" id="password" name="password" class="form-control"
                           required minlength="8" placeholder="Tối thiểu 8 ký tự">
                </div>
                <div class="form-group">
                    <label class="form-label" for="confirmPassword">Nhập lại mật khẩu *</label>
                    <input type="password" id="confirmPassword" name="confirmPassword" class="form-control"
                           required minlength="8" placeholder="Nhập lại mật khẩu">
                </div>
            </div>

            <button type="submit" class="btn btn-accent btn-block" style="padding:12px; font-size:15px; margin-top:8px;">Tạo tài khoản</button>
        </form>

        <p style="text-align:center; margin:20px 0 0; font-size:13.5px; color:var(--ink-muted);">
            Đã có tài khoản?
            <a href="${pageContext.request.contextPath}/login" style="color:var(--ink); font-weight:600; text-decoration:underline;">Đăng nhập</a>
        </p>
    </div>
</div>

<%@ include file="fragments/footer.jsp" %>
