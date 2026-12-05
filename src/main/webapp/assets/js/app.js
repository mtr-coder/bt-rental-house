(function () {
    'use strict';

    // Xác nhận các thao tác xóa nhạy cảm
    document.addEventListener('submit', function (e) {
        var form = e.target;
        var msg = form.getAttribute('data-confirm');
        if (msg && !window.confirm(msg)) {
            e.preventDefault();
        }
    });

    // Sao chép số điện thoại trên trang chi tiết phòng
    var copyBtn = document.getElementById('copyPhoneBtn');
    if (copyBtn) {
        copyBtn.addEventListener('click', function () {
            var phone = copyBtn.getAttribute('data-phone');
            if (!phone) return;
            if (navigator.clipboard && navigator.clipboard.writeText) {
                navigator.clipboard.writeText(phone).then(function () {
                    var orig = copyBtn.textContent;
                    copyBtn.textContent = 'Đã sao chép: ' + phone;
                    setTimeout(function () { copyBtn.textContent = orig; }, 2000);
                });
            }
        });
    }

    // Xem trước ảnh khi nhập URL hoặc chọn file trong form đăng/sửa tin
    var urlInput = document.getElementById('imageUrl');
    var fileInput = document.getElementById('imageFile');
    var previewImg = document.getElementById('imagePreview');

    if (urlInput && previewImg) {
        urlInput.addEventListener('change', function () {
            var val = urlInput.value.trim();
            if (val && (val.startsWith('http://') || val.startsWith('https://') || val.startsWith('/'))) {
                previewImg.src = val;
                previewImg.style.display = 'block';
            }
        });
    }

    if (fileInput && previewImg) {
        fileInput.addEventListener('change', function () {
            var file = fileInput.files && fileInput.files[0];
            if (file && file.type.startsWith('image/')) {
                var reader = new FileReader();
                reader.onload = function (ev) {
                    previewImg.src = ev.target.result;
                    previewImg.style.display = 'block';
                };
                reader.readAsDataURL(file);
            }
        });
    }
})();
