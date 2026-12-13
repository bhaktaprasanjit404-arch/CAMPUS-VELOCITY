<%@ page contentType="text/html;charset=UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="com.capacityconnect.model.Teacher" %>

<%
    Teacher teacher =
        (Teacher) request.getAttribute("teacher");

    if (teacher == null) {
        response.sendRedirect(request.getContextPath() + "/TeacherServlet?action=progress");
        return;
    }

    List<String[]> progress =
        (List<String[]>) request.getAttribute("progress");
%>

<!DOCTYPE html>
<html>

<head>

    <meta charset="UTF-8">

    <title>Student Progress | Capacity Connect</title>

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <link rel="stylesheet"
          href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/teacher.css">

</head>

<body>

<div class="teacher-layout">

<% request.setAttribute("tActivePage", "progress"); %>
<jsp:include page="/includes/teacher-sidebar.jsp" />


<main class="teacher-main">

<header class="teacher-topbar">

    <div>
        <span class="topbar-label">ANALYTICS</span>
        <h1>Student Progress</h1>
    </div>

    <div class="mini-avatar">
        <%= (teacher != null && teacher.getName() != null && !teacher.getName().isEmpty()) ? teacher.getName().substring(0,1).toUpperCase() : "T" %>
    </div>

</header>


<section class="page-intro">

    <span>LEARNING ANALYTICS</span>

    <h2>Track Student Progress</h2>

    <p>
        Understand how learners are progressing through your courses.
    </p>

</section>


<div class="table-card">

    <div class="table-header">

        <div>
            <h3>Progress Overview</h3>
            <p>Real-time enrollment progress</p>
        </div>

        <div class="table-icon">
            <i class="fa-solid fa-chart-line"></i>
        </div>

    </div>


    <div class="table-responsive">

        <table class="teacher-table">

            <thead>

            <tr>

                <th>Student</th>
                <th>Email</th>
                <th>Course</th>
                <th>Progress</th>
                <th>Status</th>

            </tr>

            </thead>

            <tbody>

            <%
                if (progress != null && !progress.isEmpty()) {

                    for (String[] p : progress) {
            %>

            <tr>

                <td>
                    <strong><%= p[0] %></strong>
                </td>

                <td><%= p[1] %></td>

                <td><%= p[2] %></td>

                <td>

                    <div class="progress-wrapper">

                        <div class="progress-bar-small">

                            <span style="width: <%= p[3] + "%" %>;"></span>

                        </div>

                        <small><%= p[3] %>&#37;</small>

                    </div>

                </td>

                <td>
                    <span class="status-badge">
                        <%= p[4] %>
                    </span>
                </td>

            </tr>

            <%
                    }

                } else {
            %>

            <tr>

                <td colspan="5"
                    class="empty-table">

                    No progress data available.

                </td>

            </tr>

            <%
                }
            %>

            </tbody>

        </table>

    </div>

</div>

</main>

</div>

<jsp:include page="/includes/teacher-settings-modal.jsp" />
</body>
</html>