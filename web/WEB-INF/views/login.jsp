<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Đăng nhập — TroTot" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<div class="auth-center">
    <div class="auth-panel">
        <h1>Đăng nhập</h1>
        <p class="sub">Đăng nhập để đăng tin phòng trọ và quản lý lịch hẹn xem phòng.</p>

        <c:if test="${not empty sessionScope.flashSuccess}">
            <div class="alert alert-success"><c:out value="${sessionScope.flashSuccess}"/></div>
            <c:remove var="flashSuccess" scope="session"/>
        </c:if>
        <c:if test="${not empty sessionScope.flashWarning}">
            <div class="alert alert-warning"><c:out value="${sessionScope.flashWarning}"/></div>
            <c:remove var="flashWarning" scope="session"/>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alert alert-danger"><c:out value="${error}"/></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/login" method="post" autocomplete="on">
            <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">

            <div class="form-group">
                <label class="form-label" for="username">Tên đăng nhập</label>
                <input type="text" id="username" name="username" class="form-control"
                       value="<c:out value='${username}'/>" required autofocus autocomplete="username"
                       placeholder="Nhập tên đăng nhập">
            </div>

            <div class="form-group">
                <label class="form-label" for="password">Mật khẩu</label>
                <input type="password" id="password" name="password" class="form-control"
                       required autocomplete="current-password" placeholder="Nhập mật khẩu">
            </div>

            <button type="submit" class="btn btn-primary btn-block" style="height:42px; font-size:14.5px; margin-top:6px;">Đăng nhập</button>
        </form>

        <p style="text-align:center; margin:18px 0 0; font-size:13.5px; color:var(--ink-secondary);">
            Bạn chưa có tài khoản?
            <a href="${pageContext.request.contextPath}/register" style="color:var(--blue); font-weight:600;">Tạo tài khoản mới</a>
        </p>
    </div>
</div>

<%@ include file="fragments/footer.jsp" %>
