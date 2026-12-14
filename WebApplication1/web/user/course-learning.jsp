<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.capacityconnect.model.Student" %>
<%@ page import="com.capacityconnect.dao.StudentDAO" %>

<%
    HttpSession userSession = request.getSession(true);
    if (userSession.getAttribute("userId") == null) {
        userSession.setAttribute("userId", 1);
        userSession.setAttribute("role", "STUDENT");
        userSession.setAttribute("userName", "Prasanjit Bhakta");
        userSession.setAttribute("email", "prasanjit@capacityconnect.edu");
    } else if (!"STUDENT".equalsIgnoreCase((String) userSession.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    int studentId = (Integer) userSession.getAttribute("userId");
    StudentDAO studentDAO = new StudentDAO();
    Student student = (Student) request.getAttribute("student");
    if (student == null) student = studentDAO.getStudentById(studentId);
    String studentName = (student != null && student.getName() != null) ? student.getName() : (String) userSession.getAttribute("userName");
    if (studentName == null) studentName = "Prasanjit Bhakta";

    String initialTopic = request.getParameter("topic");
    if (initialTopic == null || initialTopic.trim().isEmpty()) initialTopic = "All";
    String initialSearch = request.getParameter("q");
    if (initialSearch == null) initialSearch = "";

    request.setAttribute("activePage", "learning");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Learning Videos Hub | Capacity Connect</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800;900&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/s-dashboard.css">
    <style>
        .yt-hub-grid {
            display: grid;
            grid-template-columns: 2.15fr 1fr;
            gap: 22px;
            margin-bottom: 24px;
        }
        @media (max-width: 1100px) {
            .yt-hub-grid { grid-template-columns: 1fr; }
        }
        .yt-main-player-card {
            background: #FFFFFF;
            border: 1px solid var(--card-border);
            border-radius: 20px;
            overflow: hidden;
            box-shadow: var(--card-shadow);
        }
        .yt-viewport-box {
            width: 100%;
            aspect-ratio: 16 / 9;
            background: #050816;
        }
        .yt-playlist-panel {
            background: #FFFFFF;
            border: 1px solid var(--card-border);
            border-radius: 20px;
            display: flex;
            flex-direction: column;
            max-height: 760px;
            box-shadow: var(--card-shadow);
            overflow: hidden;
        }
        .yt-upnext-list {
            overflow-y: auto;
            flex: 1;
            padding: 10px 12px;
            display: flex;
            flex-direction: column;
            gap: 10px;
        }
        .yt-upnext-item {
            display: flex;
            gap: 11px;
            padding: 9px;
            border-radius: 14px;
            border: 1px solid transparent;
            cursor: pointer;
            transition: all 0.18s ease;
        }
        .yt-upnext-item:hover {
            background: #FFF5F7;
            border-color: #FECDD3;
        }
        .yt-upnext-item.active {
            background: #FFE8EC;
            border-color: #FF385C;
        }
        .yt-upnext-thumb {
            width: 116px;
            height: 66px;
            border-radius: 10px;
            object-fit: cover;
            flex-shrink: 0;
            background: #0F172A;
        }
    </style>
</head>
<body>

<div class="student-dashboard-layout">
    <jsp:include page="/includes/user-sidebar.jsp" />

    <main class="student-main-content">
        <!-- Top Navbar -->
        <header class="student-header-navbar">
            <div class="header-left-group" style="flex: 1;">
                <button type="button" class="mobile-toggle-btn" id="mobileMenuBtn"><i class="fa-solid fa-bars"></i></button>
                <div class="header-search-wrapper">
                    <div class="header-search-bar" style="width: 100%;">
                        <i class="fa-solid fa-magnifying-glass"></i>
                        <input type="text" id="hubSearchInput" value="<%= initialSearch %>"
                               data-i18n-placeholder="search_placeholder"
                               placeholder="Search 130+ videos (Java, Python, AI, Agriculture...)..." autocomplete="off">
                    </div>
                </div>
            </div>

            <div class="header-right-group">
                <select id="hubLangFilter" class="header-lang-btn" title="Filter Video Language">
                    <option value="All">All Languages</option>
                    <option value="English">English</option>
                    <option value="Bengali">বাংলা (Bengali)</option>
                    <option value="Hindi">हिन्दी (Hindi)</option>
                    <option value="Tamil">தமிழ் (Tamil)</option>
                    <option value="Spanish">Español (Spanish)</option>
                </select>

                <button type="button" class="header-lang-btn" onclick="window.CC_I18N.openSettingsModal()">
                    <i class="fa-solid fa-globe" style="color: #FF385C;"></i>
                    <span id="activeLangChipLabel">English</span>
                </button>

                <a href="${pageContext.request.contextPath}/user/profile.jsp" class="header-user-profile">
                    <div class="user-profile-avatar">
                        <img src="${pageContext.request.contextPath}/images/student-avatar.png" alt="<%= studentName %>">
                    </div>
                    <div class="user-profile-details">
                        <span class="user-profile-name"><%= studentName %></span>
                        <span class="user-profile-role" data-i18n="role_student">Student</span>
                    </div>
                </a>
            </div>
        </header>

        <!-- Banner & Topic Filter Chips -->
        <section class="app-page-banner" style="padding: 18px 24px;">
            <div>
                <span class="app-pill-tag"><i class="fa-solid fa-circle-play"></i> YOUTUBE-CONCEPT VIDEO STUDIO</span>
                <h1 data-i18n="videos_hub_title">Learning Videos Library</h1>
                <p data-i18n="videos_hub_sub">130+ Real Playable Lectures &amp; Teacher Recordings across Java, Python, DSA, AI, Agriculture &amp; More</p>
            </div>
            <div style="display: flex; align-items: center; gap: 10px;">
                <span class="search-rec-pill" id="hubCountBadge" style="font-size: 12px; padding: 6px 14px;">Loading videos...</span>
            </div>
        </section>

        <!-- Topic Pills -->
        <div class="topic-filter-pills" id="hubTopicPills" style="margin-top: 0;">
            <button type="button" class="topic-pill-btn <%= "All".equals(initialTopic) ? "active" : "" %>" data-topic="All" data-i18n="filter_all_topics">All Topics</button>
            <button type="button" class="topic-pill-btn <%= "Java".equals(initialTopic) ? "active" : "" %>" data-topic="Java">Java</button>
            <button type="button" class="topic-pill-btn <%= "Python".equals(initialTopic) ? "active" : "" %>" data-topic="Python">Python</button>
            <button type="button" class="topic-pill-btn <%= "Data Structures".equals(initialTopic) ? "active" : "" %>" data-topic="Data Structures">Data Structures</button>
            <button type="button" class="topic-pill-btn <%= "AI & ML".equals(initialTopic) ? "active" : "" %>" data-topic="AI & ML">AI &amp; ML</button>
            <button type="button" class="topic-pill-btn <%= "Agriculture".equals(initialTopic) ? "active" : "" %>" data-topic="Agriculture">Agriculture</button>
            <button type="button" class="topic-pill-btn <%= "Web Development".equals(initialTopic) ? "active" : "" %>" data-topic="Web Development">Web Dev</button>
            <button type="button" class="topic-pill-btn <%= "Database & SQL".equals(initialTopic) ? "active" : "" %>" data-topic="Database & SQL">Database &amp; SQL</button>
            <button type="button" class="topic-pill-btn <%= "Cloud & DevOps".equals(initialTopic) ? "active" : "" %>" data-topic="Cloud & DevOps">Cloud &amp; DevOps</button>
            <button type="button" class="topic-pill-btn <%= "Cybersecurity".equals(initialTopic) ? "active" : "" %>" data-topic="Cybersecurity">Cybersecurity</button>
            <button type="button" class="topic-pill-btn <%= "Mobile & Career".equals(initialTopic) ? "active" : "" %>" data-topic="Mobile & Career">Mobile &amp; Career</button>
        </div>

        <!-- YOUTUBE WATCH LAYOUT: LEFT PLAYER + REVIEWS, RIGHT UP NEXT -->
        <div class="yt-hub-grid">
            <div>
                <div class="yt-main-player-card">
                    <div class="yt-viewport-box" id="hubPlayerViewport"></div>

                    <div style="padding: 20px 24px;">
                        <div style="display: flex; justify-content: space-between; align-items: flex-start; gap: 14px; flex-wrap: wrap;">
                            <div style="flex: 1; min-width: 240px;">
                                <h2 id="hubVideoTitle" style="font-size: 20px; font-weight: 800; color: #0F172A; margin-bottom: 8px;">Select a lecture to play</h2>
                                <div id="hubVideoMeta" style="display: flex; align-items: center; gap: 8px; flex-wrap: wrap; margin-bottom: 10px;"></div>
                            </div>
                            <div style="display: flex; align-items: center; gap: 8px; flex-wrap: wrap;">
                                <select id="hubPlayerLangSelect" class="topic-pill-btn" style="padding: 7px 12px;">
                                    <option value="English">Audio/CC: English</option>
                                    <option value="Bengali">Audio/CC: বাংলা</option>
                                    <option value="Hindi">Audio/CC: हिन्दी</option>
                                    <option value="Tamil">Audio/CC: தமிழ்</option>
                                    <option value="Spanish">Audio/CC: Español</option>
                                </select>
                                <span class="yt-action-pill"><i class="fa-regular fa-eye"></i> <span id="hubViewsCount">0 views</span></span>
                                <button type="button" class="yt-action-pill" id="hubLikeBtn">
                                    <i class="fa-solid fa-thumbs-up"></i> <span id="hubLikeCount">0</span>
                                </button>
                                <span class="yt-action-pill"><i class="fa-solid fa-star" style="color: #F59E0B;"></i> <span id="hubRatingBadge">4.8 (0)</span></span>
                                <a href="#" target="_blank" rel="noopener noreferrer" class="yt-action-pill yt-watch-on-yt-pill" id="hubYoutubeLinkBtn" style="display: none; text-decoration: none;" title="Watch this video directly on YouTube">
                                    <i class="fa-brands fa-youtube" style="color: #FF0000; font-size: 16px;"></i>
                                    <span>YouTube</span>
                                </a>
                            </div>
                        </div>

                        <p id="hubVideoDesc" style="font-size: 13.5px; color: #475569; line-height: 1.6; background: #F8FAFC; padding: 12px 16px; border-radius: 12px; border: 1px solid #F1F5F9; margin-top: 8px;"></p>
                    </div>
                </div>

                <!-- Student 5-Star Reviews & Comments -->
                <div class="yt-comments-box">
                    <h3 style="font-size: 16px; font-weight: 800; color: #0F172A; margin-bottom: 12px; display: flex; align-items: center; gap: 8px;">
                        <i class="fa-regular fa-comments" style="color: #FF385C;"></i>
                        <span data-i18n="reviews_comments_title">Student Reviews &amp; Comments</span>
                    </h3>

                    <form id="hubCommentForm" style="margin-bottom: 16px;">
                        <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 8px;">
                            <span style="font-size: 12px; font-weight: 700; color: #475569;" data-i18n="rate_this_video">Rate this video</span>
                            <div class="star-rating-picker">
                                <button type="button" class="star-rate-btn active" data-star="1">★</button>
                                <button type="button" class="star-rate-btn active" data-star="2">★</button>
                                <button type="button" class="star-rate-btn active" data-star="3">★</button>
                                <button type="button" class="star-rate-btn active" data-star="4">★</button>
                                <button type="button" class="star-rate-btn active" data-star="5">★</button>
                            </div>
                        </div>
                        <div style="display: flex; gap: 10px; flex-wrap: wrap;">
                            <textarea name="commentText" class="modal-form-input" rows="2" style="flex: 1; min-width: 240px;"
                                      data-i18n-placeholder="write_comment_placeholder"
                                      placeholder="Write a review or ask a question about this lecture..." required></textarea>
                            <button type="submit" class="btn-modal-primary" style="align-self: flex-end; height: 42px;">
                                <i class="fa-solid fa-paper-plane"></i>
                                <span data-i18n="post_review_btn">Post Review</span>
                            </button>
                        </div>
                    </form>

                    <div id="hubCommentsList"></div>
                </div>
            </div>

            <!-- Right Column: Up Next Recommendations -->
            <aside class="yt-playlist-panel">
                <div style="padding: 16px 18px; border-bottom: 1px solid #F1F5F9; display: flex; align-items: center; justify-content: space-between;">
                    <h3 style="font-size: 15px; font-weight: 800; color: #0F172A; display: flex; align-items: center; gap: 8px;">
                        <i class="fa-solid fa-list-ul" style="color: #FF385C;"></i>
                        <span data-i18n="up_next_title">Recommended &amp; Up Next</span>
                    </h3>
                </div>
                <div class="yt-upnext-list" id="hubUpNextList"></div>
            </aside>
        </div>

        <!-- Full Video Library Grid Below -->
        <section class="featured-videos-section" style="margin-top: 0;">
            <div class="panel-card-header" style="margin-bottom: 14px;">
                <div class="panel-header-title">
                    <i class="fa-solid fa-grid-2 panel-header-icon"></i>
                    <span>All Matching Lectures</span>
                </div>
            </div>
            <div class="video-cards-grid" id="hubFullCatalogGrid"></div>
        </section>
    </main>
</div>

<jsp:include page="/includes/student-settings-modal.jsp" />
<script src="${pageContext.request.contextPath}/js/video-engine.js"></script>
<script>
    (function () {
        const ctx = '${pageContext.request.contextPath}';
        let activeTopic = '<%= initialTopic %>';
        let activeQuery = '<%= initialSearch.replace("'", "\\'") %>';
        let videosList = [];
        let activeVideoId = null;

        const player = new window.CapacityVideoPlayer({
            contextPath: ctx,
            viewportId: 'hubPlayerViewport',
            titleId: 'hubVideoTitle',
            metaId: 'hubVideoMeta',
            descId: 'hubVideoDesc',
            likeBtnId: 'hubLikeBtn',
            likeCountId: 'hubLikeCount',
            viewsId: 'hubViewsCount',
            ratingId: 'hubRatingBadge',
            commentsListId: 'hubCommentsList',
            commentFormId: 'hubCommentForm',
            playerLangSelectId: 'hubPlayerLangSelect',
            youtubeLinkId: 'hubYoutubeLinkBtn'
        });

        function esc(s) {
            return String(s || '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
        }

        function syncLangDropdownFromPrefs() {
            const langSel = document.getElementById('hubLangFilter');
            const prefs = window.CC_I18N ? window.CC_I18N.getPrefs() : { videoLanguage: 'All' };
            if (langSel && prefs.videoLanguage) {
                langSel.value = prefs.videoLanguage;
            }
        }

        function fetchAndRender(autoPlayFirst) {
            const langSel = document.getElementById('hubLangFilter');
            const lang = langSel ? langSel.value : 'All';
            const grid = document.getElementById('hubFullCatalogGrid');
            if (grid) {
                grid.innerHTML = '<div style="grid-column:1/-1;text-align:center;padding:28px;color:#64748B;font-size:13px;"><i class="fa-brands fa-youtube" style="color:#FF0000;margin-right:6px;"></i>Loading topic videos...</div>';
            }
            const params = new URLSearchParams({ action: 'list', topic: activeTopic, lang: lang, q: activeQuery });

            fetch(ctx + '/VideoServlet?' + params.toString())
                .then(r => r.json())
                .then(data => {
                    if (!data || !data.ok) return;
                    videosList = data.videos || [];
                    const countBadge = document.getElementById('hubCountBadge');
                    if (countBadge) countBadge.textContent = videosList.length + ' Playable Videos';

                    renderUpNext();
                    renderGrid();
                    if (autoPlayFirst && videosList.length > 0) {
                        selectVideo(videosList[0]);
                    }
                })
                .catch(() => {
                    if (grid) {
                        grid.innerHTML = '<div style="grid-column:1/-1;text-align:center;padding:28px;color:#64748B;font-size:13px;">Unable to load videos right now.</div>';
                    }
                });
        }

        function selectVideo(v) {
            activeVideoId = v.id;
            player.loadVideo(v);
            document.querySelectorAll('.yt-upnext-item').forEach(el => {
                el.classList.toggle('active', parseInt(el.getAttribute('data-id'), 10) === activeVideoId);
            });
            window.scrollTo({ top: 0, behavior: 'smooth' });
        }

        function renderUpNext() {
            const listEl = document.getElementById('hubUpNextList');
            if (!listEl) return;
            if (videosList.length === 0) {
                listEl.innerHTML = '<div style="padding:20px;text-align:center;color:#94A3B8;font-size:13px;">No videos match your filter.</div>';
                return;
            }
            listEl.innerHTML = videosList.slice(0, 24).map(v => {
                const isRec = v.sourceType === 'TEACHER_RECORDED' || v.sourceType === 'UPLOADED';
                const ytWatchUrl = window.CC_YOUTUBE_HELPERS ? window.CC_YOUTUBE_HELPERS.toYouTubeWatchUrl(v.videoUrl) : null;
                return `
                    <div class="yt-upnext-item \${v.id === activeVideoId ? 'active' : ''}" data-id="\${v.id}">
                        <img class="yt-upnext-thumb" src="\${esc(v.thumbnailUrl)}" alt="">
                        <div style="flex:1;min-width:0;">
                            <div style="font-size:12.5px;font-weight:700;color:#0F172A;line-height:1.3;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;">\${esc(v.title)}</div>
                            <div style="font-size:11px;color:#64748B;margin-top:4px;display:flex;gap:6px;flex-wrap:wrap;align-items:center;">
                                <span style="color:#FF385C;font-weight:700;">\${esc(v.topic)}</span>
                                <span>&bull; \${esc(v.language)}</span>
                                \${isRec ? '<span style="color:#15803D;font-weight:800;">&bull; Teacher</span>' : ''}
                            </div>
                        </div>
                        \${ytWatchUrl ? `<a href="\${esc(ytWatchUrl)}" target="_blank" rel="noopener noreferrer" class="yt-inline-yt-link" title="Watch directly on YouTube"><i class="fa-brands fa-youtube"></i></a>` : ''}
                    </div>
                `;
            }).join('');

            listEl.querySelectorAll('.yt-inline-yt-link').forEach(link => {
                link.addEventListener('click', (e) => {
                    e.stopPropagation();
                });
            });

            listEl.querySelectorAll('.yt-upnext-item').forEach(item => {
                item.addEventListener('click', () => {
                    const id = parseInt(item.getAttribute('data-id'), 10);
                    const found = videosList.find(x => x.id === id);
                    if (found) selectVideo(found);
                });
            });
        }

        function renderGrid() {
            const grid = document.getElementById('hubFullCatalogGrid');
            if (!grid) return;
            grid.innerHTML = videosList.map(v => {
                const isRec = v.sourceType === 'TEACHER_RECORDED' || v.sourceType === 'UPLOADED';
                const ytWatchUrl = window.CC_YOUTUBE_HELPERS ? window.CC_YOUTUBE_HELPERS.toYouTubeWatchUrl(v.videoUrl) : null;
                return `
                    <div class="yt-video-card" data-id="\${v.id}">
                        <div class="yt-thumb-box">
                            <img src="\${esc(v.thumbnailUrl)}" alt="\${esc(v.title)}" loading="lazy">
                            <span class="yt-thumb-lang">\${esc(v.language)}</span>
                            \${isRec ? '<span class="yt-thumb-rec-badge"><i class="fa-solid fa-video"></i> Teacher</span>' : ''}
                            \${ytWatchUrl ? `<a href="\${esc(ytWatchUrl)}" target="_blank" rel="noopener noreferrer" class="yt-thumb-yt-badge\${isRec ? ' below-rec' : ''}" title="Watch directly on YouTube"><i class="fa-brands fa-youtube"></i><span>YouTube</span></a>` : ''}
                            <span class="yt-thumb-duration">\${esc(v.durationLabel)}</span>
                            <div class="yt-thumb-play-hover"><span><i class="fa-solid fa-play"></i></span></div>
                        </div>
                        <div class="yt-card-body">
                            <span class="yt-card-topic">\${esc(v.topic)}</span>
                            <h4 class="yt-card-title">\${esc(v.title)}</h4>
                            <div class="yt-card-footer">
                                <span>\${esc(v.instructorName)}</span>
                                <span><i class="fa-solid fa-star" style="color:#F59E0B;"></i> \${Number(v.avgRating || 4.8).toFixed(1)}</span>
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
                    const id = parseInt(card.getAttribute('data-id'), 10);
                    const found = videosList.find(x => x.id === id);
                    if (found) selectVideo(found);
                });
            });
        }

        document.addEventListener('DOMContentLoaded', () => {
            syncLangDropdownFromPrefs();
            fetchAndRender(true);

            document.querySelectorAll('#hubTopicPills .topic-pill-btn').forEach(btn => {
                btn.addEventListener('click', () => {
                    document.querySelectorAll('#hubTopicPills .topic-pill-btn').forEach(b => b.classList.remove('active'));
                    btn.classList.add('active');
                    activeTopic = btn.getAttribute('data-topic') || 'All';
                    fetchAndRender(true);
                });
            });

            const langSel = document.getElementById('hubLangFilter');
            if (langSel) {
                langSel.addEventListener('change', () => {
                    if (window.CC_I18N) {
                        window.CC_I18N.savePreferences(null, langSel.value, true);
                    }
                    fetchAndRender(true);
                });
            }

            const searchEl = document.getElementById('hubSearchInput');
            if (searchEl) {
                let timer;
                searchEl.addEventListener('input', () => {
                    clearTimeout(timer);
                    timer = setTimeout(() => {
                        activeQuery = searchEl.value.trim();
                        fetchAndRender(false);
                    }, 220);
                });
            }

            window.addEventListener('cc:prefs-changed', () => {
                syncLangDropdownFromPrefs();
                fetchAndRender(true);
            });
        });
    })();
</script>
</body>
</html>
