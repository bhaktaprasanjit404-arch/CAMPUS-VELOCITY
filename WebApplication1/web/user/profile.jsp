<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.capacityconnect.model.Student, com.capacityconnect.dao.StudentDAO" %>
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
    if (student == null) {
        student = new Student();
        student.setId(studentId);
        student.setName((String) userSession.getAttribute("userName"));
        student.setEmail((String) userSession.getAttribute("email"));
    }

    String studentName = student.getName() != null ? student.getName() : "Prasanjit Bhakta";
    String studentEmail = student.getEmail() != null ? student.getEmail() : "prasanjit@capacityconnect.edu";
    String statusMsg = request.getParameter("status");

    request.setAttribute("activePage", "profile");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Profile &amp; Settings | Capacity Connect</title>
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
                <h2 style="font-size:17px;font-weight:800;color:#0F172A;" data-i18n="nav_settings">Settings</h2>
            </div>
            <div class="header-right-group">
                <button type="button" class="header-lang-btn" onclick="window.CC_I18N.openSettingsModal()">
                    <i class="fa-solid fa-globe" style="color:#FF385C;"></i>
                    <span id="activeLangChipLabel">English</span>
                </button>
                <a href="${pageContext.request.contextPath}/LogoutServlet" class="btn-logout-danger">
                    <i class="fa-solid fa-arrow-right-from-bracket"></i>
                    <span data-i18n="nav_logout">Logout</span>
                </a>
            </div>
        </header>

        <section class="app-page-banner">
            <div style="display:flex;align-items:center;gap:18px;">
                <img src="${pageContext.request.contextPath}/images/student-avatar.png" alt="" style="width:68px;height:68px;border-radius:20px;object-fit:cover;border:3px solid #FFF;box-shadow:0 8px 20px rgba(0,0,0,0.08);">
                <div>
                    <span class="app-pill-tag" data-i18n="settings_title">Settings &amp; Language Preferences</span>
                    <h1><%= studentName %></h1>
                    <p><%= studentEmail %> &bull; Student ID #<%= student.getId() %></p>
                </div>
            </div>
        </section>

        <% if ("profileUpdated".equalsIgnoreCase(statusMsg)) { %>
            <div class="app-panel-card" style="background:#ECFDF5;border-color:#A7F3D0;color:#065F46;font-weight:700;">
                <i class="fa-solid fa-circle-check"></i> Your profile has been updated!
            </div>
        <% } %>

        <div class="settings-card-grid">
            <!-- Language Settings Card -->
            <div class="app-panel-card">
                <h3 style="font-size:16px;font-weight:800;color:#0F172A;margin-bottom:14px;">
                    <i class="fa-solid fa-language" style="color:#FF385C;margin-right:6px;"></i>
                    <span data-i18n="settings_title">Settings &amp; Language Preferences</span>
                </h3>
                <div class="modal-form-group" style="margin-bottom:14px;">
                    <label class="modal-form-label" data-i18n="settings_ui_lang">Dashboard Interface Language</label>
                    <select id="pageUiLangSelect" class="modal-form-input">
                        <option value="en">English</option>
                        <option value="bn">বাংলা (Bengali)</option>
                        <option value="hi">हिन्दी (Hindi)</option>
                        <option value="ta">தமிழ் (Tamil)</option>
                        <option value="es">Español (Spanish)</option>
                    </select>
                </div>
                <div class="modal-form-group" style="margin-bottom:18px;">
                    <label class="modal-form-label" data-i18n="settings_video_lang">Preferred Video Language</label>
                    <select id="pageVideoLangSelect" class="modal-form-input">
                        <option value="All">All Languages (130+ Videos)</option>
                        <option value="English">English</option>
                        <option value="Bengali">বাংলা (Bengali)</option>
                        <option value="Hindi">हिन्दी (Hindi)</option>
                        <option value="Tamil">தமிழ் (Tamil)</option>
                        <option value="Spanish">Español (Spanish)</option>
                    </select>
                </div>
                <button type="button" class="btn-modal-primary" onclick="window.CC_I18N.savePreferences(document.getElementById('pageUiLangSelect').value, document.getElementById('pageVideoLangSelect').value)">
                    <i class="fa-solid fa-check"></i>
                    <span data-i18n="settings_save">Save Preferences</span>
                </button>
            </div>

            <!-- Profile Update Card -->
            <div class="app-panel-card">
                <h3 style="font-size:16px;font-weight:800;color:#0F172A;margin-bottom:14px;">
                    <i class="fa-solid fa-user-pen" style="color:#14B8A6;margin-right:6px;"></i> Update Profile Credentials
                </h3>
                <form method="post" action="${pageContext.request.contextPath}/StudentServlet">
                    <input type="hidden" name="action" value="updateProfile">
                    <div class="modal-form-group" style="margin-bottom:12px;">
                        <label class="modal-form-label">Full Name</label>
                        <input type="text" name="name" class="modal-form-input" value="<%= studentName %>" required>
                    </div>
                    <div class="modal-form-group" style="margin-bottom:16px;">
                        <label class="modal-form-label">New Password (Optional)</label>
                        <input type="password" name="password" class="modal-form-input" placeholder="Leave blank to keep current">
                    </div>
                    <button type="submit" class="btn-modal-primary">Save Account Changes</button>
                </form>
            </div>
        </div>
    </main>
</div>

<jsp:include page="/includes/student-settings-modal.jsp" />
<script>
    document.addEventListener('DOMContentLoaded', () => {
        if (window.CC_I18N) {
            const p = window.CC_I18N.getPrefs();
            document.getElementById('pageUiLangSelect').value = p.uiLanguage;
            document.getElementById('pageVideoLangSelect').value = p.videoLanguage;
        }
    });
</script>
</body>
</html>
