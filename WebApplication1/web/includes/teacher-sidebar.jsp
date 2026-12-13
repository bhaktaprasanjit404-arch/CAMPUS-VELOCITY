<%@ page contentType="text/html;charset=UTF-8" %>
<%
    String tActive = (String) request.getAttribute("tActivePage");
    if (tActive == null) tActive = "dashboard";
%>
<aside class="teacher-sidebar">
    <div class="teacher-brand">
        <div class="teacher-brand-icon">
            <i class="fa-solid fa-layer-group"></i>
        </div>
        <div>
            <strong data-i18n="brand_top">CAPACITY</strong>
            <span data-i18n="brand_sub">CONNECT</span>
        </div>
    </div>

    <nav class="teacher-nav">
        <a href="${pageContext.request.contextPath}/TeacherServlet?action=dashboard"
           class="teacher-nav-link <%= "dashboard".equals(tActive) ? "active" : "" %>">
            <i class="fa-solid fa-house"></i>
            <span data-i18n="t_nav_dashboard">Dashboard</span>
        </a>

        <a href="${pageContext.request.contextPath}/TeacherServlet?action=studio"
           class="teacher-nav-link <%= "studio".equals(tActive) ? "active" : "" %>">
            <i class="fa-solid fa-video"></i>
            <span data-i18n="t_nav_studio">Video Studio</span>
        </a>

        <a href="${pageContext.request.contextPath}/TeacherServlet?action=reviews"
           class="teacher-nav-link <%= "reviews".equals(tActive) ? "active" : "" %>">
            <i class="fa-solid fa-star-half-stroke"></i>
            <span data-i18n="t_nav_reviews">Video Reviews</span>
        </a>

        <a href="${pageContext.request.contextPath}/TeacherServlet?action=courses"
           class="teacher-nav-link <%= "courses".equals(tActive) ? "active" : "" %>">
            <i class="fa-solid fa-book-open"></i>
            <span data-i18n="t_nav_courses">My Courses</span>
        </a>

        <a href="${pageContext.request.contextPath}/TeacherServlet?action=students"
           class="teacher-nav-link <%= "students".equals(tActive) ? "active" : "" %>">
            <i class="fa-solid fa-users"></i>
            <span data-i18n="t_nav_students">Students</span>
        </a>

        <a href="${pageContext.request.contextPath}/TeacherServlet?action=attendance"
           class="teacher-nav-link <%= "attendance".equals(tActive) ? "active" : "" %>">
            <i class="fa-solid fa-calendar-check"></i>
            <span data-i18n="t_nav_attendance">Attendance</span>
        </a>

        <a href="${pageContext.request.contextPath}/TeacherServlet?action=progress"
           class="teacher-nav-link <%= "progress".equals(tActive) ? "active" : "" %>">
            <i class="fa-solid fa-chart-line"></i>
            <span data-i18n="t_nav_progress">Student Progress</span>
        </a>

        <a href="${pageContext.request.contextPath}/TeacherServlet?action=performance"
           class="teacher-nav-link <%= "performance".equals(tActive) ? "active" : "" %>">
            <i class="fa-solid fa-ranking-star"></i>
            <span data-i18n="t_nav_performance">Performance</span>
        </a>

        <a href="${pageContext.request.contextPath}/TeacherServlet?action=notifications"
           class="teacher-nav-link <%= "notifications".equals(tActive) ? "active" : "" %>">
            <i class="fa-solid fa-bell"></i>
            <span data-i18n="t_nav_notifications">Notifications</span>
        </a>

        <a href="${pageContext.request.contextPath}/TeacherServlet?action=profile"
           class="teacher-nav-link <%= "profile".equals(tActive) ? "active" : "" %>">
            <i class="fa-solid fa-user-circle"></i>
            <span data-i18n="t_nav_profile">Profile</span>
        </a>

        <button type="button" class="teacher-nav-link" style="background:none;border:none;width:100%;text-align:left;cursor:pointer;" onclick="window.CC_I18N && window.CC_I18N.openSettingsModal()">
            <i class="fa-solid fa-gear"></i>
            <span data-i18n="t_nav_settings">Settings</span>
        </button>
    </nav>

    <div class="sidebar-bottom">
        <a href="${pageContext.request.contextPath}/LogoutServlet" class="logout-link">
            <i class="fa-solid fa-right-from-bracket"></i>
            <span data-i18n="nav_logout">Logout</span>
        </a>
    </div>
</aside>
