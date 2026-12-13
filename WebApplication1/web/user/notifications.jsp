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
    List<Map<String, Object>> notifications = (List<Map<String, Object>>) request.getAttribute("notifications");
    if (notifications == null) notifications = studentDAO.getStudentNotifications(studentId);

    request.setAttribute("activePage", "dashboard");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Notifications | Capacity Connect</title>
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
                <h2 style="font-size:17px;font-weight:800;color:#0F172A;" data-i18n="nav_notifications">Notifications</h2>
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
                <span class="app-pill-tag"><i class="fa-regular fa-bell"></i> <span data-i18n="nav_notifications">Notifications</span></span>
                <h1>Campus Updates &amp; Alerts</h1>
                <p>New teacher video lectures, assignment reminders, and grade releases.</p>
            </div>
        </section>

        <div class="app-panel-card">
            <% if (notifications != null && !notifications.isEmpty()) {
                for (Map<String, Object> n : notifications) { %>
                <div class="assignment-row-card" style="margin-bottom:10px;padding:16px 20px;">
                    <div>
                        <span class="search-rec-pill"><%= n.get("type") %></span>
                        <strong style="display:block;margin-top:6px;color:#0F172A;"><%= n.get("title") %></strong>
                        <p style="font-size:12.5px;color:#64748B;margin-top:2px;"><%= n.get("message") %></p>
                    </div>
                    <span style="font-size:11px;color:#94A3B8;"><%= n.get("date") %></span>
                </div>
            <% } } else { %>
                <div class="assignment-row-card" style="margin-bottom:10px;padding:16px 20px;">
                    <div>
                        <span class="search-rec-pill">NEW LECTURE</span>
                        <strong style="display:block;margin-top:6px;color:#0F172A;">130+ Multi-Language Learning Videos Live</strong>
                        <p style="font-size:12.5px;color:#64748B;margin-top:2px;">Switch between English, Bengali, and Hindi anytime in Settings.</p>
                    </div>
                </div>
            <% } %>
        </div>
    </main>
</div>

<jsp:include page="/includes/student-settings-modal.jsp" />
</body>
</html>
