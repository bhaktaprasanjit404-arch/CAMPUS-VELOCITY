<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String activePage = (String) request.getAttribute("activePage");
    if (activePage == null) activePage = "dashboard";

    String actDashboard = "dashboard".equals(activePage) ? "active" : "";
    String actCourses = "courses".equals(activePage) ? "active" : "";
    String actLearning = "learning".equals(activePage) ? "active" : "";
    String actResources = "resources".equals(activePage) ? "active" : "";
    String actAssignments = "assignments".equals(activePage) ? "active" : "";
    String actDoubts = "doubts".equals(activePage) ? "active" : "";
    String actProgress = "progress".equals(activePage) ? "active" : "";
    String actCertificates = "certificates".equals(activePage) ? "active" : "";
    String actSettings = "profile".equals(activePage) ? "active" : "";
%>

<div class="sidebar-backdrop" id="sidebarBackdrop"></div>

<aside class="student-sidebar" id="studentSidebar">
    <!-- Brand Logo -->
    <a href="${pageContext.request.contextPath}/user/dashboard.jsp" class="sidebar-brand-wrapper">
        <div class="sidebar-logo-icon">
            <svg viewBox="0 0 60 52" fill="none" xmlns="http://www.w3.org/2000/svg">
                <path d="M30 48 L10 37 L30 26 L50 37 Z" fill="#E11D48"/>
                <path d="M10 37 L30 48 L30 44 L10 33 Z" fill="#BE123C"/>
                <path d="M50 37 L30 48 L30 44 L50 33 Z" fill="#9F1239"/>
                <path d="M30 36 L10 25 L30 14 L50 25 Z" fill="#FF385C"/>
                <path d="M10 25 L30 36 L30 32 L10 21 Z" fill="#E11D48"/>
                <path d="M50 25 L30 36 L30 32 L50 21 Z" fill="#BE123C"/>
                <path d="M30 24 L10 13 L30 2 L50 13 Z" fill="#FF6B8B"/>
                <path d="M10 13 L30 24 L30 20 L10 9 Z" fill="#FF385C"/>
                <path d="M50 13 L30 24 L30 20 L50 9 Z" fill="#E11D48"/>
            </svg>
        </div>
        <span class="sidebar-brand-title" data-i18n="brand_top">CAPACITY</span>
        <span class="sidebar-brand-subtitle" data-i18n="brand_sub">CONNECT</span>
    </a>

    <!-- Navigation Menu matching Reference Image -->
    <nav class="sidebar-nav-list">
        <a href="${pageContext.request.contextPath}/user/dashboard.jsp" class="sidebar-nav-item <%= actDashboard %>">
            <i class="fa-solid fa-house"></i>
            <span data-i18n="nav_dashboard">Dashboard</span>
        </a>

        <a href="${pageContext.request.contextPath}/user/my-courses.jsp" class="sidebar-nav-item <%= actCourses %>">
            <i class="fa-regular fa-folder-open"></i>
            <span data-i18n="nav_my_courses">My Courses</span>
        </a>

        <a href="${pageContext.request.contextPath}/user/course-learning.jsp" class="sidebar-nav-item <%= actLearning %>">
            <i class="fa-regular fa-circle-play"></i>
            <span data-i18n="nav_learning_videos">Learning Videos</span>
        </a>

        <a href="${pageContext.request.contextPath}/user/my-resources.jsp" class="sidebar-nav-item <%= actResources %>">
            <i class="fa-regular fa-file-lines"></i>
            <span data-i18n="nav_resources">Resources</span>
        </a>

        <a href="${pageContext.request.contextPath}/user/assignments.jsp" class="sidebar-nav-item <%= actAssignments %>">
            <i class="fa-solid fa-list-check"></i>
            <span data-i18n="nav_assignments">Assignments</span>
        </a>

        <a href="${pageContext.request.contextPath}/user/doubts.jsp" class="sidebar-nav-item <%= actDoubts %>">
            <i class="fa-regular fa-comment-dots"></i>
            <span data-i18n="nav_doubt_forum">Doubt Forum</span>
        </a>

        <a href="${pageContext.request.contextPath}/user/progress.jsp" class="sidebar-nav-item <%= actProgress %>">
            <i class="fa-solid fa-chart-simple"></i>
            <span data-i18n="nav_my_progress">My Progress</span>
        </a>

        <a href="${pageContext.request.contextPath}/user/certificates.jsp" class="sidebar-nav-item <%= actCertificates %>">
            <i class="fa-solid fa-shield-halved"></i>
            <span data-i18n="nav_certificates">Certificates</span>
        </a>

        <button type="button" class="sidebar-nav-item <%= actSettings %>" style="background: none; border: none; width: 100%; text-align: left; cursor: pointer;" onclick="window.CC_I18N && window.CC_I18N.openSettingsModal()">
            <i class="fa-solid fa-gear"></i>
            <span data-i18n="nav_settings">Settings</span>
        </button>

        <a href="${pageContext.request.contextPath}/LogoutServlet" class="sidebar-nav-item">
            <i class="fa-solid fa-arrow-right-from-bracket"></i>
            <span data-i18n="nav_logout">Logout</span>
        </a>
    </nav>

    <!-- Bottom Sidebar Promo Card: Dream Big Learn More -->
    <div class="sidebar-promo-card">
        <div class="promo-illustration-box">
            <img src="${pageContext.request.contextPath}/images/dream-big-grad.png" alt="Graduation Cap">
        </div>
        <h4 data-i18n="promo_title">Dream Big</h4>
        <p data-i18n="promo_sub">Learn More</p>
        <a href="${pageContext.request.contextPath}/courses.jsp" class="btn-sidebar-explore" data-i18n="promo_btn">
            Explore Courses &rarr;
        </a>
    </div>
</aside>
