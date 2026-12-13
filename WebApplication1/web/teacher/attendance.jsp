<%@ page contentType="text/html;charset=UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="com.capacityconnect.model.Teacher" %>

<%
    Teacher teacher =
        (Teacher) request.getAttribute("teacher");

    if (teacher == null) {
        response.sendRedirect(request.getContextPath() + "/TeacherServlet?action=attendance");
        return;
    }

    List<String[]> courses =
        (List<String[]>) request.getAttribute("courses");

    List<String[]> students =
        (List<String[]>) request.getAttribute("students");
%>

<!DOCTYPE html>
<html>

<head>

    <meta charset="UTF-8">

    <title>Attendance | Capacity Connect</title>

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <link rel="stylesheet"
          href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/teacher.css">

</head>

<body>

<div class="teacher-layout">

<% request.setAttribute("tActivePage", "attendance"); %>
<jsp:include page="/includes/teacher-sidebar.jsp" />


<main class="teacher-main">

<header class="teacher-topbar">

    <div>
        <span class="topbar-label">TEACHER PORTAL</span>
        <h1>Attendance</h1>
    </div>

    <div class="mini-avatar">
        <%= (teacher != null && teacher.getName() != null && !teacher.getName().isEmpty()) ? teacher.getName().substring(0,1).toUpperCase() : "T" %>
    </div>

</header>


<section class="page-intro">

    <span>CLASSROOM MANAGEMENT</span>

    <h2>Mark Attendance</h2>

    <p>
        Keep your learner attendance records accurate and updated.
    </p>

</section>


<%
    if ("true".equals(request.getParameter("success"))) {
%>

<div class="success-message">
    <i class="fa-solid fa-circle-check"></i>
    Attendance saved successfully.
</div>

<%
    }

    if ("true".equals(request.getParameter("error"))) {
%>

<div class="error-message">
    <i class="fa-solid fa-circle-exclamation"></i>
    Unable to save attendance.
</div>

<%
    }
%>


<div class="attendance-card">

    <div class="attendance-icon">

        <i class="fa-solid fa-calendar-check"></i>

    </div>

    <h2>Record Student Attendance</h2>

    <p>
        Select the course, student and attendance status.
    </p>


    <form method="post"
          action="${pageContext.request.contextPath}/TeacherServlet">

        <input type="hidden"
               name="action"
               value="markAttendance">


        <div class="form-grid">

            <div class="teacher-input">

                <label>Course</label>

                <select name="courseId" required>

                    <option value="">
                        Select course
                    </option>

                    <%
                        if (courses != null) {

                            for (String[] c : courses) {
                    %>

                    <option value="<%= c[0] %>">
                        <%= c[1] %>
                    </option>

                    <%
                            }
                        }
                    %>

                </select>

            </div>


            <div class="teacher-input">

                <label>Student</label>

                <select name="studentId" required>

                    <option value="">
                        Select student
                    </option>

                    <%
                        if (students != null) {

                            for (String[] s : students) {
                    %>

                    <option value="<%= s[0] %>">
                        <%= s[1] %>
                    </option>

                    <%
                            }
                        }
                    %>

                </select>

            </div>


            <div class="teacher-input">

                <label>Date</label>

                <input type="date"
                       name="date"
                       required>

            </div>


            <div class="teacher-input">

                <label>Status</label>

                <select name="status" required>

                    <option value="PRESENT">
                        Present
                    </option>

                    <option value="ABSENT">
                        Absent
                    </option>

                    <option value="LATE">
                        Late
                    </option>

                </select>

            </div>

        </div>


        <div class="teacher-input">

            <label>Remarks</label>

            <textarea name="remarks"
                      placeholder="Optional remarks..."></textarea>

        </div>


        <button type="submit"
                class="teacher-primary-btn">

            <i class="fa-solid fa-check"></i>

            Save Attendance

        </button>

    </form>

</div>

</main>

</div>

<jsp:include page="/includes/teacher-settings-modal.jsp" />
</body>
</html>