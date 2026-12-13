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
    List<Map<String, Object>> resources = (List<Map<String, Object>>) request.getAttribute("resources");
    if (resources == null) resources = studentDAO.getAllStudentResources(studentId);

    request.setAttribute("activePage", "resources");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Resources | Capacity Connect</title>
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
                    <input type="text" id="resSearchInput" placeholder="Search PDF notes, study guides, slides..." autocomplete="off">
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
                <span class="app-pill-tag"><i class="fa-regular fa-file-lines"></i> <span data-i18n="nav_resources">Resources</span></span>
                <h1 data-i18n="panel_download_resources">Download Resources</h1>
                <p>Curated lecture notes, cheat sheets, guides, and code templates for every enrolled subject.</p>
            </div>
        </section>

        <div class="app-panel-card">
            <div class="resources-compact-grid" style="grid-template-columns: repeat(auto-fill, minmax(220px, 1fr)); gap: 16px;">
                <% if (resources != null && !resources.isEmpty()) {
                    for (Map<String, Object> r : resources) {
                        String title = String.valueOf(r.get("title"));
                        String type = r.get("resourceType") != null ? String.valueOf(r.get("resourceType")) : "PDF";
                        String url = r.get("resourceUrl") != null ? String.valueOf(r.get("resourceUrl")) : "images/course-java.jpg";
                        String courseTitle = r.get("courseTitle") != null ? String.valueOf(r.get("courseTitle")) : "Course";
                        boolean isPdf = type.toUpperCase().contains("PDF");
                %>
                    <a href="${pageContext.request.contextPath}/<%= url %>" target="_blank" download class="resource-compact-item res-filter-card" data-name="<%= (title + " " + courseTitle).toLowerCase() %>" style="padding:18px;align-items:flex-start;text-align:left;">
                        <div style="display:flex;justify-content:space-between;width:100%;align-items:center;">
                            <span class="resource-type-pill <%= isPdf ? "pdf" : "doc" %>"><%= type %></span>
                            <div class="resource-download-circle"><i class="fa-solid fa-download"></i></div>
                        </div>
                        <span class="resource-compact-name" style="margin-top:8px;font-size:13.5px;"><%= title %></span>
                        <span style="font-size:11px;color:#64748B;"><%= courseTitle %></span>
                    </a>
                <% } } else { %>
                    <a href="${pageContext.request.contextPath}/images/course-java.jpg" download class="resource-compact-item">
                        <span class="resource-type-pill pdf">PDF</span>
                        <span class="resource-compact-name">Java Complete Notes</span>
                        <div class="resource-download-circle"><i class="fa-solid fa-download"></i></div>
                    </a>
                    <a href="${pageContext.request.contextPath}/images/course-python.jpg" download class="resource-compact-item">
                        <span class="resource-type-pill doc">DOC</span>
                        <span class="resource-compact-name">Python &amp; AI Handbook</span>
                        <div class="resource-download-circle"><i class="fa-solid fa-download"></i></div>
                    </a>
                    <a href="${pageContext.request.contextPath}/images/course-agriculture.jpg" download class="resource-compact-item">
                        <span class="resource-type-pill pdf">PDF</span>
                        <span class="resource-compact-name">Smart Agriculture Guide</span>
                        <div class="resource-download-circle"><i class="fa-solid fa-download"></i></div>
                    </a>
                <% } %>
            </div>
        </div>
    </main>
</div>

<jsp:include page="/includes/student-settings-modal.jsp" />
<script>
    document.getElementById('resSearchInput')?.addEventListener('input', function () {
        const q = this.value.toLowerCase().trim();
        document.querySelectorAll('.res-filter-card').forEach(el => {
            el.style.display = el.getAttribute('data-name').includes(q) ? 'flex' : 'none';
        });
    });
</script>
</body>
</html>
