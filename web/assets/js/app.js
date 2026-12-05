(function () {
    'use strict';

    // 1. Sticky Navigation: transparent over hero, frosted warm peach on scroll
    var nav = document.getElementById('siteNav');
    var isHomeHero = document.body.classList.contains('page-home');

    function updateNav() {
        if (!nav || !isHomeHero) return;
        var y = window.pageYOffset || document.documentElement.scrollTop || 0;
        if (y > 120) {
            nav.classList.add('solid');
        } else {
            nav.classList.remove('solid');
        }
    }
    if (isHomeHero) {
        updateNav();
        window.addEventListener('scroll', updateNav, { passive: true });
    }

    // 2. Account Pill Dropdown
    var pillBtn = document.getElementById('accountPillBtn');
    var menu = document.getElementById('accountMenu');
    if (pillBtn && menu) {
        pillBtn.addEventListener('click', function (e) {
            e.stopPropagation();
            menu.classList.toggle('open');
        });
        document.addEventListener('click', function () {
            menu.classList.remove('open');
        });
    }

    // 3. Cinematic 3-Slide Hero with Soft Misty Right-to-Left Wipe
    var hero = document.getElementById('heroSection');
    if (hero) {
        var slides = hero.querySelectorAll('.hero-slide');
        var thumbs = hero.querySelectorAll('.rail-thumb');
        var mist = document.getElementById('heroMist');
        var capWrap = document.getElementById('railCaption');
        var capTitle = document.getElementById('railCapTitle');
        var capDesc = document.getElementById('railCapDesc');

        var captions = [
            { title: 'Khám phá Đà Nẵng', desc: 'Những căn phòng ngập nắng, gần trung tâm và biển Mỹ Khê được tuyển chọn kỹ lưỡng.' },
            { title: 'Chốn an cư lý tưởng', desc: 'Từ phòng trọ sinh viên gọn gàng đến căn hộ mini đầy đủ nội thất, minh bạch giá thuê.' },
            { title: 'Đặt lịch xem trực tiếp', desc: 'Kết nối thẳng với chủ nhà, xem phòng thực tế trước khi ký hợp đồng an toàn.' }
        ];

        var current = 0;
        var animating = false;
        var timer = null;

        function easeInOutCubic(t) {
            return t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;
        }

        function goToSlide(nextIdx) {
            if (animating || nextIdx === current || !slides[nextIdx]) return;
            animating = true;

            var outgoing = slides[current];
            var incoming = slides[nextIdx];
            var inPhoto = incoming.querySelector('.hero-photo');
            var outPhoto = outgoing.querySelector('.hero-photo');

            thumbs.forEach(function (btn, idx) {
                btn.classList.toggle('active', idx === nextIdx);
            });
            if (capWrap) capWrap.classList.add('fading');

            incoming.classList.add('incoming');
            var duration = 1200;
            var start = performance.now();

            function step(now) {
                var raw = Math.min(1, (now - start) / duration);
                var p = easeInOutCubic(raw);

                var opaqueStop = (p * 135) - 35;
                var midStop = (p * 135) - 17;
                var transStop = p * 135;
                var maskVal = 'linear-gradient(to left, rgba(0,0,0,1) ' + opaqueStop + '%, rgba(0,0,0,0.6) ' + midStop + '%, rgba(0,0,0,0) ' + transStop + '%)';
                incoming.style.webkitMaskImage = maskVal;
                incoming.style.maskImage = maskVal;

                if (inPhoto) {
                    var inScale = 1.11 - 0.07 * p;
                    var inX = 2 * (1 - p);
                    inPhoto.style.transform = 'scale(' + inScale.toFixed(4) + ') translateX(' + inX.toFixed(2) + '%)';
                }
                if (outPhoto) {
                    var outScale = 1.04 + 0.04 * p;
                    var outX = -2 * p;
                    outPhoto.style.transform = 'scale(' + outScale.toFixed(4) + ') translateX(' + outX.toFixed(2) + '%)';
                }
                if (mist) {
                    var edgePct = 100 - (p * 115);
                    mist.style.left = edgePct + 'vw';
                    mist.style.opacity = (Math.sin(Math.PI * raw) * 0.9).toFixed(3);
                }

                if (raw < 1) {
                    requestAnimationFrame(step);
                } else {
                    outgoing.classList.remove('active');
                    if (outPhoto) outPhoto.style.transform = 'scale(1.04)';
                    incoming.classList.remove('incoming');
                    incoming.classList.add('active');
                    incoming.style.webkitMaskImage = '';
                    incoming.style.maskImage = '';
                    if (inPhoto) inPhoto.style.transform = 'scale(1.04)';
                    if (mist) mist.style.opacity = '0';

                    current = nextIdx;
                    var activeThumb = thumbs[current];
                    if (capTitle && capDesc && activeThumb) {
                        var t = activeThumb.getAttribute('data-title');
                        var d = activeThumb.getAttribute('data-desc');
                        if (t) capTitle.textContent = t;
                        if (d) capDesc.textContent = d;
                    }
                    if (capWrap) capWrap.classList.remove('fading');
                    animating = false;
                }
            }

            requestAnimationFrame(step);
        }

        function resetAutoPlay() {
            if (timer) clearInterval(timer);
            timer = setInterval(function () {
                goToSlide((current + 1) % slides.length);
            }, 5600);
        }

        thumbs.forEach(function (btn, idx) {
            btn.addEventListener('click', function () {
                goToSlide(idx);
                resetAutoPlay();
            });
        });

        resetAutoPlay();
    }

    // 4. Saved Favorites (Heart toggle stored in localStorage)
    var savedKey = 'trotot_saved_rooms';
    function getSaved() {
        try { return JSON.parse(localStorage.getItem(savedKey) || '[]'); }
        catch (e) { return []; }
    }
    function setSaved(arr) {
        try { localStorage.setItem(savedKey, JSON.stringify(arr)); } catch (e) {}
    }

    var savedIds = getSaved();
    document.querySelectorAll('.stay-heart-btn').forEach(function (btn) {
        var id = btn.getAttribute('data-room-id');
        if (id && savedIds.indexOf(id) !== -1) {
            btn.classList.add('saved');
        }
        btn.addEventListener('click', function (e) {
            e.preventDefault();
            e.stopPropagation();
            var list = getSaved();
            var idx = list.indexOf(id);
            if (idx === -1) {
                list.push(id);
                btn.classList.add('saved');
            } else {
                list.splice(idx, 1);
                btn.classList.remove('saved');
            }
            setSaved(list);
        });
    });

    // 5. Detail page gallery thumbnails switcher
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

    // 6. Booking Guests Stepper (- / +)
    var minusBtn = document.getElementById('guestMinus');
    var plusBtn = document.getElementById('guestPlus');
    var guestCountEl = document.getElementById('guestCountDisplay');
    var guestInput = document.getElementById('guestsInput');
    if (minusBtn && plusBtn && guestCountEl && guestInput) {
        function updateGuests(delta) {
            var val = parseInt(guestInput.value || '1', 10) + delta;
            val = Math.max(1, Math.min(6, val));
            guestInput.value = val;
            guestCountEl.textContent = val + ' người';
        }
        minusBtn.addEventListener('click', function () { updateGuests(-1); });
        plusBtn.addEventListener('click', function () { updateGuests(1); });
    }

    // 7. Confirm Delete Forms & Image Preview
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
