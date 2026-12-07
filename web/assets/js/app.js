(function () {
    'use strict';

    // 1. Account & Saved Rooms Popovers
    var accBtn = document.getElementById('accountMenuBtn');
    var accMenu = document.getElementById('accountMenu');
    var savedBtn = document.getElementById('savedMenuBtn');
    var savedMenu = document.getElementById('savedMenu');

    function closeAllPopovers() {
        if (accMenu) accMenu.classList.remove('open');
        if (savedMenu) savedMenu.classList.remove('open');
    }

    if (accBtn && accMenu) {
        accBtn.addEventListener('click', function (e) {
            e.stopPropagation();
            var isOpen = accMenu.classList.contains('open');
            closeAllPopovers();
            if (!isOpen) accMenu.classList.add('open');
        });
    }

    if (savedBtn && savedMenu) {
        savedBtn.addEventListener('click', function (e) {
            e.stopPropagation();
            var isOpen = savedMenu.classList.contains('open');
            closeAllPopovers();
            if (!isOpen) {
                renderSavedMenu();
                savedMenu.classList.add('open');
            }
        });
    }

    document.addEventListener('click', closeAllPopovers);

    // 2. Saved Favorites (Lưu đầy đủ metadata vào localStorage để mở lại từ Header bất cứ lúc nào)
    var savedKey = 'trotot_saved_items_v2';
    function getSavedMap() {
        try { return JSON.parse(localStorage.getItem(savedKey) || '{}'); }
        catch (e) { return {}; }
    }
    function setSavedMap(map) {
        try { localStorage.setItem(savedKey, JSON.stringify(map)); } catch (e) {}
    }

    function updateSavedCount() {
        var badge = document.getElementById('savedCountBadge');
        if (!badge) return;
        var count = Object.keys(getSavedMap()).length;
        badge.textContent = count;
        badge.style.display = count > 0 ? 'inline-flex' : 'none';
    }

    function renderSavedMenu() {
        var listEl = document.getElementById('savedMenuList');
        if (!listEl) return;
        var map = getSavedMap();
        var keys = Object.keys(map);
        if (keys.length === 0) {
            listEl.innerHTML = '<div style="padding:14px 10px; font-size:12.5px; color:#757575; text-align:center;">Ch\u01b0a c\u00f3 tin ph\u00f2ng n\u00e0o \u0111\u01b0\u1ee3c l\u01b0u.</div>';
            return;
        }
        var html = '';
        keys.forEach(function (id) {
            var item = map[id];
            if (!item) return;
            html += '<a href="' + item.url + '" class="saved-item-row">'
                + '<img src="' + item.img + '" alt="">'
                + '<div class="saved-item-meta">'
                + '<div class="saved-item-title"></div>'
                + '<div class="saved-item-price"></div>'
                + '</div></a>';
        });
        listEl.innerHTML = html;
        var rows = listEl.querySelectorAll('.saved-item-row');
        keys.forEach(function (id, idx) {
            if (!rows[idx] || !map[id]) return;
            rows[idx].querySelector('.saved-item-title').textContent = map[id].title;
            rows[idx].querySelector('.saved-item-price').textContent = map[id].price;
        });
    }

    var savedMap = getSavedMap();
    document.querySelectorAll('.stay-heart-btn').forEach(function (btn) {
        var id = btn.getAttribute('data-room-id');
        if (id && savedMap[id]) {
            btn.classList.add('saved');
        }
        btn.addEventListener('click', function (e) {
            e.preventDefault();
            e.stopPropagation();
            var map = getSavedMap();
            if (map[id]) {
                delete map[id];
                btn.classList.remove('saved');
            } else {
                map[id] = {
                    title: btn.getAttribute('data-title') || ('Ph\u00f2ng #' + id),
                    price: btn.getAttribute('data-price') || '',
                    img: btn.getAttribute('data-img') || '',
                    url: btn.getAttribute('data-url') || ('room?id=' + id)
                };
                btn.classList.add('saved');
            }
            setSavedMap(map);
            updateSavedCount();
        });
    });
    updateSavedCount();

    // 3. Detail page gallery thumbnails switcher
    var mainPhoto = document.getElementById('detailMainImg');
    if (mainPhoto) {
        document.querySelectorAll('.detail-thumb').forEach(function (thumb) {
            thumb.addEventListener('click', function () {
                var src = thumb.getAttribute('data-src');
                if (src) {
                    mainPhoto.src = src;
                    document.querySelectorAll('.detail-thumb').forEach(function (t) {
                        t.classList.remove('active');
                    });
                    thumb.classList.add('active');
                }
            });
        });
    }

    // 4. Booking Guests Stepper (- / +)
    var minusBtn = document.getElementById('guestMinus');
    var plusBtn = document.getElementById('guestPlus');
    var guestCountEl = document.getElementById('guestCountDisplay');
    var guestInput = document.getElementById('guestsInput');
    if (minusBtn && plusBtn && guestCountEl && guestInput) {
        function updateGuests(delta) {
            var val = parseInt(guestInput.value || '1', 10) + delta;
            val = Math.max(1, Math.min(6, val));
            guestInput.value = val;
            guestCountEl.textContent = val + ' ng\u01b0\u1eddi';
        }
        minusBtn.addEventListener('click', function () { updateGuests(-1); });
        plusBtn.addEventListener('click', function () { updateGuests(1); });
    }

    // 5. Confirm Delete Forms & Image Preview
    document.addEventListener('submit', function (e) {
        var msg = e.target.getAttribute('data-confirm');
        if (msg && !window.confirm(msg)) {
            e.preventDefault();
        }
    });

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
