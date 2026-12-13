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
    List<Map<String, Object>> assignments = (List<Map<String, Object>>) request.getAttribute("assignments");
    if (assignments == null) assignments = studentDAO.getStudentAssignments(studentId);

    request.setAttribute("activePage", "assignments");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Assignments | Capacity Connect</title>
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
                <h2 style="font-size:17px;font-weight:800;color:#0F172A;" data-i18n="nav_assignments">Assignments</h2>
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
                <span class="app-pill-tag"><i class="fa-solid fa-list-check"></i> <span data-i18n="nav_assignments">Assignments</span></span>
                <h1 data-i18n="panel_assignments">Assignments</h1>
                <p>Submit coursework links, track grading status, and review instructor feedback.</p>
            </div>
        </section>

        <div class="app-panel-card">
            <div class="assignments-stack">
                <% if (assignments != null && !assignments.isEmpty()) {
                    for (Map<String, Object> a : assignments) {
                        int aid = (Integer) a.get("assignmentId");
                        String title = String.valueOf(a.get("title"));
                        String courseTitle = String.valueOf(a.get("courseTitle"));
                        String dueDate = String.valueOf(a.get("dueDate"));
                        int marks = (Integer) a.get("totalMarks");
                        String status = String.valueOf(a.get("status"));
                        boolean isDone = "SUBMITTED".equalsIgnoreCase(status) || "GRADED".equalsIgnoreCase(status);
                %>
                    <div class="assignment-row-card" style="padding:16px 20px;">
                        <div class="assignment-row-left">
                            <div class="assignment-file-icon"><i class="fa-regular fa-file-lines"></i></div>
                            <div class="assignment-row-meta">
                                <span class="assignment-row-name" style="font-size:14.5px;"><%= title %></span>
                                <span class="assignment-row-sub"><%= courseTitle %> &bull; Due: <%= dueDate.length() > 10 ? dueDate.substring(0, 10) : dueDate %> &bull; <%= marks %> Marks</span>
                            </div>
                        </div>
                        <div class="assignment-row-right">
                            <span class="assignment-status-tag <%= isDone ? "open" : "due-soon" %>"><%= status %></span>
                            <button type="button" class="btn-watch-now" style="border:none;cursor:pointer;" onclick="openAssignSubmit(<%= aid %>, '<%= title.replace("'", "\\'") %>', '<%= courseTitle.replace("'", "\\'") %>')">
                                <%= isDone ? "Resubmit" : "Submit" %> &rarr;
                            </button>
                        </div>
                    </div>
                <% } } else { %>
                    <div style="text-align:center;padding:30px;color:#64748B;">No assignments assigned yet.</div>
                <% } %>
            </div>
        </div>
    </main>
</div>

<div class="modal-overlay" id="submitModalOverlay">
    <div class="modal-card-dialog">
        <div class="modal-card-header">
            <h3><i class="fa-solid fa-cloud-arrow-up"></i> Turn In Assignment</h3>
            <button type="button" class="btn-modal-close-icon" onclick="document.getElementById('submitModalOverlay').classList.remove('active')">&times;</button>
        </div>
        <form method="post" action="${pageContext.request.contextPath}/StudentServlet">
            <input type="hidden" name="action" value="submitAssignment">
            <input type="hidden" name="assignmentId" id="modalAssignmentId">
            <div class="modal-card-body">
                <div class="modal-form-group">
                    <label class="modal-form-label">Assignment</label>
                    <input type="text" class="modal-form-input" id="modalAssignmentTitle" readonly>
                </div>
                <div class="modal-form-group">
                    <label class="modal-form-label">GitHub / Drive Link *</label>
                    <input type="text" name="submissionFile" class="modal-form-input" placeholder="https://github.com/..." required>
                </div>
            </div>
            <div class="modal-card-footer">
                <button type="button" class="btn-modal-secondary" onclick="document.getElementById('submitModalOverlay').classList.remove('active')">Cancel</button>
                <button type="submit" class="btn-modal-primary">Submit</button>
            </div>
        </form>
    </div>
</div>

<jsp:include page="/includes/student-settings-modal.jsp" />
<script>
    function openAssignSubmit(id, title, course) {
        document.getElementById('modalAssignmentId').value = id;
        document.getElementById('modalAssignmentTitle').value = course + ' - ' + title;
        document.getElementById('submitModalOverlay').classList.add('active');
    }
</script>
</body>
</html>
