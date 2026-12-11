<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="Thông tin tài khoản — TroTot3T" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<section class="manage-page" style="padding: 28px 0 56px;">
    <div class="container" style="max-width:920px;">
        <div class="manage-head">
            <div>
                <h1>Thông tin tài khoản</h1>
                <p>Cập nhật họ tên, số điện thoại, email, ảnh đại diện và mật khẩu bảo mật.</p>
            </div>
        </div>

        <c:if test="${not empty sessionScope.flashSuccess}">
            <div class="alert alert-success"><c:out value="${sessionScope.flashSuccess}"/></div>
            <c:remove var="flashSuccess" scope="session"/>
        </c:if>
        <c:if test="${not empty sessionScope.flashWarning}">
            <div class="alert alert-warning"><c:out value="${sessionScope.flashWarning}"/></div>
            <c:remove var="flashWarning" scope="session"/>
        </c:if>

        <div class="form-grid-2" style="gap:20px; align-items:start;">
            <!-- Form 1: Thông tin cá nhân & Ảnh đại diện -->
            <div class="card-box">
                <h2 class="form-section-title">1. Hồ sơ cá nhân</h2>

                <div style="display:flex; align-items:center; gap:16px; margin-bottom:18px; padding-bottom:16px; border-bottom:1px solid var(--border);">
                    <c:choose>
                        <c:when test="${not empty sessionScope.currentUser.avatarUrl}">
                            <img id="imagePreview" src="<c:out value='${sessionScope.currentUser.avatarUrl}'/>"
                                 alt="Avatar" style="width:68px; height:68px; border-radius:50%; object-fit:cover; border:2px solid #E2E8F0;">
                        </c:when>
                        <c:otherwise>
                            <div class="owner-card-avatar owner-card-avatar-fallback" style="width:68px; height:68px; font-size:24px;">
                                <c:out value="${fn:toUpperCase(fn:substring(sessionScope.currentUser.fullName, 0, 1))}"/>
                            </div>
                            <img id="imagePreview" src="" alt="Preview" style="width:68px; height:68px; border-radius:50%; object-fit:cover; display:none; border:2px solid #E2E8F0;">
                        </c:otherwise>
                    </c:choose>
                    <div>
                        <div style="font-size:16px; font-weight:700; color:var(--ink);">
                            <c:out value="${sessionScope.currentUser.fullName}"/>
                        </div>
                        <div style="font-size:13px; color:var(--ink-muted);">
                            @<c:out value="${sessionScope.currentUser.username}"/> · ${sessionScope.currentUser.admin ? 'Quản trị viên' : 'Thành viên'}
                        </div>
                    </div>
                </div>

                <form action="${pageContext.request.contextPath}/user/profile?_csrf=${sessionScope.CSRF_TOKEN}"
                      method="post" enctype="multipart/form-data">
                    <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                    <input type="hidden" name="action" value="updateInfo">

                    <div class="form-group">
                        <label class="form-label" for="fullName">Họ và tên *</label>
                        <input type="text" id="fullName" name="fullName" class="form-control" required maxlength="100"
                               value="<c:out value='${sessionScope.currentUser.fullName}'/>">
                    </div>

                    <div class="form-grid-2">
                        <div class="form-group">
                            <label class="form-label" for="phone">Số điện thoại *</label>
                            <input type="tel" id="phone" name="phone" class="form-control" required pattern="0[0-9]{9,10}"
                                   value="<c:out value='${sessionScope.currentUser.phone}'/>">
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="email">Email *</label>
                            <input type="email" id="email" name="email" class="form-control" required maxlength="120"
                                   value="<c:out value='${sessionScope.currentUser.email}'/>">
                        </div>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="imageFile">Tải ảnh đại diện mới (JPG, PNG, WEBP)</label>
                        <input type="file" id="imageFile" name="avatarFile" class="form-control" accept=".jpg,.jpeg,.png,.webp" style="padding-top:6px;">
                    </div>

                    <button type="submit" class="btn btn-primary btn-block" style="height:40px;">Lưu thay đổi</button>
                </form>
            </div>

            <!-- Form 2: Đổi mật khẩu -->
            <div class="card-box">
                <h2 class="form-section-title">2. Đổi mật khẩu</h2>
                <form action="${pageContext.request.contextPath}/user/profile?_csrf=${sessionScope.CSRF_TOKEN}" method="post">
                    <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                    <input type="hidden" name="action" value="changePassword">

                    <div class="form-group">
                        <label class="form-label" for="currentPassword">Mật khẩu hiện tại *</label>
                        <input type="password" id="currentPassword" name="currentPassword" class="form-control" required placeholder="Nhập mật khẩu hiện tại">
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="newPassword">Mật khẩu mới *</label>
                        <input type="password" id="newPassword" name="newPassword" class="form-control" required minlength="8" placeholder="Tối thiểu 8 ký tự">
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="confirmPassword">Nhập lại mật khẩu mới *</label>
                        <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" required minlength="8" placeholder="Nhập lại mật khẩu mới">
                    </div>

                    <button type="submit" class="btn btn-outline btn-block" style="height:40px;">Cập nhật mật khẩu</button>
                </form>
            </div>
        </div>
    </div>
</section>

<%@ include file="fragments/footer.jsp" %>
