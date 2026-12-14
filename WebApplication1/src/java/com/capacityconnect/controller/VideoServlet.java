package com.capacityconnect.controller;

import com.capacityconnect.dao.VideoDAO;
import com.capacityconnect.model.LearningVideo;
import com.capacityconnect.model.VideoComment;
import com.capacityconnect.service.YouTubeService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.*;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.*;

/**
 * Real YouTube-Grade Video Streaming, Teacher Recording Upload,
 * Smart Search Recommendations, Likes, Views, and Reviews/Comments Servlet.
 */
@WebServlet("/VideoServlet")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2,
        maxFileSize = 1024L * 1024L * 250L,
        maxRequestSize = 1024L * 1024L * 260L
)
public class VideoServlet extends HttpServlet {

    private VideoDAO videoDAO;
    private YouTubeService youTubeService;

    @Override
    public void init() {
        videoDAO = new VideoDAO();
        youTubeService = new YouTubeService();
    }

    private Path getVideoStorageDir() {
        String realPath = getServletContext().getRealPath("/uploads/videos");
        if (realPath != null) {
            Path p = Paths.get(realPath);
            try {
                Files.createDirectories(p);
                return p;
            } catch (IOException ignored) {}
        }
        Path fallback = Paths.get(System.getProperty("user.home"), ".capacity_connect_uploads", "videos");
        try {
            Files.createDirectories(fallback);
        } catch (IOException ignored) {}
        return fallback;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        if (action == null || action.isEmpty()) action = "list";

        switch (action) {
            case "stream":
                handleStream(request, response);
                break;
            case "comments":
                handleGetComments(request, response);
                break;
            case "teacherReviews":
                handleTeacherReviews(request, response);
                break;
            case "recommend":
                handleRecommendations(request, response);
                break;
            case "doubts":
                handleGetDoubts(request, response);
                break;
            case "list":
            default:
                handleListVideos(request, response);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        if (action == null || action.isEmpty()) action = "addComment";

        switch (action) {
            case "upload":
                handleUploadVideo(request, response);
                break;
            case "view":
                handleIncrementView(request, response);
                break;
            case "like":
                handleToggleLike(request, response);
                break;
            case "addComment":
                handleAddComment(request, response);
                break;
            case "replyComment":
                handleReplyComment(request, response);
                break;
            case "submitDoubt":
                handleSubmitDoubt(request, response);
                break;
            default:
                sendJson(response, 400, "{\"ok\":false,\"error\":\"Unknown action\"}");
                break;
        }
    }

    // =====================================================
    // LIST & SEARCH VIDEOS (TEACHER RECORDINGS + REAL YOUTUBE)
    // =====================================================
    private void handleListVideos(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int userId = getSessionUserId(request);
        String q = request.getParameter("q");
        String topic = request.getParameter("topic");
        String lang = request.getParameter("lang");
        Integer teacherId = parseIntOrNull(request.getParameter("teacherId"));

        List<LearningVideo> videos;
        if (teacherId != null && teacherId > 0) {
            videos = videoDAO.getVideos(q, topic, lang, teacherId, userId);
        } else {
            videos = fetchLiveVideosWithFallback(q, topic, lang, userId, 12);
        }

        StringBuilder sb = new StringBuilder();
        sb.append("{\"ok\":true,\"total\":").append(videos.size()).append(",\"videos\":[");
        for (int i = 0; i < videos.size(); i++) {
            if (i > 0) sb.append(",");
            appendVideoJson(sb, videos.get(i), request.getContextPath());
        }
        sb.append("]}");
        sendJson(response, 200, sb.toString());
    }

    // =====================================================
    // SMART SEARCH RECOMMENDATIONS
    // =====================================================
    private void handleRecommendations(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int userId = getSessionUserId(request);
        String q = request.getParameter("q");
        String lang = request.getParameter("lang");

        List<LearningVideo> exact = fetchLiveVideosWithFallback(q, null, lang, userId, 8);
        List<LearningVideo> related = new ArrayList<>();

        if (!exact.isEmpty()) {
            String topTopic = exact.get(0).getTopic();
            List<LearningVideo> sameTopic = fetchLiveVideosWithFallback(null, topTopic, lang, userId, 8);
            Set<Integer> seen = new HashSet<>();
            for (LearningVideo v : exact) seen.add(v.getId());
            for (LearningVideo v : sameTopic) {
                if (!seen.contains(v.getId())) {
                    related.add(v);
                    if (related.size() >= 6) break;
                }
            }
        } else if (q != null && !q.trim().isEmpty()) {
            // Fallback across all languages if specific language had no match
            exact = fetchLiveVideosWithFallback(q, null, "All", userId, 8);
        }

        StringBuilder sb = new StringBuilder();
        sb.append("{\"ok\":true,\"matches\":[");
        int maxMatches = Math.min(exact.size(), 8);
        for (int i = 0; i < maxMatches; i++) {
            if (i > 0) sb.append(",");
            appendVideoJson(sb, exact.get(i), request.getContextPath());
        }
        sb.append("],\"related\":[");
        for (int i = 0; i < related.size(); i++) {
            if (i > 0) sb.append(",");
            appendVideoJson(sb, related.get(i), request.getContextPath());
        }
        sb.append("],\"totalMatches\":").append(exact.size()).append("}");
        sendJson(response, 200, sb.toString());
    }

    private List<LearningVideo> fetchLiveVideosWithFallback(String q, String topic, String lang, int userId, int ytLimit) {
        String trimmedQ = q != null ? q.trim() : "";
        String trimmedTopic = topic != null ? topic.trim() : "";
        String safeLang = (lang != null && !lang.trim().isEmpty()) ? lang.trim() : "All";

        List<LearningVideo> ytRaw = Collections.emptyList();
        try {
            if (!trimmedQ.isEmpty()) {
                String searchQ = (!trimmedTopic.isEmpty() && !"All".equalsIgnoreCase(trimmedTopic))
                        ? (trimmedTopic + " " + trimmedQ)
                        : trimmedQ;
                ytRaw = youTubeService.searchEducationalVideos(searchQ, trimmedTopic, safeLang, ytLimit);
            } else if (!trimmedTopic.isEmpty() && !"All".equalsIgnoreCase(trimmedTopic)) {
                ytRaw = youTubeService.searchEducationalVideos(trimmedTopic, trimmedTopic, safeLang, ytLimit);
            } else {
                ytRaw = youTubeService.searchAcrossCoreTopics(safeLang, ytLimit);
            }
        } catch (Exception e) {
            System.err.println("YouTube fetch error: " + e.getMessage());
        }

        List<LearningVideo> ytResolved = videoDAO.upsertYouTubeVideos(ytRaw, userId);
        List<LearningVideo> dbMatches = videoDAO.getVideos(trimmedQ, trimmedTopic, safeLang, null, userId);

        List<LearningVideo> teacherVideos = new ArrayList<>();
        List<LearningVideo> storedYouTube = new ArrayList<>();
        List<LearningVideo> curatedFallback = new ArrayList<>();

        for (LearningVideo v : dbMatches) {
            String src = v.getSourceType();
            if ("TEACHER_RECORDED".equals(src) || "UPLOADED".equals(src)) {
                teacherVideos.add(v);
            } else if ("YOUTUBE".equals(src)) {
                storedYouTube.add(v);
            } else {
                curatedFallback.add(v);
            }
        }

        List<LearningVideo> combined = new ArrayList<>();
        Set<String> seenUrls = new HashSet<>();
        Set<Integer> seenIds = new HashSet<>();

        for (LearningVideo v : teacherVideos) {
            if (seenIds.add(v.getId())) {
                if (v.getVideoUrl() != null) seenUrls.add(v.getVideoUrl());
                combined.add(v);
            }
        }
        for (LearningVideo v : ytResolved) {
            if (seenIds.add(v.getId()) && (v.getVideoUrl() == null || seenUrls.add(v.getVideoUrl()))) {
                combined.add(v);
            }
        }
        for (LearningVideo v : storedYouTube) {
            if (seenIds.add(v.getId()) && (v.getVideoUrl() == null || seenUrls.add(v.getVideoUrl()))) {
                combined.add(v);
            }
        }

        if (combined.isEmpty()) {
            return curatedFallback;
        }
        return combined;
    }

    // =====================================================
    // STREAM VIDEO WITH HTTP 206 RANGE SUPPORT (LIKE YOUTUBE)
    // =====================================================
    private void handleStream(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String fileParam = request.getParameter("file");
        if (fileParam == null || fileParam.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing file parameter");
            return;
        }
        String safeName = Paths.get(fileParam).getFileName().toString();
        Path storageDir = getVideoStorageDir();
        Path filePath = storageDir.resolve(safeName);

        if (!Files.exists(filePath)) {
            // Check secondary home fallback
            Path fallback = Paths.get(System.getProperty("user.home"), ".capacity_connect_uploads", "videos", safeName);
            if (Files.exists(fallback)) {
                filePath = fallback;
            } else {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Video file not found");
                return;
            }
        }

        long fileLength = Files.size(filePath);
        String contentType = safeName.toLowerCase().endsWith(".mp4") ? "video/mp4" : "video/webm";
        response.setContentType(contentType);
        response.setHeader("Accept-Ranges", "bytes");

        String rangeHeader = request.getHeader("Range");
        long start = 0;
        long end = fileLength - 1;

        if (rangeHeader != null && rangeHeader.startsWith("bytes=")) {
            String[] parts = rangeHeader.substring(6).split("-", 2);
            try {
                if (!parts[0].isEmpty()) start = Long.parseLong(parts[0]);
                if (parts.length > 1 && !parts[1].isEmpty()) end = Long.parseLong(parts[1]);
            } catch (NumberFormatException ignored) {}
            if (end >= fileLength) end = fileLength - 1;
            if (start > end) {
                response.setStatus(HttpServletResponse.SC_REQUESTED_RANGE_NOT_SATISFIABLE);
                response.setHeader("Content-Range", "bytes */" + fileLength);
                return;
            }
            response.setStatus(HttpServletResponse.SC_PARTIAL_CONTENT);
            response.setHeader("Content-Range", "bytes " + start + "-" + end + "/" + fileLength);
        } else {
            response.setStatus(HttpServletResponse.SC_OK);
        }

        long contentLength = end - start + 1;
        response.setHeader("Content-Length", String.valueOf(contentLength));

        byte[] buffer = new byte[16384];
        try (RandomAccessFile raf = new RandomAccessFile(filePath.toFile(), "r");
             OutputStream out = response.getOutputStream()) {
            raf.seek(start);
            long remaining = contentLength;
            while (remaining > 0) {
                int read = raf.read(buffer, 0, (int) Math.min(buffer.length, remaining));
                if (read == -1) break;
                out.write(buffer, 0, read);
                remaining -= read;
            }
            out.flush();
        }
    }

    // =====================================================
    // TEACHER VIDEO RECORDING / FILE UPLOAD -> PUBLISH TO STUDENT DASHBOARD
    // =====================================================
    private void handleUploadVideo(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        int userId = getSessionUserId(request);
        String instructorName = request.getParameter("instructorName");
        if ((instructorName == null || instructorName.trim().isEmpty()) && session != null) {
            Object uname = session.getAttribute("userName");
            if (uname != null) instructorName = String.valueOf(uname);
        }
        if (instructorName == null || instructorName.trim().isEmpty()) {
            instructorName = "Faculty Instructor";
        }

        String title = paramOrDefault(request.getParameter("title"), "Recorded Subject Lecture");
        String topic = paramOrDefault(request.getParameter("topic"), "Java");
        String language = paramOrDefault(request.getParameter("language"), "English");
        String description = paramOrDefault(request.getParameter("description"), "Live recorded teacher lecture.");
        String durationLabel = paramOrDefault(request.getParameter("durationLabel"), "05:00");
        int durationSeconds = parseIntOrDefault(request.getParameter("durationSeconds"), 300);
        Integer courseId = parseIntOrNull(request.getParameter("courseId"));
        Integer teacherId = parseIntOrNull(request.getParameter("teacherId"));
        if (teacherId == null) teacherId = userId;

        String videoUrl = request.getParameter("externalUrl");
        String sourceType = "TEACHER_RECORDED";

        Part videoPart = null;
        try {
            videoPart = request.getPart("videoFile");
        } catch (Exception ignored) {}

        if (videoPart != null && videoPart.getSize() > 0) {
            String submittedName = videoPart.getSubmittedFileName();
            String ext = ".webm";
            if (submittedName != null && submittedName.toLowerCase().endsWith(".mp4")) {
                ext = ".mp4";
                sourceType = "UPLOADED";
            } else if (submittedName != null && submittedName.toLowerCase().endsWith(".mov")) {
                ext = ".mp4";
                sourceType = "UPLOADED";
            }
            String mode = request.getParameter("recordMode");
            if ("recording".equalsIgnoreCase(mode)) {
                sourceType = "TEACHER_RECORDED";
            }

            String savedFileName = "lecture_" + System.currentTimeMillis() + "_" + userId + ext;
            Path target = getVideoStorageDir().resolve(savedFileName);
            try (InputStream in = videoPart.getInputStream()) {
                Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
            }
            // Mirror to persistent user home backup so redeploy doesn't wipe recordings
            Path backupDir = Paths.get(System.getProperty("user.home"), ".capacity_connect_uploads", "videos");
            Files.createDirectories(backupDir);
            Files.copy(target, backupDir.resolve(savedFileName), StandardCopyOption.REPLACE_EXISTING);

            videoUrl = "VideoServlet?action=stream&file=" + savedFileName;
        } else if (videoUrl == null || videoUrl.trim().isEmpty()) {
            sendJson(response, 400, "{\"ok\":false,\"error\":\"Please record or select a video file first.\"}");
            return;
        } else if (videoUrl.contains("youtube.com") || videoUrl.contains("youtu.be")) {
            sourceType = "YOUTUBE";
        }

        // Optional thumbnail upload or topic-matched default thumbnail
        String thumbUrl = resolveTopicThumbnail(topic);
        try {
            Part thumbPart = request.getPart("thumbnailFile");
            if (thumbPart != null && thumbPart.getSize() > 0) {
                String thumbName = "thumb_" + System.currentTimeMillis() + ".png";
                String thumbDirPath = getServletContext().getRealPath("/uploads/thumbs");
                if (thumbDirPath != null) {
                    Path tDir = Paths.get(thumbDirPath);
                    Files.createDirectories(tDir);
                    try (InputStream tin = thumbPart.getInputStream()) {
                        Files.copy(tin, tDir.resolve(thumbName), StandardCopyOption.REPLACE_EXISTING);
                    }
                    thumbUrl = "uploads/thumbs/" + thumbName;
                }
            }
        } catch (Exception ignored) {}

        LearningVideo v = new LearningVideo();
        v.setCourseId(courseId);
        v.setTeacherId(teacherId);
        v.setTitle(title.trim());
        v.setTopic(topic.trim());
        v.setLanguage(language.trim());
        v.setDescription(description.trim());
        v.setInstructorName(instructorName.trim());
        v.setDurationLabel(durationLabel);
        v.setDurationSeconds(durationSeconds);
        v.setThumbnailUrl(thumbUrl);
        v.setVideoUrl(videoUrl);
        v.setSourceType(sourceType);

        LearningVideo saved = videoDAO.addVideo(v);

        StringBuilder sb = new StringBuilder();
        sb.append("{\"ok\":true,\"message\":\"Video published to Student Dashboard!\",\"video\":");
        appendVideoJson(sb, saved, request.getContextPath());
        sb.append("}");
        sendJson(response, 200, sb.toString());
    }

    // =====================================================
    // VIEWS, LIKES, COMMENTS & REVIEWS
    // =====================================================
    private void handleIncrementView(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int videoId = parseIntOrDefault(request.getParameter("videoId"), 0);
        if (videoId <= 0) {
            sendJson(response, 400, "{\"ok\":false}");
            return;
        }
        int views = videoDAO.incrementView(videoId);
        sendJson(response, 200, "{\"ok\":true,\"viewsCount\":" + views + "}");
    }

    private void handleToggleLike(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int videoId = parseIntOrDefault(request.getParameter("videoId"), 0);
        int userId = getSessionUserId(request);
        if (videoId <= 0) {
            sendJson(response, 400, "{\"ok\":false}");
            return;
        }
        Map<String, Object> res = videoDAO.toggleLike(videoId, userId);
        sendJson(response, 200, "{\"ok\":true,\"liked\":" + res.get("liked") + ",\"likesCount\":" + res.get("likesCount") + "}");
    }

    private void handleGetComments(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int videoId = parseIntOrDefault(request.getParameter("videoId"), 0);
        List<VideoComment> comments = videoDAO.getCommentsForVideo(videoId);
        StringBuilder sb = new StringBuilder();
        sb.append("{\"ok\":true,\"comments\":[");
        for (int i = 0; i < comments.size(); i++) {
            if (i > 0) sb.append(",");
            appendCommentJson(sb, comments.get(i));
        }
        sb.append("]}");
        sendJson(response, 200, sb.toString());
    }

    private void handleAddComment(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int videoId = parseIntOrDefault(request.getParameter("videoId"), 0);
        int rating = parseIntOrDefault(request.getParameter("rating"), 5);
        String commentText = request.getParameter("commentText");
        if (videoId <= 0 || commentText == null || commentText.trim().isEmpty()) {
            sendJson(response, 400, "{\"ok\":false,\"error\":\"Please write a comment or review.\"}");
            return;
        }
        HttpSession session = request.getSession(false);
        int userId = getSessionUserId(request);
        String userName = session != null && session.getAttribute("userName") != null
                ? String.valueOf(session.getAttribute("userName")) : "Prasanjit Bhakta";
        String userRole = session != null && session.getAttribute("role") != null
                ? String.valueOf(session.getAttribute("role")) : "STUDENT";

        VideoComment saved = videoDAO.addComment(videoId, userId, userName, userRole, rating, commentText.trim());
        LearningVideo updated = videoDAO.getVideoById(videoId, userId);

        StringBuilder sb = new StringBuilder();
        sb.append("{\"ok\":true,\"comment\":");
        appendCommentJson(sb, saved);
        if (updated != null) {
            sb.append(",\"avgRating\":").append(String.format(Locale.US, "%.2f", updated.getAvgRating()));
            sb.append(",\"reviewCount\":").append(updated.getReviewCount());
        }
        sb.append("}");
        sendJson(response, 200, sb.toString());
    }

    private void handleTeacherReviews(HttpServletRequest request, HttpServletResponse response) throws IOException {
        Integer teacherId = parseIntOrNull(request.getParameter("teacherId"));
        List<VideoComment> reviews = videoDAO.getAllReviewsForTeacher(teacherId);
        StringBuilder sb = new StringBuilder();
        sb.append("{\"ok\":true,\"reviews\":[");
        for (int i = 0; i < reviews.size(); i++) {
            if (i > 0) sb.append(",");
            appendCommentJson(sb, reviews.get(i));
        }
        sb.append("]}");
        sendJson(response, 200, sb.toString());
    }

    private void handleReplyComment(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int commentId = parseIntOrDefault(request.getParameter("commentId"), 0);
        String replyText = request.getParameter("replyText");
        if (commentId <= 0 || replyText == null || replyText.trim().isEmpty()) {
            sendJson(response, 400, "{\"ok\":false,\"error\":\"Reply text required\"}");
            return;
        }
        boolean ok = videoDAO.replyToComment(commentId, replyText.trim());
        sendJson(response, 200, "{\"ok\":" + ok + ",\"replyText\":" + jsonStr(replyText.trim()) + "}");
    }

    // =====================================================
    // STUDENT DOUBTS
    // =====================================================
    private void handleSubmitDoubt(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int studentId = getSessionUserId(request);
        HttpSession session = request.getSession(false);
        String studentName = session != null && session.getAttribute("userName") != null
                ? String.valueOf(session.getAttribute("userName")) : "Prasanjit Bhakta";
        String courseName = paramOrDefault(request.getParameter("courseName"), "General Course");
        String doubtText = request.getParameter("doubtText");

        if (doubtText == null || doubtText.trim().isEmpty()) {
            sendJson(response, 400, "{\"ok\":false,\"error\":\"Doubt text cannot be empty\"}");
            return;
        }
        boolean ok = videoDAO.submitDoubt(studentId, studentName, courseName, doubtText.trim());
        sendJson(response, 200, "{\"ok\":" + ok + "}");
    }

    private void handleGetDoubts(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int studentId = getSessionUserId(request);
        List<Map<String, Object>> doubts = videoDAO.getDoubtsForStudent(studentId);
        StringBuilder sb = new StringBuilder("{\"ok\":true,\"doubts\":[");
        for (int i = 0; i < doubts.size(); i++) {
            if (i > 0) sb.append(",");
            Map<String, Object> d = doubts.get(i);
            sb.append("{")
              .append("\"id\":").append(d.get("id")).append(",")
              .append("\"courseName\":").append(jsonStr((String) d.get("courseName"))).append(",")
              .append("\"doubtText\":").append(jsonStr((String) d.get("doubtText"))).append(",")
              .append("\"status\":").append(jsonStr((String) d.get("status"))).append(",")
              .append("\"replyText\":").append(jsonStr((String) d.get("replyText"))).append(",")
              .append("\"createdAt\":").append(jsonStr(String.valueOf(d.get("createdAt"))))
              .append("}");
        }
        sb.append("]}");
        sendJson(response, 200, sb.toString());
    }

    // =====================================================
    // HELPERS
    // =====================================================
    private int getSessionUserId(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("userId") instanceof Integer) {
            return (Integer) session.getAttribute("userId");
        }
        return 1;
    }

    private String resolveTopicThumbnail(String topic) {
        if (topic == null) return "images/video-preview.png";
        String t = topic.toLowerCase();
        if (t.contains("java")) return "images/course-java.jpg";
        if (t.contains("python")) return "images/course-python.jpg";
        if (t.contains("data structure")) return "images/course-data.jpg";
        if (t.contains("ai") || t.contains("ml")) return "images/course-ai.jpg";
        if (t.contains("agri")) return "images/course-agriculture.jpg";
        if (t.contains("web")) return "images/course-web.jpg";
        if (t.contains("database") || t.contains("sql")) return "images/course-database.jpg";
        if (t.contains("cloud")) return "images/course-cloud.jpg";
        if (t.contains("cyber")) return "images/course-cyber.jpg";
        return "images/video-preview.png";
    }

    private void appendVideoJson(StringBuilder sb, LearningVideo v, String ctx) {
        String rawUrl = v.getVideoUrl() != null ? v.getVideoUrl() : "";
        String resolvedUrl = rawUrl;
        if (rawUrl.startsWith("VideoServlet") || rawUrl.startsWith("vedios/") || rawUrl.startsWith("uploads/")) {
            resolvedUrl = ctx + "/" + rawUrl;
        }
        String rawThumb = v.getThumbnailUrl() != null ? v.getThumbnailUrl() : "images/video-preview.png";
        String resolvedThumb = (rawThumb.startsWith("http") || rawThumb.startsWith("/")) ? rawThumb : (ctx + "/" + rawThumb);

        sb.append("{")
          .append("\"id\":").append(v.getId()).append(",")
          .append("\"courseId\":").append(v.getCourseId() != null ? v.getCourseId() : "null").append(",")
          .append("\"teacherId\":").append(v.getTeacherId() != null ? v.getTeacherId() : "null").append(",")
          .append("\"title\":").append(jsonStr(v.getTitle())).append(",")
          .append("\"topic\":").append(jsonStr(v.getTopic())).append(",")
          .append("\"language\":").append(jsonStr(v.getLanguage())).append(",")
          .append("\"description\":").append(jsonStr(v.getDescription())).append(",")
          .append("\"instructorName\":").append(jsonStr(v.getInstructorName())).append(",")
          .append("\"durationLabel\":").append(jsonStr(v.getDurationLabel())).append(",")
          .append("\"durationSeconds\":").append(v.getDurationSeconds()).append(",")
          .append("\"thumbnailUrl\":").append(jsonStr(resolvedThumb)).append(",")
          .append("\"videoUrl\":").append(jsonStr(resolvedUrl)).append(",")
          .append("\"sourceType\":").append(jsonStr(v.getSourceType())).append(",")
          .append("\"viewsCount\":").append(v.getViewsCount()).append(",")
          .append("\"likesCount\":").append(v.getLikesCount()).append(",")
          .append("\"avgRating\":").append(String.format(Locale.US, "%.2f", v.getAvgRating())).append(",")
          .append("\"reviewCount\":").append(v.getReviewCount()).append(",")
          .append("\"likedByCurrentUser\":").append(v.isLikedByCurrentUser()).append(",")
          .append("\"createdAt\":").append(jsonStr(v.getCreatedAt() != null ? v.getCreatedAt().toString() : ""))
          .append("}");
    }

    private void appendCommentJson(StringBuilder sb, VideoComment c) {
        sb.append("{")
          .append("\"id\":").append(c.getId()).append(",")
          .append("\"videoId\":").append(c.getVideoId()).append(",")
          .append("\"videoTitle\":").append(jsonStr(c.getVideoTitle())).append(",")
          .append("\"videoTopic\":").append(jsonStr(c.getVideoTopic())).append(",")
          .append("\"videoLanguage\":").append(jsonStr(c.getVideoLanguage())).append(",")
          .append("\"userId\":").append(c.getUserId()).append(",")
          .append("\"userName\":").append(jsonStr(c.getUserName())).append(",")
          .append("\"userRole\":").append(jsonStr(c.getUserRole())).append(",")
          .append("\"rating\":").append(c.getRating()).append(",")
          .append("\"commentText\":").append(jsonStr(c.getCommentText())).append(",")
          .append("\"teacherReply\":").append(jsonStr(c.getTeacherReply())).append(",")
          .append("\"createdAt\":").append(jsonStr(c.getCreatedAt() != null ? c.getCreatedAt().toString() : "Just now"))
          .append("}");
    }

    private void sendJson(HttpServletResponse response, int status, String json) throws IOException {
        response.setStatus(status);
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        PrintWriter out = response.getWriter();
        out.print(json);
        out.flush();
    }

    private static String jsonStr(String s) {
        if (s == null) return "null";
        StringBuilder sb = new StringBuilder("\"");
        for (int i = 0; i < s.length(); i++) {
            char ch = s.charAt(i);
            switch (ch) {
                case '"': sb.append("\\\""); break;
                case '\\': sb.append("\\\\"); break;
                case '\b': sb.append("\\b"); break;
                case '\f': sb.append("\\f"); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                default:
                    if (ch < 0x20) sb.append(String.format("\\u%04x", (int) ch));
                    else sb.append(ch);
            }
        }
        sb.append("\"");
        return sb.toString();
    }

    private static String paramOrDefault(String val, String def) {
        return (val != null && !val.trim().isEmpty()) ? val.trim() : def;
    }

    private static Integer parseIntOrNull(String val) {
        if (val == null || val.trim().isEmpty()) return null;
        try { return Integer.parseInt(val.trim()); } catch (NumberFormatException e) { return null; }
    }

    private static int parseIntOrDefault(String val, int def) {
        if (val == null || val.trim().isEmpty()) return def;
        try { return Integer.parseInt(val.trim()); } catch (NumberFormatException e) { return def; }
    }
}
