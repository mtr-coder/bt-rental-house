<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="code" value="${not empty errorCode ? errorCode : pageContext.errorData.statusCode}"/>
<c:set var="pageTitle" value="Lỗi ${code} — TroTot" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<div class="auth-wrap">
    <div class="auth-card" style="text-align:center; max-width:480px;">
        <div class="tabular-nums" style="font-size:2.4rem; font-weight:700; color:var(--color-primary); margin-bottom:6px;">
            <c:out value="${not empty code and code != 0 ? code : 500}"/>
        </div>
        <h1 style="margin-bottom:8px;">
            <c:choose>
                <c:when test="${not empty errorTitle}"><c:out value="${errorTitle}"/></c:when>
                <c:when test="${code == 403}">Truy cập bị từ chối</c:when>
                <c:when test="${code == 404}">Không tìm thấy trang</c:when>
                <c:otherwise>Đã xảy ra lỗi hệ thống</c:otherwise>
            </c:choose>
        </h1>
        <p class="subtitle" style="margin-bottom:22px;">
            <c:choose>
                <c:when test="${not empty errorMessage}"><c:out value="${errorMessage}"/></c:when>
                <c:when test="${code == 404}">Trang hoặc tin phòng trọ bạn đang tìm không tồn tại hoặc đã bị gỡ bỏ.</c:when>
                <c:otherwise>Hệ thống gặp sự cố tạm thời. Vui lòng thử lại sau ít phút.</c:otherwise>
            </c:choose>
        </p>
        <div style="display:flex; justify-content:center; gap:10px;">
            <a href="${pageContext.request.contextPath}/home" class="btn btn-primary">Về trang chủ</a>
            <a href="javascript:history.back()" class="btn btn-outline">Quay lại</a>
        </div>
    </div>
</div>

<%@ include file="fragments/footer.jsp" %>
