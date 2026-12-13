<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, com.capacityconnect.model.Student, com.capacityconnect.dao.StudentDAO" %>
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

    @SuppressWarnings("unchecked")
    List<Map<String, Object>> enrolledCourses = (List<Map<String, Object>>) request.getAttribute("enrolledCourses");
    if (enrolledCourses == null) enrolledCourses = studentDAO.getEnrolledCourses(studentId);

    request.setAttribute("activePage", "courses");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Courses | Capacity Connect</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800;900&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/s-dashboard.css">
</head>
<body>
<div class="student-dashboard-layout">
    <jsp:include page="/includes/user-sidebar.jsp" />

    <main class="student-main-content">
        <header class="student-header-navbar">
            <div class="header-left-group" style="flex:1;">
                <button type="button" class="mobile-toggle-btn" id="mobileMenuBtn"><i class="fa-solid fa-bars"></i></button>
                <div class="header-search-bar" style="max-width:440px;">
                    <i class="fa-solid fa-magnifying-glass"></i>
                    <input type="text" id="courseFilterInput" placeholder="Filter your enrolled courses..." autocomplete="off">
                </div>
            </div>
            <div class="header-right-group">
                <button type="button" class="header-lang-btn" onclick="window.CC_I18N.openSettingsModal()">
                    <i class="fa-solid fa-globe" style="color:#FF385C;"></i>
                    <span id="activeLangChipLabel">English</span>
                </button>
                <a href="${pageContext.request.contextPath}/user/profile.jsp" class="header-user-profile">
                    <div class="user-profile-avatar"><img src="${pageContext.request.contextPath}/images/student-avatar.png" alt=""></div>
                    <div class="user-profile-details">
                        <span class="user-profile-name"><%= studentName %></span>
                        <span class="user-profile-role" data-i18n="role_student">Student</span>
                    </div>
                </a>
            </div>
        </header>

        <section class="app-page-banner">
            <div>
                <span class="app-pill-tag"><i class="fa-solid fa-book-open"></i> <span data-i18n="nav_my_courses">My Courses</span></span>
                <h1 data-i18n="panel_your_courses">Your Courses</h1>
                <p>Track your syllabus completion, resume lectures, and master every module.</p>
            </div>
            <a href="${pageContext.request.contextPath}/courses.jsp" class="btn-hero-action" data-i18n="promo_btn">Explore Courses &rarr;</a>
        </section>

        <div class="video-cards-grid" id="coursesGrid">
            <% if (enrolledCourses != null && !enrolledCourses.isEmpty()) {
                for (Map<String, Object> c : enrolledCourses) {
                    String title = String.valueOf(c.get("title"));
                    String cat = String.valueOf(c.get("category"));
                    String level = String.valueOf(c.get("level"));
                    String dur = String.valueOf(c.get("duration"));
                    String teacherName = String.valueOf(c.get("teacherName"));
                    String thumb = c.get("thumbnail") != null ? String.valueOf(c.get("thumbnail")) : "images/course-java.jpg";
                    double prog = c.get("progress") instanceof Number ? ((Number) c.get("progress")).doubleValue() : 0.0;
                    int cid = (Integer) c.get("courseId");
            %>
                <div class="yt-video-card course-card-item" data-title="<%= title.toLowerCase() %>" style="cursor:default;">
                    <div class="yt-thumb-box">
                        <img src="${pageContext.request.contextPath}/<%= thumb %>" alt="<%= title %>">
                        <span class="yt-thumb-lang"><%= level %></span>
                        <span class="yt-thumb-duration"><%= dur %></span>
                    </div>
                    <div class="yt-card-body">
                        <span class="yt-card-topic"><%= cat %></span>
                        <h4 class="yt-card-title"><%= title %></h4>
                        <div style="font-size:12px;color:#64748B;margin-bottom:10px;">
                            <i class="fa-solid fa-chalkboard-user" style="color:#FF385C;margin-right:4px;"></i> <%= teacherName %>
                        </div>
                        <div class="course-mini-progress-group" style="margin-bottom:14px;">
                            <div class="course-mini-progress-label">
                                <span><span data-i18n="progress_label">Progress</span>: <%= Math.round(prog) %>%</span>
                            </div>
                            <div class="course-mini-progress-bar">
                                <div class="course-mini-progress-fill" style="width:<%= Math.round(prog) %>%;"></div>
                            </div>
                        </div>
                        <div style="display:flex;gap:8px;margin-top:auto;">
                            <a href="${pageContext.request.contextPath}/user/course-learning.jsp?topic=<%= java.net.URLEncoder.encode(cat, "UTF-8") %>" class="btn-watch-now" style="flex:1;justify-content:center;">
                                <i class="fa-solid fa-play"></i> <span data-i18n="watch_now">Watch Now</span>
                            </a>
                            <button type="button" class="topic-pill-btn" onclick="openCourseProgressModal(<%= cid %>, '<%= title.replace("'", "\\'") %>', <%= Math.round(prog) %>)" title="Update Progress">
                                <i class="fa-solid fa-sliders"></i>
                            </button>
                        </div>
                    </div>
                </div>
            <% } } else { %>
                <div class="app-panel-card" style="grid-column:1/-1;text-align:center;">
                    <h3>No Enrolled Courses Yet</h3>
                    <p style="color:#64748B;margin:8px 0 16px;">Browse the catalog to start learning Java, Python, AI, or Smart Agriculture.</p>
                    <a href="${pageContext.request.contextPath}/courses.jsp" class="btn-hero-action">Explore Courses &rarr;</a>
                </div>
            <% } %>
        </div>
    </main>
</div>

<!-- Progress Update Modal -->
<div class="modal-overlay" id="progressModalOverlay">
    <div class="modal-card-dialog">
        <div class="modal-card-header">
            <h3><i class="fa-solid fa-sliders" style="color:#FF385C;"></i> Update Course Progress</h3>
            <button type="button" class="btn-modal-close-icon" onclick="document.getElementById('progressModalOverlay').classList.remove('active')">&times;</button>
        </div>
        <form method="post" action="${pageContext.request.contextPath}/StudentServlet">
            <input type="hidden" name="action" value="updateProgress">
            <input type="hidden" name="redirectPage" value="courses">
            <input type="hidden" name="courseId" id="modalCourseId">
            <div class="modal-card-body">
                <div class="modal-form-group">
                    <label class="modal-form-label">Course</label>
                    <input type="text" class="modal-form-input" id="modalCourseTitle" readonly>
                </div>
                <div class="modal-form-group">
                    <label class="modal-form-label">Completion: <strong id="progressDisplayVal" style="color:#FF385C;">50</strong>%</label>
                    <input type="range" name="progress" id="progressRange" min="0" max="100" step="5" class="modal-form-input" style="padding:0;" oninput="document.getElementById('progressDisplayVal').innerText=this.value">
                </div>
            </div>
            <div class="modal-card-footer">
                <button type="button" class="btn-modal-secondary" onclick="document.getElementById('progressModalOverlay').classList.remove('active')">Cancel</button>
                <button type="submit" class="btn-modal-primary">Save Progress</button>
            </div>
        </form>
    </div>
</div>

<jsp:include page="/includes/student-settings-modal.jsp" />
<script>
    function openCourseProgressModal(id, title, prog) {
        document.getElementById('modalCourseId').value = id;
        document.getElementById('modalCourseTitle').value = title;
        document.getElementById('progressRange').value = prog;
        document.getElementById('progressDisplayVal').innerText = prog;
        document.getElementById('progressModalOverlay').classList.add('active');
    }
    document.getElementById('courseFilterInput')?.addEventListener('input', function () {
        const q = this.value.toLowerCase().trim();
        document.querySelectorAll('.course-card-item').forEach(c => {
            c.style.display = c.getAttribute('data-title').includes(q) ? 'flex' : 'none';
        });
    });
</script>
</body>
</html>
