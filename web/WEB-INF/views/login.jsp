<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Đăng nhập — TroTot" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<div class="auth-wrap">
    <div class="auth-card">
        <h1>Đăng nhập hệ thống</h1>
        <p class="subtitle">Quản lý tin đăng phòng trọ hoặc truy cập khu vực quản trị.</p>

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

            <button type="submit" class="btn btn-primary btn-lg btn-block" style="margin-top:6px;">Đăng nhập</button>
        </form>

        <p style="text-align:center; margin:18px 0 0; font-size:0.86rem; color:var(--color-text-muted);">
            Chưa có tài khoản?
            <a href="${pageContext.request.contextPath}/register" style="color:var(--color-primary); font-weight:600;">Đăng ký thành viên</a>
        </p>

        <div class="demo-box">
            <strong>Tài khoản mẫu kiểm thử phân quyền:</strong>
            <div class="demo-row"><span>ADMIN:</span><span>admin / Admin@123</span></div>
            <div class="demo-row"><span>USER (Chủ trọ 1):</span><span>chutro1 / User@123</span></div>
            <div class="demo-row"><span>USER (Chủ trọ 2):</span><span>chutro2 / User@123</span></div>
        </div>
    </div>
</div>

<%@ include file="fragments/footer.jsp" %>
