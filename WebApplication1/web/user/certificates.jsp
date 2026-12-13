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
    List<Map<String, Object>> certificates = (List<Map<String, Object>>) request.getAttribute("certificates");
    if (certificates == null) certificates = studentDAO.getStudentCertificates(studentId);

    request.setAttribute("activePage", "certificates");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Certificates | Capacity Connect</title>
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
                <h2 style="font-size:17px;font-weight:800;color:#0F172A;" data-i18n="nav_certificates">Certificates</h2>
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
                <span class="app-pill-tag"><i class="fa-solid fa-shield-halved"></i> <span data-i18n="nav_certificates">Certificates</span></span>
                <h1>Verified Academic Certificates</h1>
                <p>Official credentials awarded upon 100% completion of Capacity Connect programs.</p>
            </div>
        </section>

        <div class="video-cards-grid">
            <% if (certificates != null && !certificates.isEmpty()) {
                for (Map<String, Object> cert : certificates) {
                    String cTitle = String.valueOf(cert.get("courseTitle"));
                    String cNum = String.valueOf(cert.get("certificateNumber"));
                    String iDate = String.valueOf(cert.get("issueDate"));
            %>
                <div class="app-panel-card" style="position:relative;overflow:hidden;">
                    <div style="width:46px;height:46px;border-radius:14px;background:#FEF3C7;color:#D97706;display:flex;align-items:center;justify-content:center;font-size:20px;margin-bottom:14px;">
                        <i class="fa-solid fa-award"></i>
                    </div>
                    <span class="search-rec-pill">VERIFIED CREDENTIAL</span>
                    <h3 style="font-size:16px;font-weight:800;color:#0F172A;margin:10px 0 6px;"><%= cTitle %></h3>
                    <p style="font-size:12px;color:#64748B;">Issued to <strong><%= studentName %></strong> on <%= iDate %></p>
                    <div style="background:#F8FAFC;border:1px solid #E2E8F0;border-radius:10px;padding:8px 12px;font-family:monospace;font-size:12px;margin:14px 0;">
                        ID: <%= cNum %>
                    </div>
                    <button type="button" class="btn-watch-now" style="border:none;cursor:pointer;width:100%;justify-content:center;" onclick="window.print()">
                        <i class="fa-solid fa-print"></i> Print / Save PDF
                    </button>
                </div>
            <% } } else { %>
                <div class="app-panel-card" style="grid-column:1/-1;text-align:center;">
                    <h3>Complete a Course to Earn Your Certificate</h3>
                    <p style="color:#64748B;margin:8px 0 16px;">Reach 100% progress in any enrolled course to unlock your verified certificate.</p>
                    <a href="${pageContext.request.contextPath}/user/my-courses.jsp" class="btn-hero-action">Go to My Courses &rarr;</a>
                </div>
            <% } %>
        </div>
    </main>
</div>

<jsp:include page="/includes/student-settings-modal.jsp" />
</body>
</html>
