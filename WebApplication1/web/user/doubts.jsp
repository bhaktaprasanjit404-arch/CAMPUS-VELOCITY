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
    String studentName = (student != null && student.getName() != null) ? student.getName() : (String) userSession.getAttribute("userName");
    if (studentName == null) studentName = "Prasanjit Bhakta";

    request.setAttribute("activePage", "doubts");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Doubt Forum | Capacity Connect</title>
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
                <h2 style="font-size:17px;font-weight:800;color:#0F172A;" data-i18n="nav_doubt_forum">Doubt Forum</h2>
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
                <span class="app-pill-tag"><i class="fa-regular fa-comment-dots"></i> <span data-i18n="nav_doubt_forum">Doubt Forum</span></span>
                <h1 data-i18n="panel_submit_doubt">Submit Your Doubt</h1>
                <p>Ask questions on Java, Python, Data Structures, AI, or Agriculture and track faculty responses.</p>
            </div>
        </section>

        <div class="app-panel-card">
            <form id="doubtForumForm" style="display:flex;flex-direction:column;gap:12px;">
                <div style="display:grid;grid-template-columns:1fr 2fr;gap:12px;">
                    <div>
                        <label class="modal-form-label">Subject / Course</label>
                        <select id="doubtCourseSelect" class="modal-form-input">
                            <option value="Java Programming">Java Programming</option>
                            <option value="Python & AI">Python &amp; AI</option>
                            <option value="Data Structures">Data Structures</option>
                            <option value="Smart Agriculture">Smart Agriculture</option>
                            <option value="Web Development">Web Development</option>
                        </select>
                    </div>
                    <div>
                        <label class="modal-form-label">Your Question</label>
                        <input type="text" id="doubtForumInput" class="modal-form-input" data-i18n-placeholder="doubt_placeholder" placeholder="Type your doubt here..." required>
                    </div>
                </div>
                <div style="display:flex;justify-content:flex-end;">
                    <button type="submit" class="btn-submit-doubt" data-i18n="doubt_submit">Submit Doubt &rarr;</button>
                </div>
            </form>
        </div>

        <div class="app-panel-card">
            <h3 style="font-size:15px;font-weight:800;color:#0F172A;margin-bottom:14px;">Recent Doubts</h3>
            <div id="doubtListContainer"></div>
        </div>
    </main>
</div>

<jsp:include page="/includes/student-settings-modal.jsp" />
<script>
    const ctx = '${pageContext.request.contextPath}';
    function loadDoubts() {
        fetch(ctx + '/VideoServlet?action=doubts')
            .then(r => r.json())
            .then(data => {
                const box = document.getElementById('doubtListContainer');
                const list = (data && data.doubts) ? data.doubts : [];
                if (list.length === 0) {
                    box.innerHTML = '<p style="color:#64748B;font-size:13px;">No doubts submitted yet. Ask your first question above!</p>';
                    return;
                }
                box.innerHTML = list.map(d => `
                    <div class="assignment-row-card" style="margin-bottom:10px;padding:14px 18px;">
                        <div>
                            <span class="search-rec-pill">\${d.courseName}</span>
                            <p style="font-size:13.5px;font-weight:600;color:#0F172A;margin-top:6px;">\${d.doubtText}</p>
                            <span style="font-size:11px;color:#94A3B8;">\${d.createdAt}</span>
                        </div>
                        <span class="assignment-status-tag open">\${d.status}</span>
                    </div>
                `).join('');
            });
    }
    document.getElementById('doubtForumForm')?.addEventListener('submit', (e) => {
        e.preventDefault();
        const body = new URLSearchParams({
            action: 'submitDoubt',
            courseName: document.getElementById('doubtCourseSelect').value,
            doubtText: document.getElementById('doubtForumInput').value.trim()
        });
        fetch(ctx + '/VideoServlet', { method: 'POST', headers: {'Content-Type':'application/x-www-form-urlencoded'}, body: body.toString() })
            .then(r => r.json())
            .then(d => {
                if (d.ok) {
                    document.getElementById('doubtForumInput').value = '';
                    loadDoubts();
                    if (window.CC_I18N) window.CC_I18N.showToast('Doubt posted!');
                }
            });
    });
    document.addEventListener('DOMContentLoaded', loadDoubts);
</script>
</body>
</html>
