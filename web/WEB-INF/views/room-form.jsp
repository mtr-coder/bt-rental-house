<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="isEdit" value="${formMode == 'edit'}"/>
<c:set var="pageTitle" value="${isEdit ? 'Cập nhật tin phòng trọ' : 'Đăng tin phòng trọ mới'} — TroTot" scope="request"/>
<c:set var="activeNav" value="my-rooms" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<section class="section-main">
    <div class="container" style="max-width: 820px;">
        <div class="page-header">
            <div>
                <h1>${isEdit ? 'Cập nhật thông tin phòng trọ' : 'Đăng tin phòng trọ mới'}</h1>
                <p>Điền đầy đủ thông tin chính xác giúp người thuê dễ dàng tìm thấy phòng của bạn.</p>
            </div>
            <a href="${pageContext.request.contextPath}/user/my-rooms" class="btn btn-outline">Quay lại</a>
        </div>

        <c:if test="${not empty error}">
            <div class="alert alert-danger"><c:out value="${error}"/></div>
        </c:if>

        <div class="panel">
            <c:set var="formAction" value="${isEdit ? '/user/room/edit' : '/user/room/create'}"/>
            <form action="${pageContext.request.contextPath}${formAction}?_csrf=${sessionScope.CSRF_TOKEN}"
                  method="post" enctype="multipart/form-data">
                <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                <c:if test="${isEdit}">
                    <input type="hidden" name="id" value="${room.id}">
                    <input type="hidden" name="from" value="<c:out value='${param.from}'/>">
                </c:if>

                <div class="form-group">
                    <label class="form-label" for="title">Tiêu đề tin đăng *</label>
                    <input type="text" id="title" name="title" class="form-control" required minlength="10" maxlength="180"
                           value="<c:out value='${room.title}'/>"
                           placeholder="Ví dụ: Phòng trọ mới xây có gác lửng, ban công thoáng gần ĐH Bách Khoa">
                </div>

                <div class="form-grid-3">
                    <div class="form-group">
                        <label class="form-label" for="price">Giá thuê (VNĐ/tháng) *</label>
                        <input type="number" id="price" name="price" class="form-control tabular-nums"
                               required min="300000" max="200000000" step="50000"
                               value="${room.price > 0 ? room.price : ''}" placeholder="2800000">
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="area">Diện tích (m²) *</label>
                        <input type="number" id="area" name="area" class="form-control tabular-nums"
                               required min="5" max="1000" step="0.5"
                               value="${room.area > 0 ? room.area : ''}" placeholder="24">
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="roomType">Loại hình *</label>
                        <select id="roomType" name="roomType" class="form-select" required>
                            <option value="PHONG_TRO" ${room.roomType == 'PHONG_TRO' ? 'selected' : ''}>Phòng trọ</option>
                            <option value="CAN_HO_MINI" ${room.roomType == 'CAN_HO_MINI' ? 'selected' : ''}>Căn hộ mini</option>
                            <option value="NGUYEN_CAN" ${room.roomType == 'NGUYEN_CAN' ? 'selected' : ''}>Nhà nguyên căn</option>
                            <option value="O_GHEP" ${room.roomType == 'O_GHEP' ? 'selected' : ''}>Ở ghép</option>
                        </select>
                    </div>
                </div>

                <div class="form-grid-2">
                    <div class="form-group">
                        <label class="form-label" for="districtId">Quận / Huyện *</label>
                        <select id="districtId" name="districtId" class="form-select" required>
                            <option value="">-- Chọn quận / huyện --</option>
                            <c:forEach var="d" items="${districts}">
                                <option value="${d.id}" ${room.districtId == d.id ? 'selected' : ''}>
                                    <c:out value="${d.name}"/>
                                </option>
                            </c:forEach>
                        </select>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="address">Địa chỉ chi tiết *</label>
                        <input type="text" id="address" name="address" class="form-control" required maxlength="255"
                               value="<c:out value='${room.address}'/>" placeholder="Số nhà, tên đường, phường">
                    </div>
                </div>

                <div class="form-group">
                    <label class="form-label">Tiện ích sẵn có</label>
                    <c:set var="amStr" value=",${room.amenities},"/>
                    <div class="checkbox-grid">
                        <c:forTokens items="Điều hòa,Nóng lạnh,Wifi,Gác lửng,Ban công,Chỗ để xe,Khóa vân tay,Giờ tự do,Nội thất đầy đủ,Máy giặt,Tủ lạnh,Thang máy" delims="," var="opt">
                            <label class="checkbox-item">
                                <input type="checkbox" name="amenities" value="${opt}"
                                       ${fn:contains(amStr, opt) ? 'checked' : ''}>
                                <span><c:out value="${opt}"/></span>
                            </label>
                        </c:forTokens>
                    </div>
                </div>

                <div class="form-group">
                    <label class="form-label" for="description">Mô tả chi tiết *</label>
                    <textarea id="description" name="description" class="form-control" required minlength="20" maxlength="4000"
                              placeholder="Mô tả rõ tình trạng phòng, giá điện nước, an ninh, vị trí gần trường học/chợ..."><c:out value="${room.description}"/></textarea>
                </div>

                <div class="form-grid-2">
                    <div class="form-group">
                        <label class="form-label" for="imageFile">Tải ảnh phòng từ máy (JPG/PNG/WEBP, tối đa 3MB)</label>
                        <input type="file" id="imageFile" name="imageFile" class="form-control" accept="image/jpeg,image/png,image/webp" style="padding-top:7px;">
                        <div class="form-hint">Hệ thống kiểm tra định dạng ảnh thực tế (magic bytes) để đảm bảo an toàn.</div>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="imageUrl">Hoặc nhập URL ảnh (https://...)</label>
                        <input type="url" id="imageUrl" name="imageUrl" class="form-control"
                               value="<c:out value='${room.imageUrl}'/>" placeholder="https://images.unsplash.com/...">
                    </div>
                </div>

                <div style="margin-bottom:16px;">
                    <img id="imagePreview" src="<c:out value='${room.imageUrl}'/>" alt="Xem trước ảnh phòng"
                         style="max-height:180px; border-radius:8px; border:1px solid var(--color-border); ${empty room.imageUrl ? 'display:none;' : ''}">
                </div>

                <div class="form-grid-2">
                    <div class="form-group">
                        <label class="form-label" for="contactName">Tên người liên hệ *</label>
                        <input type="text" id="contactName" name="contactName" class="form-control" required
                               value="<c:out value='${room.contactName}'/>">
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="contactPhone">Số điện thoại liên hệ *</label>
                        <input type="tel" id="contactPhone" name="contactPhone" class="form-control" required
                               pattern="0[0-9]{9,10}" value="<c:out value='${room.contactPhone}'/>">
                    </div>
                </div>

                <c:if test="${sessionScope.currentUser.admin or (isEdit and room.status == 'APPROVED')}">
                    <div class="form-group">
                        <label class="form-label" for="status">Trạng thái tin đăng</label>
                        <select id="status" name="status" class="form-select">
                            <c:choose>
                                <c:when test="${sessionScope.currentUser.admin}">
                                    <option value="APPROVED" ${room.status == 'APPROVED' ? 'selected' : ''}>Đang hiển thị (APPROVED)</option>
                                    <option value="PENDING" ${room.status == 'PENDING' ? 'selected' : ''}>Chờ duyệt (PENDING)</option>
                                    <option value="RENTED" ${room.status == 'RENTED' ? 'selected' : ''}>Đã cho thuê (RENTED)</option>
                                    <option value="HIDDEN" ${room.status == 'HIDDEN' ? 'selected' : ''}>Đã ẩn (HIDDEN)</option>
                                </c:when>
                                <c:otherwise>
                                    <option value="APPROVED" ${room.status == 'APPROVED' ? 'selected' : ''}>Đang hiển thị</option>
                                    <option value="RENTED" ${room.status == 'RENTED' ? 'selected' : ''}>Đánh dấu đã cho thuê</option>
                                </c:otherwise>
                            </c:choose>
                        </select>
                    </div>
                </c:if>

                <div style="display:flex; justify-content:flex-end; gap:10px; padding-top:10px; border-top:1px solid var(--color-border);">
                    <a href="${pageContext.request.contextPath}/user/my-rooms" class="btn btn-outline">Hủy</a>
                    <button type="submit" class="btn btn-primary btn-lg">
                        ${isEdit ? 'Lưu thay đổi' : 'Đăng tin phòng trọ'}
                    </button>
                </div>
            </form>
        </div>
    </div>
</section>

<%@ include file="fragments/footer.jsp" %>
