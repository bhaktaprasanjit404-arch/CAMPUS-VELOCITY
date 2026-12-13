<%@ page contentType="text/html;charset=UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="com.capacityconnect.model.Teacher" %>

<%
    Teacher teacher =
        (Teacher) request.getAttribute("teacher");

    if (teacher == null) {
        response.sendRedirect(request.getContextPath() + "/TeacherServlet?action=courses");
        return;
    }

    List<String[]> courses =
        (List<String[]>) request.getAttribute("courses");
%>

<!DOCTYPE html>
<html>

<head>

    <meta charset="UTF-8">

    <title>My Courses | Capacity Connect</title>

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <link rel="stylesheet"
          href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/teacher.css">

</head>

<body>

<div class="teacher-layout">

<% request.setAttribute("tActivePage", "courses"); %>
<jsp:include page="/includes/teacher-sidebar.jsp" />


<main class="teacher-main">

    <header class="teacher-topbar">

        <div>
            <span class="topbar-label">TEACHER PORTAL</span>
            <h1>My Courses</h1>
        </div>

        <div class="mini-avatar">
            <%= (teacher != null && teacher.getName() != null && !teacher.getName().isEmpty()) ? teacher.getName().substring(0,1).toUpperCase() : "T" %>
        </div>

    </header>


    <section class="page-intro">

        <span>LEARNING PROGRAMS</span>

        <h2>Your Courses</h2>

        <p>
            Manage and monitor the courses assigned to you.
        </p>

    </section>


    <div class="course-teacher-grid">

        <%
            if (courses != null && !courses.isEmpty()) {

                for (String[] c : courses) {
        %>

        <div class="teacher-course-card">

            <div class="teacher-course-icon">
                <i class="fa-solid fa-book-open"></i>
            </div>

            <div class="course-status">
                <%= c[5] %>
            </div>

            <h3><%= c[1] %></h3>

            <p>
                <%= c[2] %> • <%= c[3] %>
            </p>

            <div class="course-detail-row">

                <span>
                    <i class="fa-regular fa-clock"></i>
                    <%= c[4] %>
                </span>

            </div>

            <a href="${pageContext.request.contextPath}/TeacherServlet?action=class-details&courseId=<%= c[0] %>"
               class="teacher-view-btn">

                View Class
                <i class="fa-solid fa-arrow-right"></i>

            </a>

        </div>

        <%
                }

            } else {
        %>

        <div class="empty-state">

            <i class="fa-solid fa-book-open"></i>

            <h3>No courses assigned yet</h3>

            <p>
                Your assigned courses will appear here.
            </p>

        </div>

        <%
            }
        %>

    </div>

</main>

</div>

<jsp:include page="/includes/teacher-settings-modal.jsp" />
</body>
</html>