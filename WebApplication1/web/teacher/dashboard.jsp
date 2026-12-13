<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.capacityconnect.model.Teacher" %>
<%
    Teacher teacher = (Teacher) request.getAttribute("teacher");
    if (teacher == null) {
        response.sendRedirect(request.getContextPath() + "/TeacherServlet?action=dashboard");
        return;
    }

    int courseCount = request.getAttribute("courseCount") != null ? (Integer) request.getAttribute("courseCount") : 0;
    int studentCount = request.getAttribute("studentCount") != null ? (Integer) request.getAttribute("studentCount") : 0;
    int assignmentCount = request.getAttribute("assignmentCount") != null ? (Integer) request.getAttribute("assignmentCount") : 0;
    String tName = (teacher.getName() != null && !teacher.getName().isEmpty()) ? teacher.getName() : ("Teacher #" + teacher.getId());
    String tInitial = tName.substring(0, 1).toUpperCase();

    request.setAttribute("tActivePage", "dashboard");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Teacher Dashboard | Capacity Connect</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/teacher.css">
</head>
<body>

<div class="teacher-layout">
    <jsp:include page="/includes/teacher-sidebar.jsp" />

    <main class="teacher-main">
        <header class="teacher-topbar">
            <div>
                <span class="topbar-label" data-i18n="teacher_portal">TEACHER PORTAL</span>
                <h1><span data-i18n="teacher_welcome">Welcome back,</span> <%= tName %> 👋</h1>
            </div>

            <div class="teacher-topbar-actions">
                <button type="button" class="teacher-lang-pill" onclick="window.CC_I18N.openSettingsModal()">
                    <i class="fa-solid fa-globe" style="color:#3157e8;"></i>
                    <span id="activeLangChipLabel">English</span>
                    <i class="fa-solid fa-gear" style="color:#64748B;"></i>
                </button>

                <a href="${pageContext.request.contextPath}/TeacherServlet?action=profile" class="teacher-profile-mini">
                    <div class="mini-avatar"><%= tInitial %></div>
                    <div>
                        <strong><%= tName %></strong>
                        <span data-i18n="role_teacher">Teacher</span>
                    </div>
                </a>
            </div>
        </header>

        <section class="teacher-hero">
            <div>
                <span class="hero-small" data-i18n="teacher_hero_tag">TEACHER OVERVIEW</span>
                <h2 data-i18n="teacher_hero_title">Inspire. Teach. <span>Transform.</span></h2>
                <p data-i18n="teacher_hero_desc">
                    Record real video lectures, manage courses, track student progress, and respond to student reviews from one workspace.
                </p>
                <div style="margin-top:18px;display:flex;gap:12px;flex-wrap:wrap;">
                    <a href="${pageContext.request.contextPath}/TeacherServlet?action=studio" class="studio-btn danger" style="text-decoration:none;">
                        <i class="fa-solid fa-video"></i>
                        <span data-i18n="t_record_video_title">Record &amp; Publish Lecture</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/TeacherServlet?action=reviews" class="studio-btn ghost" style="text-decoration:none;">
                        <i class="fa-solid fa-star" style="color:#F59E0B;"></i>
                        <span data-i18n="t_reviews_title">Video Reviews &amp; Comments</span>
                    </a>
                </div>
            </div>
            <div class="hero-symbol">
                <i class="fa-solid fa-chalkboard-user"></i>
            </div>
        </section>

        <section class="teacher-stats">
            <div class="teacher-stat-card">
                <div class="teacher-stat-icon blue"><i class="fa-solid fa-book-open"></i></div>
                <span data-i18n="t_stat_courses">MY COURSES</span>
                <strong><%= courseCount %></strong>
                <small>Active learning programs</small>
            </div>

            <div class="teacher-stat-card">
                <div class="teacher-stat-icon purple"><i class="fa-solid fa-user-graduate"></i></div>
                <span data-i18n="t_stat_students">STUDENTS</span>
                <strong><%= studentCount %></strong>
                <small>Learners connected</small>
            </div>

            <div class="teacher-stat-card">
                <div class="teacher-stat-icon orange"><i class="fa-solid fa-file-lines"></i></div>
                <span data-i18n="t_stat_assignments">ASSIGNMENTS</span>
                <strong><%= assignmentCount %></strong>
                <small>Learning activities</small>
            </div>

            <div class="teacher-stat-card">
                <div class="teacher-stat-icon green"><i class="fa-solid fa-video"></i></div>
                <span>VIDEO LIBRARY</span>
                <strong id="tPublishedCount">LIVE</strong>
                <small>Synced with Student Dashboard</small>
            </div>
        </section>

        <section class="teacher-section">
            <div class="section-title">
                <div>
                    <span>WORKSPACE</span>
                    <h2 data-i18n="t_quick_actions">Quick Actions</h2>
                </div>
            </div>

            <div class="teacher-action-grid">
                <a href="${pageContext.request.contextPath}/TeacherServlet?action=studio" class="teacher-action-card" style="border:2px solid #FECDD3;">
                    <i class="fa-solid fa-circle-dot" style="color:#E11D48;"></i>
                    <h3 data-i18n="t_record_video_title">Record &amp; Publish Lecture</h3>
                    <p data-i18n="t_record_video_desc">Record camera or screen video and publish directly to Student Dashboard.</p>
                    <b>Open Studio &rarr;</b>
                </a>

                <a href="${pageContext.request.contextPath}/TeacherServlet?action=reviews" class="teacher-action-card">
                    <i class="fa-solid fa-comments" style="color:#F59E0B;"></i>
                    <h3 data-i18n="t_reviews_title">Video Reviews &amp; Comments</h3>
                    <p data-i18n="t_reviews_desc">Read 5-star student ratings, feedback, and reply to questions.</p>
                    <b>View Reviews &rarr;</b>
                </a>

                <a href="${pageContext.request.contextPath}/TeacherServlet?action=courses" class="teacher-action-card">
                    <i class="fa-solid fa-book-open"></i>
                    <h3 data-i18n="t_nav_courses">My Courses</h3>
                    <p>View and manage your learning programs.</p>
                    <b>Open &rarr;</b>
                </a>

                <a href="${pageContext.request.contextPath}/TeacherServlet?action=students" class="teacher-action-card">
                    <i class="fa-solid fa-users"></i>
                    <h3 data-i18n="t_nav_students">Students</h3>
                    <p>View students enrolled in your courses.</p>
                    <b>View Students &rarr;</b>
                </a>
            </div>
        </section>

        <!-- Latest Student Video Reviews Preview -->
        <section class="teacher-section" style="margin-top:24px;">
            <div class="section-title" style="display:flex;justify-content:space-between;align-items:center;">
                <div>
                    <span>YOUTUBE-STYLE ANALYTICS</span>
                    <h2 data-i18n="reviews_heading">Student Video Reviews &amp; Comments</h2>
                </div>
                <a href="${pageContext.request.contextPath}/TeacherServlet?action=reviews" style="color:#3157e8;font-weight:700;text-decoration:none;">
                    Manage All Reviews &rarr;
                </a>
            </div>
            <div id="dashReviewsPreview"></div>
        </section>
    </main>
</div>

<jsp:include page="/includes/teacher-settings-modal.jsp" />
<script>
    (function () {
        const ctx = '${pageContext.request.contextPath}';
        fetch(ctx + '/VideoServlet?action=list')
            .then(r => r.json())
            .then(d => {
                if (d && d.ok) {
                    const el = document.getElementById('tPublishedCount');
                    if (el) el.textContent = d.total + '+';
                }
            }).catch(() => {});

        fetch(ctx + '/VideoServlet?action=teacherReviews&teacherId=<%= teacher.getId() %>')
            .then(r => r.json())
            .then(d => {
                const box = document.getElementById('dashReviewsPreview');
                if (!box || !d || !d.ok) return;
                const list = (d.reviews || []).slice(0, 4);
                if (list.length === 0) {
                    box.innerHTML = '<div class="review-item-card">No student reviews yet.</div>';
                    return;
                }
                box.innerHTML = list.map(r => {
                    const stars = '★'.repeat(r.rating || 5) + '☆'.repeat(5 - (r.rating || 5));
                    return `
                        <div class="review-item-card">
                            <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:8px;">
                                <div>
                                    <strong style="color:#111827;">\${r.userName}</strong>
                                    <span style="color:#F59E0B;margin-left:8px;">\${stars}</span>
                                </div>
                                <span style="font-size:12px;color:#3157e8;font-weight:700;">\${r.videoTitle || 'Lecture'} (\${r.videoLanguage || 'English'})</span>
                            </div>
                            <p style="font-size:13.5px;color:#334155;margin-top:8px;">\${r.commentText}</p>
                            \${r.teacherReply ? `<div style="margin-top:8px;padding:8px 12px;background:#F0FDF4;border-left:3px solid #10B981;border-radius:6px;font-size:12.5px;color:#065F46;"><strong>Your Reply:</strong> \${r.teacherReply}</div>` : ''}
                        </div>
                    `;
                }).join('');
            }).catch(() => {});
    })();
</script>
</body>
</html>
