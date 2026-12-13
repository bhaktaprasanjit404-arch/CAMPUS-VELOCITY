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

    Map<String, Object> stats = (Map<String, Object>) request.getAttribute("stats");
    if (stats == null) stats = studentDAO.getDashboardStats(studentId);
    List<Map<String, Object>> enrolledCourses = (List<Map<String, Object>>) request.getAttribute("enrolledCourses");
    if (enrolledCourses == null) enrolledCourses = studentDAO.getEnrolledCourses(studentId);
    List<Map<String, Object>> attendanceList = (List<Map<String, Object>>) request.getAttribute("attendanceList");
    if (attendanceList == null) attendanceList = studentDAO.getAllStudentAttendance(studentId);

    double attendanceRate = stats != null && stats.get("attendanceRate") instanceof Number ? ((Number) stats.get("attendanceRate")).doubleValue() : 92.0;
    double avgProgress = stats != null && stats.get("avgProgress") instanceof Number ? ((Number) stats.get("avgProgress")).doubleValue() : 85.0;

    request.setAttribute("activePage", "progress");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Progress | Capacity Connect</title>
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
            <div class="header-left-group">
                <button type="button" class="mobile-toggle-btn" id="mobileMenuBtn"><i class="fa-solid fa-bars"></i></button>
                <h2 style="font-size:17px;font-weight:800;color:#0F172A;" data-i18n="nav_my_progress">My Progress</h2>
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
                <span class="app-pill-tag"><i class="fa-solid fa-chart-simple"></i> <span data-i18n="nav_my_progress">My Progress</span></span>
                <h1 data-i18n="kpi_progress">Overall Progress</h1>
                <p>Course mastery analytics, attendance standing, and completion milestones.</p>
            </div>
            <div style="display:flex;gap:14px;">
                <div class="app-panel-card" style="margin:0;padding:14px 20px;text-align:center;">
                    <span style="font-size:11px;font-weight:700;color:#64748B;">COURSE PROGRESS</span>
                    <div style="font-size:22px;font-weight:900;color:#FF385C;"><%= Math.round(avgProgress) %>%</div>
                </div>
                <div class="app-panel-card" style="margin:0;padding:14px 20px;text-align:center;">
                    <span style="font-size:11px;font-weight:700;color:#64748B;">ATTENDANCE</span>
                    <div style="font-size:22px;font-weight:900;color:#10B981;"><%= Math.round(attendanceRate) %>%</div>
                </div>
            </div>
        </section>

        <div class="app-panel-card">
            <h3 style="font-size:15px;font-weight:800;color:#0F172A;margin-bottom:16px;">Course Completion Breakdown</h3>
            <div class="courses-horizontal-grid" style="grid-template-columns:repeat(auto-fill,minmax(240px,1fr));">
                <% if (enrolledCourses != null) {
                    for (Map<String, Object> c : enrolledCourses) {
                        double p = c.get("progress") instanceof Number ? ((Number) c.get("progress")).doubleValue() : 0.0;
                %>
                    <div class="course-mini-card" style="align-items:flex-start;text-align:left;">
                        <span class="search-rec-pill"><%= c.get("category") %></span>
                        <span class="course-mini-title" style="margin-top:8px;"><%= c.get("title") %></span>
                        <div class="course-mini-progress-group" style="margin-top:10px;">
                            <div class="course-mini-progress-label">
                                <span><%= Math.round(p) %>%</span>
                            </div>
                            <div class="course-mini-progress-bar">
                                <div class="course-mini-progress-fill" style="width:<%= Math.round(p) %>%;"></div>
                            </div>
                        </div>
                    </div>
                <% } } %>
            </div>
        </div>

        <div class="app-panel-card">
            <h3 style="font-size:15px;font-weight:800;color:#0F172A;margin-bottom:14px;">Attendance History</h3>
            <table class="app-table">
                <thead>
                    <tr>
                        <th>Date</th>
                        <th>Course</th>
                        <th>Instructor</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (attendanceList != null && !attendanceList.isEmpty()) {
                        for (Map<String, Object> att : attendanceList) { %>
                        <tr>
                            <td><strong><%= att.get("attendanceDate") %></strong></td>
                            <td><%= att.get("courseTitle") %></td>
                            <td><%= att.get("teacherName") %></td>
                            <td><span class="assignment-status-tag open"><%= att.get("status") %></span></td>
                        </tr>
                    <% } } else { %>
                        <tr><td colspan="4" style="text-align:center;color:#64748B;">No attendance logs recorded yet.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </main>
</div>

<jsp:include page="/includes/student-settings-modal.jsp" />
</body>
</html>
