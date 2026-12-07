<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="isEdit" value="${formMode == 'edit'}"/>
<c:set var="pageTitle" value="${isEdit ? 'Cập nhật tin đăng' : 'Đăng tin cho thuê mới'} — TroTot" scope="request"/>
<c:set var="activeNav" value="my-rooms" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<section class="inner-page">
    <div class="container" style="max-width:900px;">
        <div class="inner-head">
            <div>
                <h1>${isEdit ? 'Cập nhật tin phòng trọ' : 'Đăng tin cho thuê mới'}</h1>
                <p>Điền đầy đủ thông tin chính xác giúp người thuê tìm thấy phòng nhanh hơn.</p>
            </div>
            <a href="${pageContext.request.contextPath}/user/my-rooms" class="btn btn-outline">Quay lại</a>
        </div>

        <c:if test="${not empty error}">
            <div class="alert alert-danger"><c:out value="${error}"/></div>
        </c:if>

        <c:set var="formAction" value="${isEdit ? '/user/room/edit' : '/user/room/create'}"/>
        <form action="${pageContext.request.contextPath}${formAction}?_csrf=${sessionScope.CSRF_TOKEN}"
              method="post" enctype="multipart/form-data">
            <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
            <c:if test="${isEdit}">
                <input type="hidden" name="id" value="${room.id}">
                <input type="hidden" name="from" value="<c:out value='${param.from}'/>">
            </c:if>

            <div class="card-box" style="margin-bottom:16px;">
                <h2 class="form-section-title">1. Khu vực &amp; Địa chỉ</h2>
                <div class="form-grid-2">
                    <div class="form-group" style="margin-bottom:0;">
                        <label class="form-label" for="districtId">Quận / Huyện tại Đà Nẵng *</label>
                        <select id="districtId" name="districtId" class="form-select" required>
                            <option value="">-- Chọn quận / huyện --</option>
                            <c:forEach var="d" items="${districts}">
                                <option value="${d.id}" ${room.districtId == d.id ? 'selected' : ''}><c:out value="${d.name}"/></option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="form-group" style="margin-bottom:0;">
                        <label class="form-label" for="address">Địa chỉ cụ thể *</label>
                        <input type="text" id="address" name="address" class="form-control" required maxlength="255"
                               value="<c:out value='${room.address}'/>" placeholder="Số nhà, tên đường, phường">
                    </div>
                </div>
            </div>

            <div class="card-box" style="margin-bottom:16px;">
                <h2 class="form-section-title">2. Thông tin mô tả &amp; Giá cho thuê</h2>
                <div class="form-group">
                    <label class="form-label" for="title">Tiêu đề tin đăng *</label>
                    <input type="text" id="title" name="title" class="form-control" required minlength="10" maxlength="180"
                           value="<c:out value='${room.title}'/>" placeholder="Ví dụ: Phòng trọ mới xây có gác lửng, ban công thoáng gần ĐH Bách Khoa">
                </div>

                <div class="form-grid-3">
                    <div class="form-group">
                        <label class="form-label" for="roomType">Loại chuyên mục *</label>
                        <select id="roomType" name="roomType" class="form-select" required>
                            <option value="PHONG_TRO" ${room.roomType == 'PHONG_TRO' ? 'selected' : ''}>Cho thuê phòng trọ</option>
                            <option value="CAN_HO_MINI" ${room.roomType == 'CAN_HO_MINI' ? 'selected' : ''}>Căn hộ mini</option>
                            <option value="NGUYEN_CAN" ${room.roomType == 'NGUYEN_CAN' ? 'selected' : ''}>Nhà nguyên căn</option>
                            <option value="O_GHEP" ${room.roomType == 'O_GHEP' ? 'selected' : ''}>Tìm người ở ghép</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label class="form-label" for="price">Giá cho thuê (VNĐ/tháng) *</label>
                        <input type="number" id="price" name="price" class="form-control tabular-nums"
                               required min="300000" max="200000000" step="50000"
                               value="${room.price > 0 ? room.price : ''}" placeholder="2800000">
                    </div>
                    <div class="form-group">
                        <label class="form-label" for="area">Diện tích (m²) *</label>
                        <input type="number" id="area" name="area" class="form-control tabular-nums"
                               required min="5" max="1000" step="0.5"
                               value="${room.area > 0 ? room.area : ''}" placeholder="25">
                    </div>
                </div>

                <div class="form-group">
                    <label class="form-label">Đặc điểm &amp; Tiện nghi</label>
                    <c:set var="amStr" value=",${room.amenities},"/>
                    <div class="checkbox-grid">
                        <c:forTokens items="Điều hòa,Nóng lạnh,Wifi,Gác lửng,Ban công,Chỗ để xe,Khóa vân tay,Giờ tự do,Nội thất đầy đủ,Máy giặt,Tủ lạnh,Thang máy" delims="," var="opt">
                            <label class="checkbox-item">
                                <input type="checkbox" name="amenities" value="${opt}" ${fn:contains(amStr, opt) ? 'checked' : ''}>
                                <span><c:out value="${opt}"/></span>
                            </label>
                        </c:forTokens>
                    </div>
                </div>

                <div class="form-group" style="margin-bottom:0;">
                    <label class="form-label" for="description">Nội dung mô tả chi tiết *</label>
                    <textarea id="description" name="description" class="form-control" required minlength="20" maxlength="4000"
                              placeholder="Mô tả rõ tình trạng phòng, giá điện nước, an ninh, giờ giấc..."><c:out value="${room.description}"/></textarea>
                </div>
            </div>

            <div class="card-box" style="margin-bottom:16px;">
                <h2 class="form-section-title">3. Hình ảnh phòng</h2>
                <div class="form-grid-2">
                    <div class="form-group">
                        <label class="form-label" for="imageFile">Chọn ảnh từ máy (JPG/PNG/WEBP, chọn tối đa 5 ảnh)</label>
                        <input type="file" id="imageFile" name="imageFile" class="form-control" accept="image/jpeg,image/png,image/webp" multiple style="padding-top:7px;">
                    </div>
                    <div class="form-group">
                        <label class="form-label" for="imageUrl">Hoặc nhập URL ảnh (https://...)</label>
                        <input type="url" id="imageUrl" name="imageUrl" class="form-control"
                               value="<c:out value='${room.imageUrl}'/>" placeholder="https://images.unsplash.com/...">
                    </div>
                </div>
                <div>
                    <img id="imagePreview" src="<c:out value='${room.imageUrl}'/>" alt="Xem trước ảnh"
                         style="max-height:180px; border-radius:6px; border:1px solid var(--border); ${empty room.imageUrl ? 'display:none;' : ''}">
                </div>
            </div>

            <div class="card-box">
                <h2 class="form-section-title">4. Thông tin liên hệ</h2>
                <div class="form-grid-2">
                    <div class="form-group">
                        <label class="form-label" for="contactName">Tên người liên hệ *</label>
                        <input type="text" id="contactName" name="contactName" class="form-control" required value="<c:out value='${room.contactName}'/>">
                    </div>
                    <div class="form-group">
                        <label class="form-label" for="contactPhone">Số điện thoại *</label>
                        <input type="tel" id="contactPhone" name="contactPhone" class="form-control" required pattern="0[0-9]{9,10}" value="<c:out value='${room.contactPhone}'/>">
                    </div>
                </div>

                <c:if test="${sessionScope.currentUser.admin or (isEdit and room.status == 'APPROVED')}">
                    <div class="form-group">
                        <label class="form-label" for="status">Trạng thái tin đăng</label>
                        <select id="status" name="status" class="form-select">
                            <c:choose>
                                <c:when test="${sessionScope.currentUser.admin}">
                                    <option value="APPROVED" ${room.status == 'APPROVED' ? 'selected' : ''}>Đang hiển thị</option>
                                    <option value="PENDING" ${room.status == 'PENDING' ? 'selected' : ''}>Chờ duyệt</option>
                                    <option value="RENTED" ${room.status == 'RENTED' ? 'selected' : ''}>Đã cho thuê</option>
                                    <option value="HIDDEN" ${room.status == 'HIDDEN' ? 'selected' : ''}>Đã ẩn</option>
                                </c:when>
                                <c:otherwise>
                                    <option value="APPROVED" ${room.status == 'APPROVED' ? 'selected' : ''}>Đang cho thuê</option>
                                    <option value="RENTED" ${room.status == 'RENTED' ? 'selected' : ''}>Đánh dấu đã cho thuê</option>
                                </c:otherwise>
                            </c:choose>
                        </select>
                    </div>
                </c:if>

                <div style="display:flex; justify-content:flex-end; gap:10px; padding-top:12px; border-top:1px solid var(--border);">
                    <a href="${pageContext.request.contextPath}/user/my-rooms" class="btn btn-outline">Hủy</a>
                    <button type="submit" class="btn btn-accent">${isEdit ? 'Lưu thay đổi' : 'Hoàn tất & Đăng tin'}</button>
                </div>
            </div>
        </form>
    </div>
</section>

<%@ include file="fragments/footer.jsp" %>
