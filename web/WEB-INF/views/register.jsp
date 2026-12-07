<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Đăng ký tài khoản — TroTot" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<div class="auth-center">
    <div class="auth-panel" style="max-width:500px;">
        <h1>Tạo tài khoản mới</h1>
        <p class="sub">Đăng ký tài khoản miễn phí để đăng tin cho thuê phòng tại Đà Nẵng.</p>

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

            <button type="submit" class="btn btn-accent btn-block" style="height:42px; font-size:14.5px; margin-top:6px;">Đăng ký tài khoản</button>
        </form>

        <p style="text-align:center; margin:18px 0 0; font-size:13.5px; color:var(--ink-secondary);">
            Đã có tài khoản?
            <a href="${pageContext.request.contextPath}/login" style="color:var(--blue); font-weight:600;">Đăng nhập ngay</a>
        </p>
    </div>
</div>

<%@ include file="fragments/footer.jsp" %>
