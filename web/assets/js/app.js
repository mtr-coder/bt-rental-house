(function () {
    'use strict';

    // 1. Account, Saved Rooms & Sort Dropdown Popovers
    var accBtn = document.getElementById('accountMenuBtn');
    var accMenu = document.getElementById('accountMenu');
    var savedBtn = document.getElementById('savedMenuBtn');
    var savedMenu = document.getElementById('savedMenu');
    var sortBtn = document.getElementById('sortMenuBtn');
    var sortMenu = document.getElementById('sortMenu');

    function closeAllPopovers() {
        if (accMenu) accMenu.classList.remove('open');
        if (savedMenu) savedMenu.classList.remove('open');
        if (sortMenu) sortMenu.classList.remove('open');
        if (sortBtn) sortBtn.setAttribute('aria-expanded', 'false');
    }

    if (accBtn && accMenu) {
        accBtn.addEventListener('click', function (e) {
            e.stopPropagation();
            var isOpen = accMenu.classList.contains('open');
            closeAllPopovers();
            if (!isOpen) accMenu.classList.add('open');
        });
    }

    var savedLoggedIn = savedBtn && savedBtn.getAttribute('data-logged-in') === 'true';
    var savedUserId = savedBtn ? (savedBtn.getAttribute('data-user-id') || '') : '';
    var savedLoginUrl = savedBtn ? (savedBtn.getAttribute('data-login-url') || 'login') : 'login';

    function redirectToLoginForSaved() {
        var nextPath = window.location.pathname + window.location.search;
        window.location.href = savedLoginUrl + '?reason=saved&next=' + encodeURIComponent(nextPath);
    }

    if (savedBtn && savedMenu) {
        savedBtn.addEventListener('click', function (e) {
            e.stopPropagation();
            if (!savedLoggedIn) {
                redirectToLoginForSaved();
                return;
            }
            var isOpen = savedMenu.classList.contains('open');
            closeAllPopovers();
            if (!isOpen) {
                renderSavedMenu();
                savedMenu.classList.add('open');
            }
        });
    }

    if (sortBtn && sortMenu) {
        sortBtn.addEventListener('click', function (e) {
            e.stopPropagation();
            var isOpen = sortMenu.classList.contains('open');
            closeAllPopovers();
            if (!isOpen) {
                sortMenu.classList.add('open');
                sortBtn.setAttribute('aria-expanded', 'true');
            }
        });
        sortMenu.addEventListener('click', function (e) {
            e.stopPropagation();
        });
    }

    document.addEventListener('click', closeAllPopovers);

    // 2. Saved Favorites (Yêu cầu đăng nhập và lưu theo từng tài khoản)
    var savedKey = savedLoggedIn && savedUserId ? ('trotot_saved_items_u_' + savedUserId) : '';
    function getSavedMap() {
        if (!savedLoggedIn || !savedKey) return {};
        try { return JSON.parse(localStorage.getItem(savedKey) || '{}'); }
        catch (e) { return {}; }
    }
    function setSavedMap(map) {
        if (!savedLoggedIn || !savedKey) return;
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

    function syncHeartIcon(btn, isSaved) {
        var icon = btn.querySelector('i.fi');
        if (!icon) return;
        icon.classList.toggle('fi-sr-heart', !!isSaved);
        icon.classList.toggle('fi-br-heart', !isSaved);
    }

    var savedMap = getSavedMap();
    document.querySelectorAll('.stay-heart-btn').forEach(function (btn) {
        var id = btn.getAttribute('data-room-id');
        if (id && savedMap[id]) {
            btn.classList.add('saved');
            syncHeartIcon(btn, true);
        }
        btn.addEventListener('click', function (e) {
            e.preventDefault();
            e.stopPropagation();
            if (!savedLoggedIn) {
                redirectToLoginForSaved();
                return;
            }
            var map = getSavedMap();
            if (map[id]) {
                delete map[id];
                btn.classList.remove('saved');
                syncHeartIcon(btn, false);
            } else {
                map[id] = {
                    title: btn.getAttribute('data-title') || ('Ph\u00f2ng #' + id),
                    price: btn.getAttribute('data-price') || '',
                    img: btn.getAttribute('data-img') || '',
                    url: btn.getAttribute('data-url') || ('room?id=' + id)
                };
                btn.classList.add('saved');
                syncHeartIcon(btn, true);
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

    // 4. Reveal Phone & Direct Landlord Quick Chat (room-detail.jsp)
    var contactCard = document.getElementById('ownerContactCard');
    if (contactCard) {
        var revealBtn = document.getElementById('revealPhoneBtn');
        var openChatBtn = document.getElementById('openChatBtn');
        var closeChatBtn = document.getElementById('closeChatBtn');
        var chatDrawer = document.getElementById('roomChatDrawer');
        var chatMessagesEl = document.getElementById('roomChatMessages');
        var chatForm = document.getElementById('roomChatForm');
        var chatInput = document.getElementById('roomChatInput');
        var chatStatus = document.getElementById('roomChatStatus');
        var guestNameInput = document.getElementById('chatGuestName');
        var guestPhoneInput = document.getElementById('chatGuestPhone');

        var roomId = contactCard.getAttribute('data-room-id');
        var chatUrl = contactCard.getAttribute('data-chat-url');
        var csrfToken = contactCard.getAttribute('data-csrf');
        var isLoggedIn = contactCard.getAttribute('data-logged-in') === 'true';
        var loginUrl = contactCard.getAttribute('data-login-url') || 'login';

        function redirectToLoginForChat() {
            var nextPath = window.location.pathname + window.location.search;
            window.location.href = loginUrl + '?reason=chat&next=' + encodeURIComponent(nextPath);
        }

        if (revealBtn) {
            revealBtn.addEventListener('click', function () {
                var fullPhone = revealBtn.getAttribute('data-phone') || '';
                if (revealBtn.getAttribute('data-revealed') !== 'true') {
                    revealBtn.setAttribute('data-revealed', 'true');
                    revealBtn.classList.add('is-revealed');
                    var labelSpan = revealBtn.querySelector('span');
                    if (labelSpan) {
                        labelSpan.textContent = 'G\u1ecdi ' + fullPhone;
                    }
                } else if (fullPhone) {
                    window.location.href = 'tel:' + fullPhone;
                }
            });
        }

        function scrollChatBottom() {
            if (chatMessagesEl) {
                chatMessagesEl.scrollTop = chatMessagesEl.scrollHeight;
            }
        }

        function setDrawerOpen(open) {
            if (!chatDrawer) return;
            chatDrawer.hidden = !open;
            if (openChatBtn) {
                openChatBtn.setAttribute('aria-expanded', open ? 'true' : 'false');
            }
            if (open) {
                scrollChatBottom();
            }
        }

        function renderChatMessages(messages) {
            if (!chatMessagesEl) return;
            chatMessagesEl.innerHTML = '';
            if (!messages || messages.length === 0) {
                var empty = document.createElement('div');
                empty.className = 'room-chat-empty';
                empty.textContent = 'H\u00e3y g\u1eedi l\u1eddi ch\u00e0o ho\u1eb7c ch\u1ecdn c\u00e2u h\u1ecfi nhanh \u1edf tr\u00ean \u0111\u1ec3 trao \u0111\u1ed5i tr\u1ef1c ti\u1ebfp v\u1edbi ch\u1ee7 ph\u00f2ng.';
                chatMessagesEl.appendChild(empty);
                return;
            }
            messages.forEach(function (m) {
                var row = document.createElement('div');
                row.className = 'chat-bubble-row ' + (m.senderRole === 'OWNER' ? 'is-owner' : 'is-tenant');

                var bubble = document.createElement('div');
                bubble.className = 'chat-bubble';

                var meta = document.createElement('div');
                meta.className = 'chat-bubble-meta';
                var strong = document.createElement('strong');
                strong.textContent = m.senderName || 'Kh\u00e1ch';
                var time = document.createElement('span');
                time.textContent = m.time || '';
                meta.appendChild(strong);
                meta.appendChild(time);

                var text = document.createElement('div');
                text.className = 'chat-bubble-text';
                text.textContent = m.message || '';

                bubble.appendChild(meta);
                bubble.appendChild(text);
                row.appendChild(bubble);
                chatMessagesEl.appendChild(row);
            });
            if (openChatBtn) {
                var span = openChatBtn.querySelector('span');
                if (span) {
                    span.textContent = 'Chat (' + messages.length + ')';
                }
            }
            scrollChatBottom();
        }

        function sendChatText(text) {
            var trimmed = (text || '').trim();
            if (!trimmed || !chatUrl || !roomId) return;
            if (chatStatus) {
                chatStatus.textContent = '\u0110ang g\u1eedi tin nh\u1eafn...';
                chatStatus.classList.remove('is-error');
            }
            var body = new URLSearchParams();
            body.append('_csrf', csrfToken || '');
            body.append('roomId', roomId);
            body.append('message', trimmed);
            if (guestNameInput && guestNameInput.value.trim()) {
                body.append('senderName', guestNameInput.value.trim());
            }
            if (guestPhoneInput && guestPhoneInput.value.trim()) {
                body.append('senderPhone', guestPhoneInput.value.trim());
            }

            fetch(chatUrl, {
                method: 'POST',
                headers: {
                    'Accept': 'application/json',
                    'X-Requested-With': 'XMLHttpRequest',
                    'X-CSRF-Token': csrfToken || '',
                    'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'
                },
                body: body.toString()
            })
            .then(function (res) { return res.json(); })
            .then(function (data) {
                if (data && data.requireLogin) {
                    redirectToLoginForChat();
                    return;
                }
                if (!data || !data.ok) {
                    throw new Error((data && data.error) || 'Kh\u00f4ng th\u1ec3 g\u1eedi tin nh\u1eafn.');
                }
                renderChatMessages(data.messages);
                if (chatInput) chatInput.value = '';
                if (chatStatus) chatStatus.textContent = '\u0110\u00e3 g\u1eedi t\u1edbi ch\u1ee7 ph\u00f2ng.';
            })
            .catch(function (err) {
                if (chatStatus) {
                    chatStatus.textContent = err.message || 'L\u1ed7i k\u1ebft n\u1ed1i, vui l\u00f2ng th\u1eed l\u1ea1i.';
                    chatStatus.classList.add('is-error');
                }
            });
        }

        if (openChatBtn) {
            openChatBtn.addEventListener('click', function () {
                if (!isLoggedIn) {
                    redirectToLoginForChat();
                    return;
                }
                var willOpen = chatDrawer ? chatDrawer.hidden : true;
                setDrawerOpen(willOpen);
                if (willOpen && chatInput) {
                    chatInput.focus();
                }
            });
        }

        if (closeChatBtn) {
            closeChatBtn.addEventListener('click', function () {
                setDrawerOpen(false);
            });
        }

        document.querySelectorAll('.quick-chat-chip').forEach(function (chip) {
            chip.addEventListener('click', function () {
                if (!isLoggedIn) {
                    redirectToLoginForChat();
                    return;
                }
                var msg = chip.getAttribute('data-msg') || '';
                setDrawerOpen(true);
                sendChatText(msg);
            });
        });

        if (chatForm) {
            chatForm.addEventListener('submit', function (e) {
                e.preventDefault();
                sendChatText(chatInput ? chatInput.value : '');
            });
        }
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

    // 6. Global Toast Notifications (Converted from .auth-floating-data & .alert)
    function showFloatingToast(msg, type, idx) {
        if (!msg) return;
        var el = document.createElement('div');
        el.className = 'auth-floating-msg ' + (type === 'success' ? 'is-success' : 'is-error');
        var icon = document.createElement('i');
        icon.className = 'fi ' + (type === 'success' ? 'fi-br-check-circle' : 'fi-br-shield-check');
        icon.setAttribute('aria-hidden', 'true');
        var span = document.createElement('span');
        span.textContent = msg;
        el.appendChild(icon);
        el.appendChild(span);

        el.style.top = (108 + (idx || 0) * 62) + 'px';
        el.style.animationDelay = ((idx || 0) * 120) + 'ms';
        document.body.appendChild(el);

        setTimeout(function () {
            if (el && el.parentNode) el.parentNode.removeChild(el);
        }, 3800 + (idx || 0) * 120);
    }

    var toastIndex = 0;
    document.querySelectorAll('.auth-floating-data').forEach(function (item) {
        var msg = item.getAttribute('data-msg');
        var type = item.getAttribute('data-type') || 'error';
        if (msg) {
            showFloatingToast(msg, type, toastIndex++);
        }
    });

    document.querySelectorAll('.alert').forEach(function (alertEl) {
        var msg = (alertEl.textContent || '').trim();
        if (!msg) return;
        var isSuccess = alertEl.classList.contains('alert-success');
        showFloatingToast(msg, isSuccess ? 'success' : 'error', toastIndex++);
        if (alertEl.parentNode) {
            alertEl.parentNode.removeChild(alertEl);
        }
    });

    // 7. Auth 3D Flip Card & Password Toggle
    var authPage = document.querySelector('.messeeji-login-page');
    if (authPage) {
        var flipScene = document.getElementById('authFlipScene');
        var flipCard = document.getElementById('authFlipCard');

        document.querySelectorAll('.password-toggle-btn').forEach(function (btn) {
            btn.addEventListener('click', function () {
                var targetId = btn.getAttribute('data-target');
                var inp = document.getElementById(targetId);
                if (!inp) return;
                var show = inp.type === 'password';
                inp.type = show ? 'text' : 'password';
                var icon = btn.querySelector('i.fi');
                if (icon) {
                    icon.classList.toggle('fi-br-eye', !show);
                    icon.classList.toggle('fi-br-eye-crossed', show);
                }
                inp.focus();
            });
        });

        document.querySelectorAll('.flip-trigger-link').forEach(function (link) {
            link.addEventListener('click', function (e) {
                if (!flipScene || !flipCard) return;
                e.preventDefault();
                var toReg = link.getAttribute('data-flip-to') === 'register';
                flipScene.classList.toggle('is-register', toReg);
                flipScene.classList.toggle('is-login', !toReg);
                flipCard.classList.toggle('is-flipped', toReg);
                if (window.history && window.history.pushState) {
                    window.history.pushState(null, '', link.getAttribute('href'));
                }
            });
        });
    }

    // 8. Floating Messenger Widget (Bottom-Right for Guest, Owner & Admin)
    var msgWidget = document.getElementById('messengerWidget');
    if (msgWidget) {
        var msgFab = document.getElementById('messengerFab');
        var msgBox = document.getElementById('messengerBox');
        var msgClose = document.getElementById('messengerCloseBtn');
        var msgThreadsEl = document.getElementById('messengerThreads');
        var msgListEl = document.getElementById('messengerMessages');
        var msgForm = document.getElementById('messengerForm');
        var msgInput = document.getElementById('messengerInput');
        var msgConvoTitle = document.querySelector('#messengerConvoHead .messenger-convo-title');
        var msgRoomLink = document.getElementById('messengerRoomLink');
        var msgBadge = document.getElementById('messengerBadge');

        var mChatUrl = msgWidget.getAttribute('data-chat-url');
        var mRoomBase = msgWidget.getAttribute('data-room-base') || 'room?id=';
        var mCsrf = msgWidget.getAttribute('data-csrf') || '';
        var activeRoomId = null;
        var activePeerUserId = null;
        var activeIsOwnerView = false;

        var pageContactCard = document.getElementById('ownerContactCard');
        var currentRoomId = pageContactCard ? pageContactCard.getAttribute('data-room-id') : '';

        function renderBubbleList(container, messages, isOwnerView) {
            if (!container) return;
            container.innerHTML = '';
            if (!messages || messages.length === 0) {
                var empty = document.createElement('div');
                empty.className = 'messenger-empty-note';
                empty.textContent = 'Ch\u01b0a c\u00f3 tin nh\u1eafn n\u00e0o. H\u00e3y g\u1eedi l\u1eddi ch\u00e0o \u0111\u1ec3 b\u1eaft \u0111\u1ea7u!';
                container.appendChild(empty);
                return;
            }
            messages.forEach(function (m) {
                var isMine = isOwnerView ? (m.senderRole === 'OWNER') : (m.senderRole !== 'OWNER');
                var row = document.createElement('div');
                row.className = 'chat-bubble-row ' + (isMine ? 'is-tenant' : 'is-owner');
                var bubble = document.createElement('div');
                bubble.className = 'chat-bubble';
                var meta = document.createElement('div');
                meta.className = 'chat-bubble-meta';
                var strong = document.createElement('strong');
                strong.textContent = m.senderName || 'Kh\u00e1ch';
                var time = document.createElement('span');
                time.textContent = m.time || '';
                meta.appendChild(strong);
                meta.appendChild(time);
                var text = document.createElement('div');
                text.className = 'chat-bubble-text';
                text.textContent = m.message || '';
                bubble.appendChild(meta);
                bubble.appendChild(text);
                row.appendChild(bubble);
                container.appendChild(row);
            });
            container.scrollTop = container.scrollHeight;
        }

        function loadThreadMessages(roomId, peerUserId, roomTitle, partnerName, isOwnerView) {
            activeRoomId = roomId;
            activePeerUserId = peerUserId;
            activeIsOwnerView = !!isOwnerView;
            if (msgConvoTitle) {
                msgConvoTitle.textContent = (partnerName ? partnerName + ' \u2014 ' : '') + (roomTitle || ('Ph\u00f2ng #' + roomId));
            }
            if (msgRoomLink) {
                msgRoomLink.href = mRoomBase + roomId;
                msgRoomLink.hidden = false;
            }
            if (msgForm) msgForm.hidden = false;

            document.querySelectorAll('.messenger-thread-item').forEach(function (el) {
                var sameRoom = String(el.getAttribute('data-room-id')) === String(roomId);
                var samePeer = String(el.getAttribute('data-peer-id')) === String(peerUserId);
                el.classList.toggle('active', sameRoom && samePeer);
            });

            var msgUrl = mChatUrl + '?roomId=' + encodeURIComponent(roomId)
                + '&peerUserId=' + encodeURIComponent(peerUserId || '');
            fetch(msgUrl, { headers: { 'Accept': 'application/json' } })
                .then(function (r) { return r.json(); })
                .then(function (data) {
                    if (data && data.ok) {
                        renderBubbleList(msgListEl, data.messages, activeIsOwnerView);
                    }
                })
                .catch(function () {});
        }

        function loadThreads() {
            var url = mChatUrl + '?mode=threads';
            if (currentRoomId) url += '&currentRoomId=' + encodeURIComponent(currentRoomId);
            fetch(url, { headers: { 'Accept': 'application/json' } })
                .then(function (r) { return r.json(); })
                .then(function (data) {
                    if (!data || !data.ok) return;
                    if (data.loggedIn === false) {
                        if (msgBadge) msgBadge.hidden = true;
                        if (msgThreadsEl) {
                            msgThreadsEl.innerHTML = '<div class="messenger-empty-note">C\u1ea7n \u0111\u0103ng nh\u1eadp \u0111\u1ec3 xem h\u1ed9i tho\u1ea1i.</div>';
                        }
                        if (msgListEl) {
                            var mLoginUrl = msgWidget.getAttribute('data-login-url') || 'login';
                            var nextUrl = encodeURIComponent(window.location.pathname + window.location.search);
                            msgListEl.innerHTML = '<div class="messenger-empty-note">'
                                + '<div style="margin-bottom:10px;">Vui l\u00f2ng \u0111\u0103ng nh\u1eadp \u0111\u1ec3 nh\u1eafn tin v\u00e0 l\u01b0u l\u1ea1i l\u1ecbch s\u1eed chat v\u1edbi ch\u1ee7 tr\u1ecd.</div>'
                                + '<a href="' + mLoginUrl + '?reason=chat&next=' + nextUrl + '" class="btn btn-primary btn-sm">\u0110\u0103ng nh\u1eadp ngay</a>'
                                + '</div>';
                        }
                        if (msgForm) msgForm.hidden = true;
                        return;
                    }
                    var threads = data.threads || [];
                    if (msgBadge) {
                        msgBadge.textContent = threads.length;
                        msgBadge.hidden = threads.length === 0;
                    }
                    if (!msgThreadsEl) return;
                    msgThreadsEl.innerHTML = '';
                    if (threads.length === 0) {
                        var note = document.createElement('div');
                        note.className = 'messenger-empty-note';
                        note.textContent = 'Ch\u01b0a c\u00f3 h\u1ed9i tho\u1ea1i n\u00e0o. V\u00e0o trang ph\u00f2ng tr\u1ecd \u0111\u1ec3 nh\u1eafn cho ch\u1ee7 nh\u00e0.';
                        msgThreadsEl.appendChild(note);
                        return;
                    }
                    threads.forEach(function (t, idx) {
                        var btn = document.createElement('button');
                        btn.type = 'button';
                        btn.className = 'messenger-thread-item';
                        btn.setAttribute('data-room-id', t.roomId);
                        btn.setAttribute('data-peer-id', t.peerUserId || '');

                        var owner = document.createElement('div');
                        owner.className = 'messenger-thread-owner';
                        owner.textContent = t.partnerName || 'Kh\u00e1ch thu\u00ea';

                        var room = document.createElement('div');
                        room.className = 'messenger-thread-room';
                        room.textContent = t.roomTitle || ('Ph\u00f2ng #' + t.roomId);

                        var last = document.createElement('div');
                        last.className = 'messenger-thread-last';
                        last.textContent = t.lastMessage || '';

                        btn.appendChild(owner);
                        btn.appendChild(room);
                        btn.appendChild(last);
                        btn.addEventListener('click', function () {
                            loadThreadMessages(t.roomId, t.peerUserId, t.roomTitle, t.partnerName, t.isViewerOwner);
                        });
                        msgThreadsEl.appendChild(btn);

                        var matchActive = activeRoomId
                            && String(activeRoomId) === String(t.roomId)
                            && String(activePeerUserId) === String(t.peerUserId);
                        if (matchActive || (!activeRoomId && idx === 0)) {
                            loadThreadMessages(t.roomId, t.peerUserId, t.roomTitle, t.partnerName, t.isViewerOwner);
                        }
                    });
                })
                .catch(function () {});
        }

        if (msgFab && msgBox) {
            msgFab.addEventListener('click', function () {
                var open = msgBox.hidden;
                msgBox.hidden = !open;
                msgFab.setAttribute('aria-expanded', open ? 'true' : 'false');
                if (open) {
                    loadThreads();
                }
            });
        }

        if (msgClose && msgBox) {
            msgClose.addEventListener('click', function () {
                msgBox.hidden = true;
                if (msgFab) msgFab.setAttribute('aria-expanded', 'false');
            });
        }

        if (msgForm) {
            msgForm.addEventListener('submit', function (e) {
                e.preventDefault();
                var text = msgInput ? msgInput.value.trim() : '';
                if (!text || !activeRoomId) return;
                var body = new URLSearchParams();
                body.append('_csrf', mCsrf);
                body.append('roomId', activeRoomId);
                if (activePeerUserId) body.append('peerUserId', activePeerUserId);
                body.append('message', text);

                fetch(mChatUrl, {
                    method: 'POST',
                    headers: {
                        'Accept': 'application/json',
                        'X-Requested-With': 'XMLHttpRequest',
                        'X-CSRF-Token': mCsrf,
                        'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'
                    },
                    body: body.toString()
                })
                .then(function (r) { return r.json(); })
                .then(function (data) {
                    if (data && data.ok) {
                        if (msgInput) msgInput.value = '';
                        renderBubbleList(msgListEl, data.messages, activeIsOwnerView);
                        loadThreads();
                    }
                })
                .catch(function () {});
            });
        }
    }
})();
