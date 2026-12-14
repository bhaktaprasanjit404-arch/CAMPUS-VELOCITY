/**
 * CAPACITY CONNECT - STUDENT DASHBOARD CONTROLLER
 * Powers:
 *  - Live Search Bar Video Recommendations
 *  - Multi-language Video Grid & Continue Learning
 *  - YouTube-style Theater Video Modal + Reviews & Comments
 *  - Real Doubt Submission
 */
(function (window, document) {
    'use strict';

    let theaterPlayer = null;
    let activeTopic = 'All';
    let cachedVideos = [];
    let continueVideo = null;

    function ctx() {
        return window.CC_CTX !== undefined ? window.CC_CTX : '';
    }

    function escapeHtml(str) {
        if (!str) return '';
        return String(str)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;');
    }

    function getSelectedVideoLang() {
        return window.CC_I18N ? window.CC_I18N.getPrefs().videoLanguage : 'All';
    }

    document.addEventListener('DOMContentLoaded', () => {
        if (window.CapacityVideoPlayer && document.getElementById('theaterPlayerViewport')) {
            theaterPlayer = new window.CapacityVideoPlayer({
                contextPath: ctx(),
                viewportId: 'theaterPlayerViewport',
                titleId: 'theaterModalTitle',
                metaId: 'theaterMetaBadges',
                descId: 'theaterVideoDesc',
                likeBtnId: 'theaterLikeBtn',
                likeCountId: 'theaterLikeCount',
                viewsId: 'theaterViewsCount',
                ratingId: 'theaterRatingBadge',
                commentsListId: 'theaterCommentsList',
                commentFormId: 'theaterCommentForm',
                playerLangSelectId: 'theaterLangSelect',
                youtubeLinkId: 'theaterYoutubeLinkBtn'
            });
        }

        loadDashboardVideos();
        initSearchRecommendations();
        initTopicPills();
        initDoubtSubmission();
        initContinueLearning();
        initModalClosers();

        // Reload videos automatically when user changes Video Language in Settings!
        window.addEventListener('cc:prefs-changed', () => {
            loadDashboardVideos();
        });
    });

    function loadDashboardVideos() {
        const lang = getSelectedVideoLang();
        const langBadge = document.getElementById('dashVideoLangBadge');
        if (langBadge) {
            langBadge.textContent = lang === 'All' ? 'All Languages' : lang;
        }
        const grid = document.getElementById('dashboardVideosGrid');
        if (grid) {
            grid.innerHTML = `<div style="grid-column:1/-1;text-align:center;padding:28px;color:#64748B;font-size:13px;"><i class="fa-brands fa-youtube" style="color:#FF0000;margin-right:6px;"></i>Loading topic videos...</div>`;
        }

        const params = new URLSearchParams({
            action: 'list',
            topic: activeTopic,
            lang: lang
        });

        fetch(ctx() + '/VideoServlet?' + params.toString())
            .then(r => r.json())
            .then(data => {
                if (!data || !data.ok) return;
                cachedVideos = data.videos || [];
                renderVideoGrid(cachedVideos.slice(0, 8));
                updateContinueLearningCard(cachedVideos);
            })
            .catch(() => {
                if (grid) {
                    grid.innerHTML = `<div style="grid-column:1/-1;text-align:center;padding:28px;color:#64748B;font-size:13px;">Unable to load videos right now. Please try again.</div>`;
                }
            });
    }

    function updateContinueLearningCard(videos) {
        if (!videos || videos.length === 0) return;
        continueVideo = videos[0];
        const titleEl = document.getElementById('continueVideoTitle');
        const descEl = document.getElementById('continueVideoDesc');
        const thumbEl = document.getElementById('continueThumbImg');
        const durEl = document.getElementById('continueDurationHud');
        if (titleEl) titleEl.textContent = continueVideo.title;
        if (descEl) descEl.textContent = continueVideo.description || '';
        if (thumbEl && continueVideo.thumbnailUrl) thumbEl.src = continueVideo.thumbnailUrl;
        if (durEl) durEl.textContent = '0:00 / ' + (continueVideo.durationLabel || '12:45');
    }

    function renderVideoGrid(videos) {
        const grid = document.getElementById('dashboardVideosGrid');
        if (!grid) return;
        if (!videos || videos.length === 0) {
            grid.innerHTML = `<div style="grid-column:1/-1;text-align:center;padding:28px;color:#64748B;font-size:13px;">No videos found for this topic and language filter. Try selecting "All Languages" in Settings.</div>`;
            return;
        }

        grid.innerHTML = videos.map(v => {
            const isRec = v.sourceType === 'TEACHER_RECORDED' || v.sourceType === 'UPLOADED';
            const ytWatchUrl = window.CC_YOUTUBE_HELPERS ? window.CC_YOUTUBE_HELPERS.toYouTubeWatchUrl(v.videoUrl) : null;
            return `
                <div class="yt-video-card" data-vid-id="${v.id}">
                    <div class="yt-thumb-box">
                        <img src="${escapeHtml(v.thumbnailUrl)}" alt="${escapeHtml(v.title)}" loading="lazy">
                        <span class="yt-thumb-lang">${escapeHtml(v.language)}</span>
                        ${isRec ? `<span class="yt-thumb-rec-badge"><i class="fa-solid fa-circle-dot"></i> Teacher Video</span>` : ''}
                        ${ytWatchUrl ? `<a href="${escapeHtml(ytWatchUrl)}" target="_blank" rel="noopener noreferrer" class="yt-thumb-yt-badge${isRec ? ' below-rec' : ''}" title="Watch directly on YouTube"><i class="fa-brands fa-youtube"></i><span>YouTube</span></a>` : ''}
                        <span class="yt-thumb-duration">${escapeHtml(v.durationLabel || '12:00')}</span>
                        <div class="yt-thumb-play-hover"><span><i class="fa-solid fa-play"></i></span></div>
                    </div>
                    <div class="yt-card-body">
                        <span class="yt-card-topic">${escapeHtml(v.topic)}</span>
                        <h4 class="yt-card-title">${escapeHtml(v.title)}</h4>
                        <div class="yt-card-footer">
                            <span><i class="fa-solid fa-user-tie" style="color:#94A3B8;margin-right:4px;"></i>${escapeHtml(v.instructorName || 'Faculty')}</span>
                            <span><i class="fa-solid fa-star" style="color:#F59E0B;"></i> ${Number(v.avgRating || 4.8).toFixed(1)}</span>
                        </div>
                    </div>
                </div>
            `;
        }).join('');

        grid.querySelectorAll('.yt-thumb-yt-badge').forEach(link => {
            link.addEventListener('click', (e) => {
                e.stopPropagation();
            });
        });

        grid.querySelectorAll('.yt-video-card').forEach(card => {
            card.addEventListener('click', () => {
                const vidId = parseInt(card.getAttribute('data-vid-id'), 10);
                const found = cachedVideos.find(x => x.id === vidId);
                if (found) openTheaterVideoModal(found);
            });
        });
    }

    function initTopicPills() {
        const wrap = document.getElementById('dashTopicPills');
        if (!wrap) return;
        wrap.querySelectorAll('.topic-pill-btn').forEach(btn => {
            btn.addEventListener('click', () => {
                wrap.querySelectorAll('.topic-pill-btn').forEach(b => b.classList.remove('active'));
                btn.classList.add('active');
                activeTopic = btn.getAttribute('data-topic') || 'All';
                loadDashboardVideos();
            });
        });
    }

    function initContinueLearning() {
        const wrapper = document.getElementById('continueVideoWrapper');
        const watchBtn = document.getElementById('continueWatchBtn');
        const openContinue = () => {
            if (continueVideo) {
                openTheaterVideoModal(continueVideo);
            } else {
                window.location.href = ctx() + '/user/course-learning.jsp';
            }
        };
        if (wrapper) wrapper.addEventListener('click', openContinue);
        if (watchBtn) watchBtn.addEventListener('click', openContinue);
    }

    // =====================================================
    // LIVE SEARCH BAR -> SMART VIDEO RECOMMENDATIONS
    // =====================================================
    function initSearchRecommendations() {
        const input = document.getElementById('dashboardSearchInput');
        const dropdown = document.getElementById('searchRecommendDropdown');
        if (!input || !dropdown) return;

        let debounceTimer = null;
        let lastFetchedList = [];

        const runSearch = () => {
            const q = input.value.trim();
            if (!q) {
                dropdown.classList.remove('active');
                dropdown.innerHTML = '';
                return;
            }
            const lang = getSelectedVideoLang();
            fetch(ctx() + '/VideoServlet?action=recommend&q=' + encodeURIComponent(q) + '&lang=' + encodeURIComponent(lang))
                .then(r => r.json())
                .then(data => {
                    if (!data || !data.ok) return;
                    const matches = data.matches || [];
                    const related = data.related || [];
                    lastFetchedList = matches.concat(related);

                    if (matches.length === 0 && related.length === 0) {
                        dropdown.innerHTML = `
                            <div class="search-rec-header">
                                <span>No direct video match for "${escapeHtml(q)}"</span>
                                <a href="${ctx()}/user/course-learning.jsp" style="color:#FF385C;text-decoration:none;">Browse 130+ Videos &rarr;</a>
                            </div>
                        `;
                        dropdown.classList.add('active');
                        return;
                    }

                    let html = `
                        <div class="search-rec-header">
                            <span><i class="fa-solid fa-wand-magic-sparkles"></i> Recommended Videos for "${escapeHtml(q)}" (${data.totalMatches})</span>
                            <a href="${ctx()}/user/course-learning.jsp?q=${encodeURIComponent(q)}" style="color:#FF385C;text-decoration:none;">Open Full Results &rarr;</a>
                        </div>
                    `;

                    html += matches.slice(0, 5).map(v => renderSearchItem(v)).join('');

                    if (related.length > 0) {
                        html += `
                            <div class="search-rec-header" style="background:#F8FAFC;color:#475569;">
                                <span><i class="fa-solid fa-sparkles" style="color:#14B8A6;"></i> Related Topic Recommendations</span>
                            </div>
                        `;
                        html += related.slice(0, 3).map(v => renderSearchItem(v)).join('');
                    }

                    dropdown.innerHTML = html;
                    dropdown.classList.add('active');

                    dropdown.querySelectorAll('.yt-inline-yt-link').forEach(link => {
                        link.addEventListener('click', (e) => {
                            e.stopPropagation();
                        });
                    });

                    dropdown.querySelectorAll('.search-rec-item').forEach(row => {
                        row.addEventListener('click', () => {
                            const id = parseInt(row.getAttribute('data-rec-id'), 10);
                            const v = lastFetchedList.find(item => item.id === id);
                            if (v) {
                                dropdown.classList.remove('active');
                                openTheaterVideoModal(v);
                            }
                        });
                    });
                })
                .catch(() => {});
        };

        function renderSearchItem(v) {
            const ytWatchUrl = window.CC_YOUTUBE_HELPERS ? window.CC_YOUTUBE_HELPERS.toYouTubeWatchUrl(v.videoUrl) : null;
            return `
                <div class="search-rec-item" data-rec-id="${v.id}">
                    <img class="search-rec-thumb" src="${escapeHtml(v.thumbnailUrl)}" alt="">
                    <div class="search-rec-info">
                        <div class="search-rec-title">${escapeHtml(v.title)}</div>
                        <div class="search-rec-meta">
                            <span class="search-rec-pill">${escapeHtml(v.topic)}</span>
                            <span class="search-rec-pill lang">${escapeHtml(v.language)}</span>
                            <span>★ ${Number(v.avgRating || 4.8).toFixed(1)}</span>
                            <span>${escapeHtml(v.durationLabel || '12:00')}</span>
                        </div>
                    </div>
                    ${ytWatchUrl ? `<a href="${escapeHtml(ytWatchUrl)}" target="_blank" rel="noopener noreferrer" class="yt-inline-yt-link" title="Watch directly on YouTube"><i class="fa-brands fa-youtube"></i></a>` : ''}
                    <button type="button" class="search-rec-play-chip"><i class="fa-solid fa-play"></i> Watch</button>
                </div>
            `;
        }

        input.addEventListener('input', () => {
            clearTimeout(debounceTimer);
            debounceTimer = setTimeout(runSearch, 180);
        });

        input.addEventListener('keydown', (e) => {
            if (e.key === 'Enter' && input.value.trim()) {
                e.preventDefault();
                window.location.href = ctx() + '/user/course-learning.jsp?q=' + encodeURIComponent(input.value.trim());
            }
        });

        document.addEventListener('click', (e) => {
            if (!e.target.closest('.header-search-wrapper')) {
                dropdown.classList.remove('active');
            }
        });
    }

    // =====================================================
    // DOUBT SUBMISSION -> REAL SERVER PERSISTENCE
    // =====================================================
    function initDoubtSubmission() {
        const btn = document.getElementById('btnSubmitDoubt');
        const textarea = document.getElementById('doubtTextarea');
        if (!btn || !textarea) return;

        btn.addEventListener('click', () => {
            const val = textarea.value.trim();
            if (!val) {
                textarea.focus();
                return;
            }
            const body = new URLSearchParams({
                action: 'submitDoubt',
                courseName: 'General Course',
                doubtText: val
            });
            fetch(ctx() + '/VideoServlet', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body: body.toString()
            })
            .then(r => r.json())
            .then(data => {
                if (data && data.ok) {
                    textarea.value = '';
                    if (window.CC_I18N) window.CC_I18N.showToast('Your doubt was sent to your instructor!');
                }
            })
            .catch(() => {});
        });
    }

    // =====================================================
    // MODALS
    // =====================================================
    window.openTheaterVideoModal = function (video) {
        const overlay = document.getElementById('videoModalOverlay');
        if (!overlay || !theaterPlayer) return;
        overlay.classList.add('active');
        theaterPlayer.loadVideo(video);
    };

    window.closeTheaterVideoModal = function () {
        const overlay = document.getElementById('videoModalOverlay');
        if (overlay) overlay.classList.remove('active');
        if (theaterPlayer) theaterPlayer.stop();
    };

    window.openSubmitModal = function (id, title, courseTitle) {
        const aId = document.getElementById('modalAssignmentId');
        const aTitle = document.getElementById('modalAssignmentTitle');
        const overlay = document.getElementById('submitModalOverlay');
        if (aId) aId.value = id;
        if (aTitle) aTitle.value = (courseTitle ? courseTitle + ' - ' : '') + title;
        if (overlay) overlay.classList.add('active');
    };

    window.closeSubmitModal = function () {
        const overlay = document.getElementById('submitModalOverlay');
        if (overlay) overlay.classList.remove('active');
    };

    window.joinSession = function (sessionTitle) {
        if (window.CC_I18N) {
            window.CC_I18N.showToast('Joining live classroom: ' + sessionTitle);
        }
    };

    function initModalClosers() {
        document.addEventListener('keydown', (e) => {
            if (e.key === 'Escape') {
                window.closeTheaterVideoModal();
                window.closeSubmitModal();
                if (window.CC_I18N) window.CC_I18N.closeSettingsModal();
            }
        });
        const vOverlay = document.getElementById('videoModalOverlay');
        if (vOverlay) {
            vOverlay.addEventListener('click', (e) => {
                if (e.target === vOverlay) window.closeTheaterVideoModal();
            });
        }
        const sOverlay = document.getElementById('submitModalOverlay');
        if (sOverlay) {
            sOverlay.addEventListener('click', (e) => {
                if (e.target === sOverlay) window.closeSubmitModal();
            });
        }
    }
})(window, document);
