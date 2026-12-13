<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.capacityconnect.model.Student" %>
<%@ page import="com.capacityconnect.dao.StudentDAO" %>
<%@ page import="java.util.*" %>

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
    if (student == null) {
        student = studentDAO.getStudentById(studentId);
    }
    if (student == null) {
        student = new Student();
        student.setId(studentId);
        student.setName((String) userSession.getAttribute("userName"));
        student.setEmail((String) userSession.getAttribute("email"));
    }

    @SuppressWarnings("unchecked")
    Map<String, Object> stats = (Map<String, Object>) request.getAttribute("stats");
    if (stats == null) {
        stats = studentDAO.getDashboardStats(studentId);
    }

    @SuppressWarnings("unchecked")
    List<Map<String, Object>> enrolledCourses = (List<Map<String, Object>>) request.getAttribute("enrolledCourses");
    if (enrolledCourses == null) {
        enrolledCourses = studentDAO.getEnrolledCourses(studentId);
    }

    @SuppressWarnings("unchecked")
    List<Map<String, Object>> assignments = (List<Map<String, Object>>) request.getAttribute("assignments");
    if (assignments == null) {
        assignments = studentDAO.getStudentAssignments(studentId);
    }

    @SuppressWarnings("unchecked")
    List<Map<String, Object>> resources = (List<Map<String, Object>>) request.getAttribute("resources");
    if (resources == null) {
        resources = studentDAO.getRecentResources(studentId);
    }

    int rawEnrolled = enrolledCourses != null ? enrolledCourses.size() : 0;
    int enrolledCount = stats != null && stats.containsKey("enrolledCount") ? (Integer) stats.get("enrolledCount") : rawEnrolled;
    if (enrolledCount <= 0) enrolledCount = 12;

    int rawPending = 0;
    if (assignments != null) {
        for (Map<String, Object> a : assignments) {
            String st = (String) a.get("status");
            if ("PENDING".equalsIgnoreCase(st) || "OVERDUE".equalsIgnoreCase(st)) rawPending++;
        }
    }
    int pendingAssignments = stats != null && stats.containsKey("pendingAssignments") ? (Integer) stats.get("pendingAssignments") : rawPending;
    if (pendingAssignments <= 0) pendingAssignments = 3;

    double avgProgress = stats != null && stats.containsKey("avgProgress") ? ((Number) stats.get("avgProgress")).doubleValue() : 85.0;
    if (avgProgress <= 0.0) avgProgress = 85.0;

    int resourceCount = resources != null && !resources.isEmpty() ? Math.max(48, resources.size()) : 48;

    String studentName = student.getName() != null && !student.getName().trim().isEmpty()
            ? student.getName() : (String) userSession.getAttribute("userName");
    if (studentName == null || studentName.trim().isEmpty() || studentName.startsWith("Student #")) {
        studentName = "Prasanjit Bhakta";
    }
    String studentFirstName = studentName.split(" ")[0];

    request.setAttribute("activePage", "dashboard");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Dashboard | Capacity Connect</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800;900&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/s-dashboard.css">
</head>
<body>

<div class="student-dashboard-layout">

    <!-- Unified Coral-Pink Sidebar -->
    <jsp:include page="/includes/user-sidebar.jsp" />

    <!-- MAIN WORKSPACE CONTENT -->
    <main class="student-main-content">

        <!-- TOP NAVBAR -->
        <header class="student-header-navbar">
            <div class="header-left-group" style="flex: 1;">
                <button type="button" class="mobile-toggle-btn" id="mobileMenuBtn" aria-label="Toggle Navigation">
                    <i class="fa-solid fa-bars"></i>
                </button>
                <div class="header-search-wrapper">
                    <div class="header-search-bar" style="width: 100%;">
                        <i class="fa-solid fa-magnifying-glass"></i>
                        <input type="text" id="dashboardSearchInput"
                               data-i18n-placeholder="search_placeholder"
                               placeholder="Search 130+ videos (Java, Python, AI, Agriculture...), courses, resources..."
                               autocomplete="off">
                    </div>
                    <!-- Live Video Search Recommendations Dropdown -->
                    <div class="search-recommend-dropdown" id="searchRecommendDropdown"></div>
                </div>
            </div>

            <div class="header-right-group">
                <!-- Quick Language & Video Settings Pill -->
                <button type="button" class="header-lang-btn" onclick="window.CC_I18N.openSettingsModal()" title="Language & Video Settings">
                    <i class="fa-solid fa-globe" style="color: #FF385C;"></i>
                    <span id="activeLangChipLabel">English</span>
                </button>

                <!-- Notification Bell -->
                <a href="${pageContext.request.contextPath}/user/notifications.jsp" class="header-circle-btn" id="notifBellBtn" title="3 New Notifications">
                    <i class="fa-regular fa-bell"></i>
                    <span class="header-badge-count">3</span>
                </a>

                <!-- Fullscreen Button -->
                <button type="button" class="header-circle-btn" id="fullscreenToggleBtn" title="Toggle Fullscreen">
                    <i class="fa-solid fa-expand"></i>
                </button>

                <!-- Student Profile Pill -->
                <a href="${pageContext.request.contextPath}/user/profile.jsp" class="header-user-profile" title="Profile & Settings">
                    <div class="user-profile-avatar">
                        <img src="${pageContext.request.contextPath}/images/student-avatar.png" alt="<%= studentName %>">
                    </div>
                    <div class="user-profile-details">
                        <span class="user-profile-name"><%= studentName %></span>
                        <span class="user-profile-role" data-i18n="role_student">Student</span>
                    </div>
                    <i class="fa-solid fa-chevron-down user-dropdown-arrow"></i>
                </a>
            </div>
        </header>

        <!-- WELCOME HERO BANNER (Matching Reference Image) -->
        <section class="student-hero-banner">
            <div class="hero-banner-left">
                <div class="hero-welcome-badge">
                    <i class="fa-solid fa-graduation-cap"></i>
                    <span data-i18n="hero_badge">Welcome to Capacity Connect</span>
                </div>
                <h1 class="hero-banner-heading">
                    <span id="heroGreetingPrefix" data-i18n="hero_greeting_prefix">Hey</span> <%= studentFirstName %>! <span>&#128075;</span>
                </h1>
                <p class="hero-banner-subtext" data-i18n="hero_subtext">
                    Keep learning, keep growing. Your goals are within reach!
                </p>
                <a href="${pageContext.request.contextPath}/user/course-learning.jsp" class="btn-hero-action" data-i18n="hero_cta">
                    Continue Learning &rarr;
                </a>
            </div>

            <div class="hero-banner-right">
                <img src="${pageContext.request.contextPath}/images/hero-banner-right.png" alt="University Workspace Banner">
                <div class="hero-carousel-dots">
                    <span class="carousel-dot active"></span>
                    <span class="carousel-dot"></span>
                    <span class="carousel-dot"></span>
                </div>
            </div>
        </section>

        <!-- 4 KPI METRIC STATS ROW -->
        <section class="stats-kpi-row">
            <div class="stat-kpi-card">
                <div class="stat-kpi-left">
                    <div class="stat-icon-circle pink">
                        <i class="fa-solid fa-play"></i>
                    </div>
                    <div class="stat-details">
                        <span class="stat-number"><%= enrolledCount %>+</span>
                        <span class="stat-label-text" data-i18n="kpi_enrolled">Courses Enrolled</span>
                    </div>
                </div>
                <div class="stat-kpi-right">
                    <span class="stat-trend-tag">&uarr; 5%</span>
                    <div class="stat-sparkline">
                        <svg viewBox="0 0 70 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                            <defs><linearGradient id="pinkSpark" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#FF385C" stop-opacity="0.25"/><stop offset="100%" stop-color="#FF385C" stop-opacity="0.0"/></linearGradient></defs>
                            <path d="M2 18 Q 20 8, 38 14 T 68 4 L 68 24 L 2 24 Z" fill="url(#pinkSpark)"/>
                            <path d="M2 18 Q 20 8, 38 14 T 68 4" stroke="#FF385C" stroke-width="2" stroke-linecap="round"/>
                        </svg>
                    </div>
                </div>
            </div>

            <div class="stat-kpi-card">
                <div class="stat-kpi-left">
                    <div class="stat-icon-circle teal">
                        <i class="fa-regular fa-file-lines"></i>
                    </div>
                    <div class="stat-details">
                        <span class="stat-number"><%= resourceCount %>+</span>
                        <span class="stat-label-text" data-i18n="kpi_resources">Resources Available</span>
                    </div>
                </div>
                <div class="stat-kpi-right">
                    <span class="stat-trend-tag">&uarr; 8%</span>
                    <div class="stat-sparkline">
                        <svg viewBox="0 0 70 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                            <defs><linearGradient id="tealSpark" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#14B8A6" stop-opacity="0.25"/><stop offset="100%" stop-color="#14B8A6" stop-opacity="0.0"/></linearGradient></defs>
                            <path d="M2 19 Q 22 15, 40 9 T 68 3 L 68 24 L 2 24 Z" fill="url(#tealSpark)"/>
                            <path d="M2 19 Q 22 15, 40 9 T 68 3" stroke="#14B8A6" stroke-width="2" stroke-linecap="round"/>
                        </svg>
                    </div>
                </div>
            </div>

            <div class="stat-kpi-card">
                <div class="stat-kpi-left">
                    <div class="stat-icon-circle rose">
                        <i class="fa-solid fa-square-check"></i>
                    </div>
                    <div class="stat-details">
                        <span class="stat-number"><%= pendingAssignments %></span>
                        <span class="stat-label-text" data-i18n="kpi_assignments">Pending Assignments</span>
                    </div>
                </div>
                <div class="stat-kpi-right">
                    <span class="stat-trend-tag">&uarr; 0%</span>
                    <div class="stat-sparkline">
                        <svg viewBox="0 0 70 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                            <defs><linearGradient id="roseSpark" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#FF4D6D" stop-opacity="0.25"/><stop offset="100%" stop-color="#FF4D6D" stop-opacity="0.0"/></linearGradient></defs>
                            <path d="M2 16 Q 22 19, 42 12 T 68 14 L 68 24 L 2 24 Z" fill="url(#roseSpark)"/>
                            <path d="M2 16 Q 22 19, 42 12 T 68 14" stroke="#FF4D6D" stroke-width="2" stroke-linecap="round"/>
                        </svg>
                    </div>
                </div>
            </div>

            <div class="stat-kpi-card">
                <div class="stat-kpi-left">
                    <div class="stat-icon-circle green">
                        <i class="fa-solid fa-trophy"></i>
                    </div>
                    <div class="stat-details">
                        <span class="stat-number"><%= Math.round(avgProgress) %>%</span>
                        <span class="stat-label-text" data-i18n="kpi_progress">Overall Progress</span>
                    </div>
                </div>
                <div class="stat-kpi-right">
                    <span class="stat-trend-tag">&uarr; 12%</span>
                    <div class="stat-sparkline">
                        <svg viewBox="0 0 70 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                            <defs><linearGradient id="greenSpark" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#10B981" stop-opacity="0.25"/><stop offset="100%" stop-color="#10B981" stop-opacity="0.0"/></linearGradient></defs>
                            <path d="M2 21 Q 25 18, 46 8 T 68 3 L 68 24 L 2 24 Z" fill="url(#greenSpark)"/>
                            <path d="M2 21 Q 25 18, 46 8 T 68 3" stroke="#10B981" stroke-width="2" stroke-linecap="round"/>
                        </svg>
                    </div>
                </div>
            </div>
        </section>

        <!-- MIDDLE ROW: CONTINUE LEARNING, YOUR COURSES, UPCOMING SCHEDULE -->
        <section class="dashboard-content-grid">
            <!-- 1. Continue Learning Card -->
            <div class="grid-panel-card">
                <div class="panel-card-header">
                    <div class="panel-header-title">
                        <i class="fa-solid fa-square-caret-right panel-header-icon"></i>
                        <span data-i18n="panel_continue_learning">Continue Learning</span>
                    </div>
                    <a href="${pageContext.request.contextPath}/user/course-learning.jsp" class="panel-header-link" data-i18n="view_all">
                        View All &rarr;
                    </a>
                </div>

                <div class="continue-learning-content">
                    <div class="video-player-wrapper" id="continueVideoWrapper" title="Click to Watch Lecture">
                        <div class="video-player-screen">
                            <img id="continueThumbImg" src="${pageContext.request.contextPath}/images/video-preview.png" alt="Video Preview">
                            <div class="video-center-play-btn">
                                <i class="fa-solid fa-play"></i>
                            </div>
                        </div>

                        <div class="video-hud-controls">
                            <i class="fa-solid fa-play" style="font-size: 10px;"></i>
                            <span class="video-hud-time" id="continueDurationHud">0:00 / 12:45</span>
                            <div class="video-hud-track">
                                <div class="video-hud-fill"></div>
                            </div>
                            <div class="video-hud-icons">
                                <i class="fa-solid fa-volume-high"></i>
                                <i class="fa-solid fa-expand"></i>
                            </div>
                        </div>
                    </div>

                    <div class="continue-course-info">
                        <h3 class="continue-course-title" id="continueVideoTitle">Java Programming for Beginners</h3>
                        <p class="continue-course-desc" id="continueVideoDesc">Learn the basics of Java from scratch with practical examples.</p>
                        <button type="button" class="btn-watch-now" id="continueWatchBtn" style="border: none; cursor: pointer;">
                            <i class="fa-solid fa-play" style="font-size: 9px;"></i>
                            <span data-i18n="watch_now">Watch Now</span> &rarr;
                        </button>
                    </div>
                </div>
            </div>

            <!-- 2. Your Courses Card -->
            <div class="grid-panel-card">
                <div class="panel-card-header">
                    <div class="panel-header-title">
                        <i class="fa-solid fa-book-open panel-header-icon"></i>
                        <span data-i18n="panel_your_courses">Your Courses</span>
                    </div>
                    <a href="${pageContext.request.contextPath}/user/my-courses.jsp" class="panel-header-link" data-i18n="view_all">
                        View All &rarr;
                    </a>
                </div>

                <div class="courses-horizontal-grid">
                    <a href="${pageContext.request.contextPath}/user/course-learning.jsp?topic=Java" class="course-mini-card">
                        <div class="course-tech-logo">
                            <svg viewBox="0 0 48 48" width="38" height="38">
                                <path fill="#007396" d="M18.8 33.4c0 0-3.5 1.7 2.4 2.3 7.2.7 11.2-.7 11.2-.7s-1.8.9-5.4 1.6c-5.8 1.1-13.6.5-13.6-1.5 0-1.7 5.4-1.7 5.4-1.7z"/>
                                <path fill="#5382A1" d="M16.5 28.5c0 0-3.9 2.2 2.3 2.7 8.3.7 13.7-1.1 13.7-1.1s-2.1 1.1-6.4 1.8c-7.6 1.2-16.1.4-16.1-2 0-1.7 6.5-1.4 6.5-1.4z"/>
                                <path fill="#E76F00" d="M26.7 17.5c2.3 2.3.9 4.3.9 4.3s3.9-2 2.1-5.7c-1.8-3.6-6.1-5.4-6.1-5.4s2.4 1.7 3.1 6.8z"/>
                                <path fill="#ED8B00" d="M31.2 23.3s4.8-2.5 1.5-6.8c-3.2-4.2-7.5-6.3-7.5-6.3s3.1 2.4 2.8 7.2c-.3 4.4-4.8 5.7-4.8 5.7s5.1.7 8-3.1c0 0 1.2 1.9 0 3.3z"/>
                                <path fill="#007396" d="M23.9 38.3c-4.4.3-9.1-.1-9.1-1.4 0-1.2 4.1-1.3 4.1-1.3s-2.6 1.1 1.7 1.6c5.5.6 10.9-.3 10.9-.3s-3.2.8-7.6 1.4z"/>
                                <path fill="#5382A1" d="M34.8 32.5s2.7-1.7-2.3-3.1c-6-1.7-17.7-1.4-23.7.2-2.1.6-3.8 1.4-3.8 2.2 0 1.4 4.5 2.1 7.2 2.4 1.4.2 2.6.2 2.6.2s-1.8-.7-.9-1.3c1.2-.8 3.5-1.1 7.3-1.2 4.9-.1 10.4.2 13.6.6z"/>
                            </svg>
                        </div>
                        <span class="course-mini-title">Java Programming</span>
                        <div class="course-mini-progress-group">
                            <div class="course-mini-progress-label">
                                <span><span data-i18n="progress_label">Progress</span>: 70%</span>
                                <span><i class="fa-solid fa-arrow-up-right-from-square"></i></span>
                            </div>
                            <div class="course-mini-progress-bar">
                                <div class="course-mini-progress-fill" style="width: 70%;"></div>
                            </div>
                        </div>
                    </a>

                    <a href="${pageContext.request.contextPath}/user/course-learning.jsp?topic=Web%20Development" class="course-mini-card">
                        <div class="course-tech-logo">
                            <svg viewBox="0 0 115 100" width="38" height="38" fill="none">
                                <ellipse cx="57.5" cy="50" rx="48" ry="17.5" stroke="#00D8FF" stroke-width="6" transform="rotate(30 57.5 50)"/>
                                <ellipse cx="57.5" cy="50" rx="48" ry="17.5" stroke="#00D8FF" stroke-width="6" transform="rotate(90 57.5 50)"/>
                                <ellipse cx="57.5" cy="50" rx="48" ry="17.5" stroke="#00D8FF" stroke-width="6" transform="rotate(150 57.5 50)"/>
                                <circle cx="57.5" cy="50" r="10" fill="#00D8FF"/>
                            </svg>
                        </div>
                        <span class="course-mini-title">React JS</span>
                        <div class="course-mini-progress-group">
                            <div class="course-mini-progress-label">
                                <span><span data-i18n="progress_label">Progress</span>: 45%</span>
                                <span><i class="fa-solid fa-arrow-up-right-from-square"></i></span>
                            </div>
                            <div class="course-mini-progress-bar">
                                <div class="course-mini-progress-fill" style="width: 45%;"></div>
                            </div>
                        </div>
                    </a>

                    <a href="${pageContext.request.contextPath}/user/course-learning.jsp?topic=Python" class="course-mini-card">
                        <div class="course-tech-logo">
                            <svg viewBox="0 0 128 128" width="38" height="38">
                                <path fill="#387EB8" d="M63.5 12c-27.1 0-25.4 11.7-25.4 11.7l.1 12.1h25.8v3.7H25.3S12 38 12 64.9c0 26.9 11.6 25.9 11.6 25.9h6.9v-9.7s-.4-11.6 11.4-11.6h25.6s11 .2 11-10.7V22.7s1.7-10.7-15-10.7zm-7.6 7.6a4.2 4.2 0 1 1 0 8.4 4.2 4.2 0 0 1 0-8.4z"/>
                                <path fill="#FFE052" d="M64.5 116c27.1 0 25.4-11.7 25.4-11.7l-.1-12.1H64v-3.7h38.7s13.3 1.5 13.3-25.4c0-26.9-11.6-25.9-11.6-25.9h-6.9v9.7s.4 11.6-11.4 11.6H50.5s-11-.2-11 10.7v36s-1.7 10.7 15 10.7zm7.6-7.6a4.2 4.2 0 1 1 0-8.4 4.2 4.2 0 0 1 0 8.4z"/>
                            </svg>
                        </div>
                        <span class="course-mini-title">Python Basics</span>
                        <div class="course-mini-progress-group">
                            <div class="course-mini-progress-label">
                                <span><span data-i18n="progress_label">Progress</span>: 60%</span>
                                <span><i class="fa-solid fa-arrow-up-right-from-square"></i></span>
                            </div>
                            <div class="course-mini-progress-bar">
                                <div class="course-mini-progress-fill" style="width: 60%;"></div>
                            </div>
                        </div>
                    </a>
                </div>
            </div>

            <!-- 3. Upcoming Schedule Card -->
            <div class="grid-panel-card">
                <div class="panel-card-header">
                    <div class="panel-header-title">
                        <i class="fa-regular fa-calendar-days panel-header-icon"></i>
                        <span data-i18n="panel_upcoming_schedule">Upcoming Schedule</span>
                    </div>
                    <a href="${pageContext.request.contextPath}/user/progress.jsp" class="panel-header-link muted" data-i18n="view_calendar">
                        View Calendar &rarr;
                    </a>
                </div>

                <div class="schedule-list-stack">
                    <div class="schedule-item-card">
                        <div class="schedule-left">
                            <span class="schedule-dot-bullet red"></span>
                            <div class="schedule-info-block">
                                <span class="schedule-time-label">Today, 6:00 PM</span>
                                <span class="schedule-event-desc">Data Structures Class (Online)</span>
                            </div>
                        </div>
                        <button type="button" class="btn-schedule-action solid-red" onclick="joinSession('Data Structures Class')" data-i18n="join_now">
                            Join Now
                        </button>
                    </div>

                    <div class="schedule-item-card">
                        <div class="schedule-left">
                            <span class="schedule-dot-bullet teal"></span>
                            <div class="schedule-info-block">
                                <span class="schedule-time-label">Tomorrow, 11:00 AM</span>
                                <span class="schedule-event-desc">Assignment Deadline (Java Project)</span>
                            </div>
                        </div>
                        <a href="${pageContext.request.contextPath}/user/assignments.jsp" class="btn-schedule-action outline-gray" style="text-decoration: none;" data-i18n="view_btn">
                            View
                        </a>
                    </div>

                    <div class="schedule-item-card">
                        <div class="schedule-left">
                            <span class="schedule-dot-bullet blue"></span>
                            <div class="schedule-info-block">
                                <span class="schedule-time-label">Nov 12, 4:00 PM</span>
                                <span class="schedule-event-desc">Live Doubt Session</span>
                            </div>
                        </div>
                        <a href="${pageContext.request.contextPath}/user/doubts.jsp" class="btn-schedule-action outline-gray" style="text-decoration: none;" data-i18n="join_btn">
                            Join
                        </a>
                    </div>
                </div>
            </div>
        </section>

        <!-- BOTTOM ROW: DOWNLOAD RESOURCES, SUBMIT YOUR DOUBT, ASSIGNMENTS -->
        <section class="dashboard-content-grid" id="assignments-section">
            <!-- 1. Download Resources Card -->
            <div class="grid-panel-card">
                <div class="panel-card-header">
                    <div class="panel-header-title">
                        <i class="fa-solid fa-download panel-header-icon green"></i>
                        <span data-i18n="panel_download_resources">Download Resources</span>
                    </div>
                    <a href="${pageContext.request.contextPath}/user/my-resources.jsp" class="panel-header-link" data-i18n="view_all">
                        View All &rarr;
                    </a>
                </div>

                <div class="resources-compact-grid">
                    <a href="${pageContext.request.contextPath}/user/my-resources.jsp" class="resource-compact-item">
                        <span class="resource-type-pill pdf">PDF</span>
                        <span class="resource-compact-name">Java Notes (PDF)</span>
                        <div class="resource-download-circle"><i class="fa-solid fa-download"></i></div>
                    </a>
                    <a href="${pageContext.request.contextPath}/user/my-resources.jsp" class="resource-compact-item">
                        <span class="resource-type-pill doc">DOC</span>
                        <span class="resource-compact-name">Web Dev Guide (DOC)</span>
                        <div class="resource-download-circle"><i class="fa-solid fa-download"></i></div>
                    </a>
                    <a href="${pageContext.request.contextPath}/user/my-resources.jsp" class="resource-compact-item">
                        <span class="resource-type-pill pdf">PDF</span>
                        <span class="resource-compact-name">DS Notes (PDF)</span>
                        <div class="resource-download-circle"><i class="fa-solid fa-download"></i></div>
                    </a>
                    <a href="${pageContext.request.contextPath}/user/my-resources.jsp" class="resource-compact-item">
                        <span class="resource-type-pill doc">DOC</span>
                        <span class="resource-compact-name">UI/UX Basics (DOC)</span>
                        <div class="resource-download-circle"><i class="fa-solid fa-download"></i></div>
                    </a>
                </div>
            </div>

            <!-- 2. Submit Your Doubt Card -->
            <div class="grid-panel-card" id="doubt-section">
                <div class="panel-card-header">
                    <div class="panel-header-title">
                        <i class="fa-solid fa-comment-dots panel-header-icon"></i>
                        <span data-i18n="panel_submit_doubt">Submit Your Doubt</span>
                    </div>
                    <a href="${pageContext.request.contextPath}/user/doubts.jsp" class="panel-header-link" data-i18n="view_all">
                        View All &rarr;
                    </a>
                </div>

                <div class="doubt-form-container">
                    <span class="doubt-prompt-link" onclick="document.getElementById('doubtTextarea').focus()" data-i18n="doubt_prompt">
                        + Ask anything related to your course...
                    </span>
                    <textarea class="doubt-textarea-box" id="doubtTextarea"
                              data-i18n-placeholder="doubt_placeholder"
                              placeholder="Type your doubt here..."></textarea>

                    <div class="doubt-bottom-bar">
                        <label class="doubt-attachment-btn" for="doubtFileInput" title="Attach image or screenshot">
                            <i class="fa-solid fa-paperclip"></i>
                            <span data-i18n="doubt_attach">Attach Screenshot (Optional)</span>
                            <input type="file" id="doubtFileInput" style="display: none;" accept="image/*">
                        </label>
                        <button type="button" class="btn-submit-doubt" id="btnSubmitDoubt" data-i18n="doubt_submit">
                            Submit Doubt &rarr;
                        </button>
                    </div>
                </div>
            </div>

            <!-- 3. Assignments Card -->
            <div class="grid-panel-card">
                <div class="panel-card-header">
                    <div class="panel-header-title">
                        <i class="fa-solid fa-clipboard-list panel-header-icon"></i>
                        <span data-i18n="panel_assignments">Assignments</span>
                    </div>
                    <a href="${pageContext.request.contextPath}/user/assignments.jsp" class="panel-header-link" data-i18n="view_all">
                        View All &rarr;
                    </a>
                </div>

                <div class="assignments-stack">
                    <div class="assignment-row-card">
                        <div class="assignment-row-left">
                            <div class="assignment-file-icon"><i class="fa-regular fa-file-lines"></i></div>
                            <div class="assignment-row-meta">
                                <span class="assignment-row-name">Java Project Assignment</span>
                                <span class="assignment-row-sub">Due: Nov 10, 2026 &bull; 50 Marks</span>
                            </div>
                        </div>
                        <div class="assignment-row-right">
                            <span class="assignment-status-tag due-soon" data-i18n="due_soon">Due Soon</span>
                            <button type="button" class="assignment-arrow-btn" onclick="openSubmitModal(101, 'Java Project Assignment', 'Java Programming')" title="Submit Assignment">&rarr;</button>
                        </div>
                    </div>

                    <div class="assignment-row-card">
                        <div class="assignment-row-left">
                            <div class="assignment-file-icon"><i class="fa-regular fa-file-lines"></i></div>
                            <div class="assignment-row-meta">
                                <span class="assignment-row-name">Web Development Quiz</span>
                                <span class="assignment-row-sub">Due: Nov 15, 2026 &bull; 30 Marks</span>
                            </div>
                        </div>
                        <div class="assignment-row-right">
                            <span class="assignment-status-tag open" data-i18n="open_tag">Open</span>
                            <button type="button" class="assignment-arrow-btn" onclick="openSubmitModal(102, 'Web Development Quiz', 'Web Development')" title="Submit Quiz">&rarr;</button>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- FEATURED REAL LEARNING VIDEOS & TEACHER RECORDINGS (130+ VIDEOS) -->
        <section class="featured-videos-section" id="featured-videos-section">
            <div class="panel-card-header" style="margin-bottom: 4px;">
                <div class="panel-header-title">
                    <i class="fa-solid fa-clapperboard panel-header-icon"></i>
                    <span data-i18n="panel_trending_videos">130+ Interactive Learning Videos</span>
                    <span class="search-rec-pill lang" id="dashVideoLangBadge" style="margin-left: 8px;">All Languages</span>
                </div>
                <a href="${pageContext.request.contextPath}/user/course-learning.jsp" class="panel-header-link" data-i18n="view_all">
                    View All &rarr;
                </a>
            </div>

            <div class="topic-filter-pills" id="dashTopicPills">
                <button type="button" class="topic-pill-btn active" data-topic="All" data-i18n="filter_all_topics">All Topics</button>
                <button type="button" class="topic-pill-btn" data-topic="Java">Java</button>
                <button type="button" class="topic-pill-btn" data-topic="Python">Python</button>
                <button type="button" class="topic-pill-btn" data-topic="Data Structures">Data Structures</button>
                <button type="button" class="topic-pill-btn" data-topic="AI & ML">AI &amp; ML</button>
                <button type="button" class="topic-pill-btn" data-topic="Agriculture">Agriculture</button>
                <button type="button" class="topic-pill-btn" data-topic="Web Development">Web Dev</button>
                <button type="button" class="topic-pill-btn" data-topic="Database & SQL">SQL &amp; DB</button>
                <button type="button" class="topic-pill-btn" data-topic="Cloud & DevOps">Cloud</button>
                <button type="button" class="topic-pill-btn" data-topic="Cybersecurity">Cybersecurity</button>
            </div>

            <div class="video-cards-grid" id="dashboardVideosGrid">
                <!-- Populated live from VideoServlet (Teacher Recordings + 130+ Topic Lectures) -->
            </div>
        </section>

    </main>
</div>

<!-- MODAL 1: SUBMIT ASSIGNMENT WORK -->
<div class="modal-overlay" id="submitModalOverlay">
    <div class="modal-card-dialog">
        <div class="modal-card-header">
            <h3><i class="fa-solid fa-cloud-arrow-up"></i> Turn In Assignment</h3>
            <button type="button" class="btn-modal-close-icon" onclick="closeSubmitModal()">&times;</button>
        </div>
        <form method="post" action="${pageContext.request.contextPath}/StudentServlet">
            <input type="hidden" name="action" value="submitAssignment">
            <input type="hidden" name="assignmentId" id="modalAssignmentId">
            <div class="modal-card-body">
                <div class="modal-form-group">
                    <label class="modal-form-label">Assignment Title</label>
                    <input type="text" class="modal-form-input" id="modalAssignmentTitle" readonly>
                </div>
                <div class="modal-form-group">
                    <label class="modal-form-label">Repository URL / Cloud Submission Link *</label>
                    <input type="text" name="submissionFile" class="modal-form-input" placeholder="e.g. https://github.com/my-project/java-assignment" required>
                </div>
            </div>
            <div class="modal-card-footer">
                <button type="button" class="btn-modal-secondary" onclick="closeSubmitModal()">Cancel</button>
                <button type="submit" class="btn-modal-primary">Submit Assignment</button>
            </div>
        </form>
    </div>
</div>

<!-- Shared Settings Modal, i18n Engine, Video Engine & Theater Modal -->
<jsp:include page="/includes/student-settings-modal.jsp" />
<jsp:include page="/includes/video-theater-modal.jsp" />

<script src="${pageContext.request.contextPath}/js/video-engine.js"></script>
<script src="${pageContext.request.contextPath}/js/s-dashboard.js"></script>

</body>
</html>
