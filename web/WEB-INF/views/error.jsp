<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="code" value="${not empty errorCode ? errorCode : pageContext.errorData.statusCode}"/>
<c:set var="pageTitle" value="Thông báo — TroTot" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<div class="auth-center">
    <div class="auth-panel" style="text-align:center; max-width:460px;">
        <div class="tabular-nums" style="font-size:44px; font-weight:700; color:var(--red); line-height:1; margin-bottom:10px;">
            <c:out value="${not empty code and code != 0 ? code : 500}"/>
        </div>
        <h1 style="font-size:20px; margin-bottom:8px;">
            <c:choose>
                <c:when test="${not empty errorTitle}"><c:out value="${errorTitle}"/></c:when>
                <c:when test="${code == 403}">Không có quyền truy cập</c:when>
                <c:when test="${code == 404}">Không tìm thấy trang</c:when>
                <c:otherwise>Đã xảy ra sự cố tạm thời</c:otherwise>
            </c:choose>
        </h1>
        <p class="sub" style="margin-bottom:22px;">
            <c:choose>
                <c:when test="${not empty errorMessage}"><c:out value="${errorMessage}"/></c:when>
                <c:when test="${code == 404}">Trang hoặc tin phòng trọ bạn tìm không còn tồn tại.</c:when>
                <c:otherwise>Vui lòng tải lại trang hoặc quay về trang chủ.</c:otherwise>
            </c:choose>
        </p>
        <div style="display:flex; justify-content:center; gap:10px;">
            <a href="${pageContext.request.contextPath}/home" class="btn btn-primary">Về trang chủ</a>
            <a href="javascript:history.back()" class="btn btn-outline">Quay lại</a>
        </div>
    </div>
</div>

<%@ include file="fragments/footer.jsp" %>
