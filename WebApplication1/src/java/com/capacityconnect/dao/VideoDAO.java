package com.capacityconnect.dao;

import com.capacityconnect.db.DBConnection;
import com.capacityconnect.model.LearningVideo;
import com.capacityconnect.model.VideoComment;

import java.sql.*;
import java.util.*;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * Data Access Object for Learning Videos (120+ multi-topic, multi-language library),
 * Teacher-recorded video uploads, YouTube-style views/likes, Student 5-star reviews/comments,
 * Teacher replies, User Preferences, and Student Doubts.
 *
 * Includes automatic table bootstrap and resilient fallback cache if MySQL is unavailable.
 */
public class VideoDAO {

    private static final AtomicBoolean INITIALIZED = new AtomicBoolean(false);
    private static final List<LearningVideo> MEMORY_VIDEOS = new CopyOnWriteArrayList<>();
    private static final List<VideoComment> MEMORY_COMMENTS = new CopyOnWriteArrayList<>();
    private static final Map<Integer, Map<String, String>> MEMORY_PREFS = Collections.synchronizedMap(new HashMap<>());
    private static final Map<String, Set<Integer>> MEMORY_LIKES = Collections.synchronizedMap(new HashMap<>());
    private static final List<Map<String, Object>> MEMORY_DOUBTS = new CopyOnWriteArrayList<>();
    private static final AtomicInteger MEM_VIDEO_SEQ = new AtomicInteger(1000);
    private static final AtomicInteger MEM_COMMENT_SEQ = new AtomicInteger(5000);
    private static final AtomicInteger MEM_DOUBT_SEQ = new AtomicInteger(100);

    public VideoDAO() {
        ensureInitialized();
    }

    private void ensureInitialized() {
        if (INITIALIZED.get()) {
            return;
        }
        synchronized (VideoDAO.class) {
            if (INITIALIZED.get()) {
                return;
            }
            List<LearningVideo> seedVideos = buildSeedCatalog();
            MEMORY_VIDEOS.clear();
            MEMORY_VIDEOS.addAll(seedVideos);

            List<VideoComment> seedComments = buildSeedComments(seedVideos);
            MEMORY_COMMENTS.clear();
            MEMORY_COMMENTS.addAll(seedComments);

            try (Connection con = DBConnection.getConnection()) {
                if (con != null) {
                    bootstrapSchema(con);
                    seedDatabaseIfNeeded(con, seedVideos, seedComments);
                }
            } catch (Exception e) {
                System.err.println("VideoDAO DB bootstrap fallback active: " + e.getMessage());
            }
            INITIALIZED.set(true);
        }
    }

    private void bootstrapSchema(Connection con) throws SQLException {
        try (Statement st = con.createStatement()) {
            st.execute("CREATE TABLE IF NOT EXISTS learning_videos ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "course_id INT NULL,"
                    + "teacher_id INT NULL,"
                    + "title VARCHAR(255) NOT NULL,"
                    + "topic VARCHAR(100) NOT NULL,"
                    + "language VARCHAR(30) NOT NULL DEFAULT 'English',"
                    + "description TEXT,"
                    + "instructor_name VARCHAR(120) DEFAULT 'Capacity Connect Faculty',"
                    + "duration_label VARCHAR(20) DEFAULT '12:45',"
                    + "duration_seconds INT DEFAULT 765,"
                    + "thumbnail_url VARCHAR(500),"
                    + "video_url VARCHAR(500) NOT NULL,"
                    + "source_type VARCHAR(30) DEFAULT 'CURATED',"
                    + "views_count INT DEFAULT 0,"
                    + "likes_count INT DEFAULT 0,"
                    + "avg_rating DECIMAL(3,2) DEFAULT 4.80,"
                    + "review_count INT DEFAULT 0,"
                    + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
                    + ")");

            st.execute("CREATE TABLE IF NOT EXISTS video_comments ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "video_id INT NOT NULL,"
                    + "user_id INT NOT NULL,"
                    + "user_name VARCHAR(120) NOT NULL,"
                    + "user_role VARCHAR(20) NOT NULL DEFAULT 'STUDENT',"
                    + "rating INT NOT NULL DEFAULT 5,"
                    + "comment_text TEXT NOT NULL,"
                    + "teacher_reply TEXT NULL,"
                    + "replied_at TIMESTAMP NULL,"
                    + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                    + "CONSTRAINT fk_comment_video_auto FOREIGN KEY (video_id) REFERENCES learning_videos(id) ON DELETE CASCADE ON UPDATE CASCADE"
                    + ")");

            st.execute("CREATE TABLE IF NOT EXISTS video_likes ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "video_id INT NOT NULL,"
                    + "user_id INT NOT NULL,"
                    + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                    + "UNIQUE KEY unique_video_like_auto (video_id, user_id)"
                    + ")");

            st.execute("CREATE TABLE IF NOT EXISTS user_preferences ("
                    + "user_id INT PRIMARY KEY,"
                    + "ui_language VARCHAR(20) DEFAULT 'en',"
                    + "video_language VARCHAR(30) DEFAULT 'All',"
                    + "updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP"
                    + ")");

            st.execute("CREATE TABLE IF NOT EXISTS student_doubts ("
                    + "id INT AUTO_INCREMENT PRIMARY KEY,"
                    + "student_id INT NOT NULL,"
                    + "student_name VARCHAR(120),"
                    + "course_name VARCHAR(150) DEFAULT 'General Course',"
                    + "doubt_text TEXT NOT NULL,"
                    + "status VARCHAR(30) DEFAULT 'OPEN',"
                    + "reply_text TEXT NULL,"
                    + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
                    + ")");
        }
    }

    private void seedDatabaseIfNeeded(Connection con, List<LearningVideo> seeds, List<VideoComment> seedComments) throws SQLException {
        int existing = 0;
        try (PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM learning_videos");
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                existing = rs.getInt(1);
            }
        }
        if (existing >= 100) {
            return;
        }

        String insertSql = "INSERT INTO learning_videos "
                + "(course_id, teacher_id, title, topic, language, description, instructor_name, "
                + "duration_label, duration_seconds, thumbnail_url, video_url, source_type, "
                + "views_count, likes_count, avg_rating, review_count) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        con.setAutoCommit(false);
        try (PreparedStatement ps = con.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
            for (LearningVideo v : seeds) {
                if (v.getCourseId() != null) ps.setInt(1, v.getCourseId());
                else ps.setNull(1, Types.INTEGER);
                if (v.getTeacherId() != null) ps.setInt(2, v.getTeacherId());
                else ps.setNull(2, Types.INTEGER);
                ps.setString(3, v.getTitle());
                ps.setString(4, v.getTopic());
                ps.setString(5, v.getLanguage());
                ps.setString(6, v.getDescription());
                ps.setString(7, v.getInstructorName());
                ps.setString(8, v.getDurationLabel());
                ps.setInt(9, v.getDurationSeconds());
                ps.setString(10, v.getThumbnailUrl());
                ps.setString(11, v.getVideoUrl());
                ps.setString(12, v.getSourceType());
                ps.setInt(13, v.getViewsCount());
                ps.setInt(14, v.getLikesCount());
                ps.setDouble(15, v.getAvgRating());
                ps.setInt(16, v.getReviewCount());
                ps.addBatch();
            }
            ps.executeBatch();
            con.commit();
        } catch (SQLException ex) {
            con.rollback();
            throw ex;
        } finally {
            con.setAutoCommit(true);
        }

        // Seed starter comments if empty
        int commentCount = 0;
        try (PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM video_comments");
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) commentCount = rs.getInt(1);
        }
        if (commentCount == 0) {
            List<Integer> firstIds = new ArrayList<>();
            try (PreparedStatement ps = con.prepareStatement("SELECT id FROM learning_videos ORDER BY id ASC LIMIT 12");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) firstIds.add(rs.getInt(1));
            }
            if (!firstIds.isEmpty()) {
                String cSql = "INSERT INTO video_comments (video_id, user_id, user_name, user_role, rating, comment_text, teacher_reply) VALUES (?, ?, ?, ?, ?, ?, ?)";
                try (PreparedStatement ps = con.prepareStatement(cSql)) {
                    for (int i = 0; i < Math.min(seedComments.size(), firstIds.size()); i++) {
                        VideoComment c = seedComments.get(i);
                        ps.setInt(1, firstIds.get(i));
                        ps.setInt(2, c.getUserId());
                        ps.setString(3, c.getUserName());
                        ps.setString(4, "STUDENT");
                        ps.setInt(5, c.getRating());
                        ps.setString(6, c.getCommentText());
                        ps.setString(7, c.getTeacherReply());
                        ps.addBatch();
                    }
                    ps.executeBatch();
                }
            }
        }
    }

    // =====================================================
    // QUERY VIDEOS (WITH TOPIC, LANGUAGE, SEARCH, TEACHER)
    // =====================================================
    public List<LearningVideo> getVideos(String query, String topic, String language, Integer teacherId, int currentUserId) {
        List<LearningVideo> results = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT lv.*, EXISTS(SELECT 1 FROM video_likes vl WHERE vl.video_id = lv.id AND vl.user_id = ?) AS is_liked "
                + "FROM learning_videos lv WHERE 1=1 "
        );
        List<Object> params = new ArrayList<>();
        params.add(currentUserId);

        if (topic != null && !topic.trim().isEmpty() && !"All".equalsIgnoreCase(topic.trim())) {
            sql.append("AND LOWER(lv.topic) = LOWER(?) ");
            params.add(topic.trim());
        }
        if (language != null && !language.trim().isEmpty() && !"All".equalsIgnoreCase(language.trim())) {
            sql.append("AND LOWER(lv.language) = LOWER(?) ");
            params.add(language.trim());
        }
        if (teacherId != null && teacherId > 0) {
            sql.append("AND lv.teacher_id = ? ");
            params.add(teacherId);
        }
        if (query != null && !query.trim().isEmpty()) {
            String[] words = query.trim().split("\\s+");
            for (String w : words) {
                sql.append("AND (LOWER(lv.title) LIKE ? OR LOWER(lv.topic) LIKE ? OR LOWER(lv.description) LIKE ? OR LOWER(lv.language) LIKE ? OR LOWER(lv.instructor_name) LIKE ?) ");
                String like = "%" + w.toLowerCase() + "%";
                params.add(like);
                params.add(like);
                params.add(like);
                params.add(like);
                params.add(like);
            }
        }

        sql.append("ORDER BY CASE WHEN lv.source_type IN ('TEACHER_RECORDED','UPLOADED') THEN 0 "
                + "WHEN lv.source_type = 'YOUTUBE' THEN 1 ELSE 2 END, "
                + "lv.created_at DESC, lv.views_count DESC, lv.id ASC");

        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                try (PreparedStatement ps = con.prepareStatement(sql.toString())) {
                    for (int i = 0; i < params.size(); i++) {
                        ps.setObject(i + 1, params.get(i));
                    }
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            results.add(mapVideoRow(rs));
                        }
                    }
                }
                return results;
            }
        } catch (Exception e) {
            System.err.println("getVideos DB error, using memory store: " + e.getMessage());
        }

        // Memory fallback
        String qLower = query != null ? query.trim().toLowerCase() : "";
        for (LearningVideo v : MEMORY_VIDEOS) {
            if (topic != null && !"All".equalsIgnoreCase(topic.trim()) && !v.getTopic().equalsIgnoreCase(topic.trim())) continue;
            if (language != null && !"All".equalsIgnoreCase(language.trim()) && !v.getLanguage().equalsIgnoreCase(language.trim())) continue;
            if (teacherId != null && teacherId > 0 && (v.getTeacherId() == null || !v.getTeacherId().equals(teacherId))) continue;
            if (!qLower.isEmpty()) {
                String hay = (v.getTitle() + " " + v.getTopic() + " " + v.getDescription() + " " + v.getLanguage() + " " + v.getInstructorName()).toLowerCase();
                boolean allMatch = true;
                for (String w : qLower.split("\\s+")) {
                    if (!hay.contains(w)) { allMatch = false; break; }
                }
                if (!allMatch) continue;
            }
            Set<Integer> likers = MEMORY_LIKES.get("v" + v.getId());
            v.setLikedByCurrentUser(likers != null && likers.contains(currentUserId));
            results.add(v);
        }
        results.sort((a, b) -> {
            int aRank = sourceRank(a.getSourceType());
            int bRank = sourceRank(b.getSourceType());
            if (aRank != bRank) return Integer.compare(aRank, bRank);
            return Integer.compare(b.getId(), a.getId());
        });
        return results;
    }

    private static int sourceRank(String sourceType) {
        if ("TEACHER_RECORDED".equals(sourceType) || "UPLOADED".equals(sourceType)) return 0;
        if ("YOUTUBE".equals(sourceType)) return 1;
        return 2;
    }

    /**
     * Upserts fetched YouTube videos by videoUrl so each real YouTube video gets a persistent,
     * unique database/memory ID (enabling likes, view counts, 5-star reviews, and comments)
     * without creating duplicates across repeated searches.
     */
    public List<LearningVideo> upsertYouTubeVideos(List<LearningVideo> ytVideos, int currentUserId) {
        if (ytVideos == null || ytVideos.isEmpty()) {
            return Collections.emptyList();
        }
        List<LearningVideo> resolved = new ArrayList<>();
        Set<String> seenUrls = new LinkedHashSet<>();

        try (Connection con = DBConnection.getConnection()) {
            for (LearningVideo v : ytVideos) {
                if (v == null || v.getVideoUrl() == null || v.getVideoUrl().trim().isEmpty()) continue;
                String url = clip(v.getVideoUrl().trim(), 490);
                if (!seenUrls.add(url)) continue;

                LearningVideo stored = upsertSingleYouTubeVideo(con, v, url, currentUserId);
                if (stored != null) {
                    resolved.add(stored);
                }
            }
        } catch (Exception e) {
            System.err.println("upsertYouTubeVideos DB error: " + e.getMessage());
        }
        return resolved;
    }

    private LearningVideo upsertSingleYouTubeVideo(Connection con, LearningVideo v, String url, int currentUserId) {
        String title = clip(v.getTitle(), 250);
        String topic = clip(v.getTopic() != null ? v.getTopic() : "Technology", 95);
        String language = clip(v.getLanguage() != null ? v.getLanguage() : "English", 28);
        String desc = v.getDescription() != null ? v.getDescription() : "";
        String instructor = clip(v.getInstructorName() != null ? v.getInstructorName() : "YouTube Educator", 115);
        String durLabel = clip(v.getDurationLabel() != null ? v.getDurationLabel() : "15:00", 18);
        int durSec = v.getDurationSeconds() > 0 ? v.getDurationSeconds() : 900;
        String thumb = clip(v.getThumbnailUrl() != null ? v.getThumbnailUrl() : "images/video-preview.png", 490);
        int views = Math.max(0, v.getViewsCount());
        int likes = Math.max(0, v.getLikesCount());
        double avgRating = v.getAvgRating() > 0 ? v.getAvgRating() : 4.85;

        if (con != null) {
            try {
                String findSql = "SELECT lv.*, EXISTS(SELECT 1 FROM video_likes vl WHERE vl.video_id = lv.id AND vl.user_id = ?) AS is_liked "
                        + "FROM learning_videos lv WHERE lv.video_url = ? LIMIT 1";
                try (PreparedStatement ps = con.prepareStatement(findSql)) {
                    ps.setInt(1, currentUserId);
                    ps.setString(2, url);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            return mapVideoRow(rs);
                        }
                    }
                }

                String insertSql = "INSERT INTO learning_videos "
                        + "(course_id, teacher_id, title, topic, language, description, instructor_name, "
                        + "duration_label, duration_seconds, thumbnail_url, video_url, source_type, "
                        + "views_count, likes_count, avg_rating, review_count) "
                        + "VALUES (NULL, NULL, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'YOUTUBE', ?, ?, ?, 0)";
                try (PreparedStatement ps = con.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
                    ps.setString(1, title);
                    ps.setString(2, topic);
                    ps.setString(3, language);
                    ps.setString(4, desc);
                    ps.setString(5, instructor);
                    ps.setString(6, durLabel);
                    ps.setInt(7, durSec);
                    ps.setString(8, thumb);
                    ps.setString(9, url);
                    ps.setInt(10, views);
                    ps.setInt(11, likes);
                    ps.setDouble(12, avgRating);
                    ps.executeUpdate();
                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        if (rs.next()) {
                            v.setId(rs.getInt(1));
                        }
                    }
                }
                v.setTitle(title);
                v.setTopic(topic);
                v.setLanguage(language);
                v.setInstructorName(instructor);
                v.setDurationLabel(durLabel);
                v.setDurationSeconds(durSec);
                v.setThumbnailUrl(thumb);
                v.setVideoUrl(url);
                v.setSourceType("YOUTUBE");
                if (v.getCreatedAt() == null) {
                    v.setCreatedAt(new Timestamp(System.currentTimeMillis()));
                }
                return v;
            } catch (Exception e) {
                System.err.println("upsertSingleYouTubeVideo DB error, using memory store: " + e.getMessage());
            }
        }

        synchronized (MEMORY_VIDEOS) {
            for (LearningVideo existing : MEMORY_VIDEOS) {
                if (url.equals(existing.getVideoUrl())) {
                    Set<Integer> likers = MEMORY_LIKES.get("v" + existing.getId());
                    existing.setLikedByCurrentUser(likers != null && likers.contains(currentUserId));
                    return existing;
                }
            }
            v.setId(MEM_VIDEO_SEQ.incrementAndGet());
            v.setTitle(title);
            v.setTopic(topic);
            v.setLanguage(language);
            v.setInstructorName(instructor);
            v.setDurationLabel(durLabel);
            v.setDurationSeconds(durSec);
            v.setThumbnailUrl(thumb);
            v.setVideoUrl(url);
            v.setSourceType("YOUTUBE");
            if (v.getCreatedAt() == null) {
                v.setCreatedAt(new Timestamp(System.currentTimeMillis()));
            }
            MEMORY_VIDEOS.add(0, v);
            return v;
        }
    }

    private static String clip(String val, int maxLen) {
        if (val == null) return "";
        String trimmed = val.trim();
        return trimmed.length() > maxLen ? trimmed.substring(0, maxLen) : trimmed;
    }

    public LearningVideo getVideoById(int videoId, int currentUserId) {
        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                String sql = "SELECT lv.*, EXISTS(SELECT 1 FROM video_likes vl WHERE vl.video_id = lv.id AND vl.user_id = ?) AS is_liked "
                        + "FROM learning_videos lv WHERE lv.id = ?";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, currentUserId);
                    ps.setInt(2, videoId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) return mapVideoRow(rs);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        for (LearningVideo v : MEMORY_VIDEOS) {
            if (v.getId() == videoId) return v;
        }
        return null;
    }

    // =====================================================
    // INSERT NEW TEACHER-RECORDED / UPLOADED VIDEO
    // =====================================================
    public LearningVideo addVideo(LearningVideo video) {
        if (video.getCreatedAt() == null) {
            video.setCreatedAt(new Timestamp(System.currentTimeMillis()));
        }
        if (video.getAvgRating() <= 0) video.setAvgRating(5.0);

        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                String sql = "INSERT INTO learning_videos "
                        + "(course_id, teacher_id, title, topic, language, description, instructor_name, "
                        + "duration_label, duration_seconds, thumbnail_url, video_url, source_type, views_count, likes_count, avg_rating, review_count) "
                        + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, 0, 5.00, 0)";
                try (PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                    if (video.getCourseId() != null && video.getCourseId() > 0) ps.setInt(1, video.getCourseId());
                    else ps.setNull(1, Types.INTEGER);
                    if (video.getTeacherId() != null && video.getTeacherId() > 0) ps.setInt(2, video.getTeacherId());
                    else ps.setNull(2, Types.INTEGER);
                    ps.setString(3, video.getTitle());
                    ps.setString(4, video.getTopic());
                    ps.setString(5, video.getLanguage());
                    ps.setString(6, video.getDescription());
                    ps.setString(7, video.getInstructorName());
                    ps.setString(8, video.getDurationLabel());
                    ps.setInt(9, video.getDurationSeconds());
                    ps.setString(10, video.getThumbnailUrl());
                    ps.setString(11, video.getVideoUrl());
                    ps.setString(12, video.getSourceType());
                    ps.executeUpdate();
                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        if (rs.next()) {
                            video.setId(rs.getInt(1));
                        }
                    }
                }
                // Also sync into course_videos if linked to a course
                if (video.getCourseId() != null && video.getCourseId() > 0) {
                    try (PreparedStatement ps2 = con.prepareStatement(
                            "INSERT INTO course_videos (course_id, title, video_url) VALUES (?, ?, ?)")) {
                        ps2.setInt(1, video.getCourseId());
                        ps2.setString(2, video.getTitle() + " (" + video.getLanguage() + ")");
                        ps2.setString(3, video.getVideoUrl());
                        ps2.executeUpdate();
                    } catch (Exception ignored) {}
                }
                return video;
            }
        } catch (Exception e) {
            System.err.println("addVideo DB error, storing in memory: " + e.getMessage());
        }

        video.setId(MEM_VIDEO_SEQ.incrementAndGet());
        MEMORY_VIDEOS.add(0, video);
        return video;
    }

    // =====================================================
    // INCREMENT VIEWS & TOGGLE LIKES
    // =====================================================
    public int incrementView(int videoId) {
        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                try (PreparedStatement ps = con.prepareStatement("UPDATE learning_videos SET views_count = views_count + 1 WHERE id = ?")) {
                    ps.setInt(1, videoId);
                    ps.executeUpdate();
                }
                try (PreparedStatement ps = con.prepareStatement("SELECT views_count FROM learning_videos WHERE id = ?")) {
                    ps.setInt(1, videoId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) return rs.getInt(1);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        for (LearningVideo v : MEMORY_VIDEOS) {
            if (v.getId() == videoId) {
                v.setViewsCount(v.getViewsCount() + 1);
                return v.getViewsCount();
            }
        }
        return 1;
    }

    public Map<String, Object> toggleLike(int videoId, int userId) {
        Map<String, Object> out = new HashMap<>();
        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                boolean exists = false;
                try (PreparedStatement ps = con.prepareStatement("SELECT id FROM video_likes WHERE video_id = ? AND user_id = ?")) {
                    ps.setInt(1, videoId);
                    ps.setInt(2, userId);
                    try (ResultSet rs = ps.executeQuery()) {
                        exists = rs.next();
                    }
                }
                if (exists) {
                    try (PreparedStatement ps = con.prepareStatement("DELETE FROM video_likes WHERE video_id = ? AND user_id = ?")) {
                        ps.setInt(1, videoId);
                        ps.setInt(2, userId);
                        ps.executeUpdate();
                    }
                    try (PreparedStatement ps = con.prepareStatement("UPDATE learning_videos SET likes_count = GREATEST(0, likes_count - 1) WHERE id = ?")) {
                        ps.setInt(1, videoId);
                        ps.executeUpdate();
                    }
                } else {
                    try (PreparedStatement ps = con.prepareStatement("INSERT INTO video_likes (video_id, user_id) VALUES (?, ?)")) {
                        ps.setInt(1, videoId);
                        ps.setInt(2, userId);
                        ps.executeUpdate();
                    }
                    try (PreparedStatement ps = con.prepareStatement("UPDATE learning_videos SET likes_count = likes_count + 1 WHERE id = ?")) {
                        ps.setInt(1, videoId);
                        ps.executeUpdate();
                    }
                }
                int count = 0;
                try (PreparedStatement ps = con.prepareStatement("SELECT likes_count FROM learning_videos WHERE id = ?")) {
                    ps.setInt(1, videoId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) count = rs.getInt(1);
                    }
                }
                out.put("liked", !exists);
                out.put("likesCount", count);
                return out;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        Set<Integer> set = MEMORY_LIKES.computeIfAbsent("v" + videoId, k -> Collections.synchronizedSet(new HashSet<>()));
        boolean liked;
        if (set.contains(userId)) {
            set.remove(userId);
            liked = false;
        } else {
            set.add(userId);
            liked = true;
        }
        int likes = 0;
        for (LearningVideo v : MEMORY_VIDEOS) {
            if (v.getId() == videoId) {
                v.setLikesCount(Math.max(0, v.getLikesCount() + (liked ? 1 : -1)));
                likes = v.getLikesCount();
                break;
            }
        }
        out.put("liked", liked);
        out.put("likesCount", likes);
        return out;
    }

    // =====================================================
    // COMMENTS & 5-STAR REVIEWS + TEACHER REPLIES
    // =====================================================
    public List<VideoComment> getCommentsForVideo(int videoId) {
        List<VideoComment> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                String sql = "SELECT vc.*, lv.title AS video_title, lv.topic AS video_topic, lv.language AS video_language "
                        + "FROM video_comments vc INNER JOIN learning_videos lv ON vc.video_id = lv.id "
                        + "WHERE vc.video_id = ? ORDER BY vc.created_at DESC, vc.id DESC";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, videoId);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) list.add(mapCommentRow(rs));
                    }
                }
                return list;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        for (VideoComment c : MEMORY_COMMENTS) {
            if (c.getVideoId() == videoId) list.add(c);
        }
        return list;
    }

    public List<VideoComment> getAllReviewsForTeacher(Integer teacherId) {
        List<VideoComment> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                String sql = "SELECT vc.*, lv.title AS video_title, lv.topic AS video_topic, lv.language AS video_language "
                        + "FROM video_comments vc INNER JOIN learning_videos lv ON vc.video_id = lv.id "
                        + (teacherId != null && teacherId > 0 ? "WHERE (lv.teacher_id = ? OR lv.teacher_id IS NULL) " : "")
                        + "ORDER BY vc.created_at DESC, vc.id DESC LIMIT 100";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    if (teacherId != null && teacherId > 0) ps.setInt(1, teacherId);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) list.add(mapCommentRow(rs));
                    }
                }
                return list;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        list.addAll(MEMORY_COMMENTS);
        return list;
    }

    public VideoComment addComment(int videoId, int userId, String userName, String userRole, int rating, String commentText) {
        int safeRating = Math.min(5, Math.max(1, rating));
        VideoComment c = new VideoComment();
        c.setVideoId(videoId);
        c.setUserId(userId);
        c.setUserName(userName != null && !userName.trim().isEmpty() ? userName.trim() : "Student");
        c.setUserRole(userRole != null ? userRole : "STUDENT");
        c.setRating(safeRating);
        c.setCommentText(commentText);
        c.setCreatedAt(new Timestamp(System.currentTimeMillis()));

        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                String sql = "INSERT INTO video_comments (video_id, user_id, user_name, user_role, rating, comment_text) VALUES (?, ?, ?, ?, ?, ?)";
                try (PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                    ps.setInt(1, videoId);
                    ps.setInt(2, userId);
                    ps.setString(3, c.getUserName());
                    ps.setString(4, c.getUserRole());
                    ps.setInt(5, safeRating);
                    ps.setString(6, commentText);
                    ps.executeUpdate();
                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        if (rs.next()) c.setId(rs.getInt(1));
                    }
                }
                // Recalculate rating
                String aggSql = "UPDATE learning_videos SET "
                        + "review_count = (SELECT COUNT(*) FROM video_comments WHERE video_id = ?), "
                        + "avg_rating = COALESCE((SELECT AVG(rating) FROM video_comments WHERE video_id = ?), 4.8) "
                        + "WHERE id = ?";
                try (PreparedStatement ps = con.prepareStatement(aggSql)) {
                    ps.setInt(1, videoId);
                    ps.setInt(2, videoId);
                    ps.setInt(3, videoId);
                    ps.executeUpdate();
                }
                return c;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        c.setId(MEM_COMMENT_SEQ.incrementAndGet());
        MEMORY_COMMENTS.add(0, c);
        return c;
    }

    public boolean replyToComment(int commentId, String replyText) {
        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                String sql = "UPDATE video_comments SET teacher_reply = ?, replied_at = CURRENT_TIMESTAMP WHERE id = ?";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setString(1, replyText);
                    ps.setInt(2, commentId);
                    return ps.executeUpdate() > 0;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        for (VideoComment c : MEMORY_COMMENTS) {
            if (c.getId() == commentId) {
                c.setTeacherReply(replyText);
                c.setRepliedAt(new Timestamp(System.currentTimeMillis()));
                return true;
            }
        }
        return false;
    }

    // =====================================================
    // USER LANGUAGE PREFERENCES
    // =====================================================
    public Map<String, String> getPreferences(int userId) {
        Map<String, String> prefs = new HashMap<>();
        prefs.put("uiLanguage", "en");
        prefs.put("videoLanguage", "All");
        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                try (PreparedStatement ps = con.prepareStatement("SELECT ui_language, video_language FROM user_preferences WHERE user_id = ?")) {
                    ps.setInt(1, userId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            prefs.put("uiLanguage", rs.getString("ui_language"));
                            prefs.put("videoLanguage", rs.getString("video_language"));
                            return prefs;
                        }
                    }
                }
            }
        } catch (Exception ignored) {}
        if (MEMORY_PREFS.containsKey(userId)) {
            return new HashMap<>(MEMORY_PREFS.get(userId));
        }
        return prefs;
    }

    public void savePreferences(int userId, String uiLanguage, String videoLanguage) {
        String safeUi = (uiLanguage != null && !uiLanguage.trim().isEmpty()) ? uiLanguage.trim() : "en";
        String safeVid = (videoLanguage != null && !videoLanguage.trim().isEmpty()) ? videoLanguage.trim() : "All";

        Map<String, String> map = new HashMap<>();
        map.put("uiLanguage", safeUi);
        map.put("videoLanguage", safeVid);
        MEMORY_PREFS.put(userId, map);

        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                String sql = "INSERT INTO user_preferences (user_id, ui_language, video_language) VALUES (?, ?, ?) "
                        + "ON DUPLICATE KEY UPDATE ui_language = VALUES(ui_language), video_language = VALUES(video_language)";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, userId);
                    ps.setString(2, safeUi);
                    ps.setString(3, safeVid);
                    ps.executeUpdate();
                }
            }
        } catch (Exception ignored) {}
    }

    // =====================================================
    // STUDENT DOUBTS
    // =====================================================
    public boolean submitDoubt(int studentId, String studentName, String courseName, String doubtText) {
        Map<String, Object> item = new HashMap<>();
        item.put("id", MEM_DOUBT_SEQ.incrementAndGet());
        item.put("studentId", studentId);
        item.put("studentName", studentName);
        item.put("courseName", courseName != null && !courseName.isEmpty() ? courseName : "General Course");
        item.put("doubtText", doubtText);
        item.put("status", "OPEN");
        item.put("replyText", null);
        item.put("createdAt", new Timestamp(System.currentTimeMillis()).toString());
        MEMORY_DOUBTS.add(0, item);

        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                try (PreparedStatement ps = con.prepareStatement(
                        "INSERT INTO student_doubts (student_id, student_name, course_name, doubt_text) VALUES (?, ?, ?, ?)")) {
                    ps.setInt(1, studentId);
                    ps.setString(2, studentName);
                    ps.setString(3, (String) item.get("courseName"));
                    ps.setString(4, doubtText);
                    return ps.executeUpdate() > 0;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return true;
    }

    public List<Map<String, Object>> getDoubtsForStudent(int studentId) {
        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                try (PreparedStatement ps = con.prepareStatement(
                        "SELECT * FROM student_doubts WHERE student_id = ? ORDER BY created_at DESC, id DESC")) {
                    ps.setInt(1, studentId);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            Map<String, Object> row = new HashMap<>();
                            row.put("id", rs.getInt("id"));
                            row.put("studentId", rs.getInt("student_id"));
                            row.put("studentName", rs.getString("student_name"));
                            row.put("courseName", rs.getString("course_name"));
                            row.put("doubtText", rs.getString("doubt_text"));
                            row.put("status", rs.getString("status"));
                            row.put("replyText", rs.getString("reply_text"));
                            Timestamp ts = rs.getTimestamp("created_at");
                            row.put("createdAt", ts != null ? ts.toString() : "Just now");
                            list.add(row);
                        }
                    }
                }
                return list;
            }
        } catch (Exception ignored) {}
        for (Map<String, Object> d : MEMORY_DOUBTS) {
            if (Integer.valueOf(studentId).equals(d.get("studentId"))) {
                list.add(d);
            }
        }
        return list;
    }

    // =====================================================
    // MAPPERS
    // =====================================================
    private LearningVideo mapVideoRow(ResultSet rs) throws SQLException {
        LearningVideo v = new LearningVideo();
        v.setId(rs.getInt("id"));
        int cid = rs.getInt("course_id");
        v.setCourseId(rs.wasNull() ? null : cid);
        int tid = rs.getInt("teacher_id");
        v.setTeacherId(rs.wasNull() ? null : tid);
        v.setTitle(rs.getString("title"));
        v.setTopic(rs.getString("topic"));
        v.setLanguage(rs.getString("language"));
        v.setDescription(rs.getString("description"));
        v.setInstructorName(rs.getString("instructor_name"));
        v.setDurationLabel(rs.getString("duration_label"));
        v.setDurationSeconds(rs.getInt("duration_seconds"));
        v.setThumbnailUrl(rs.getString("thumbnail_url"));
        v.setVideoUrl(rs.getString("video_url"));
        v.setSourceType(rs.getString("source_type"));
        v.setViewsCount(rs.getInt("views_count"));
        v.setLikesCount(rs.getInt("likes_count"));
        v.setAvgRating(rs.getDouble("avg_rating"));
        v.setReviewCount(rs.getInt("review_count"));
        v.setCreatedAt(rs.getTimestamp("created_at"));
        try {
            v.setLikedByCurrentUser(rs.getBoolean("is_liked"));
        } catch (SQLException ignored) {}
        return v;
    }

    private VideoComment mapCommentRow(ResultSet rs) throws SQLException {
        VideoComment c = new VideoComment();
        c.setId(rs.getInt("id"));
        c.setVideoId(rs.getInt("video_id"));
        try { c.setVideoTitle(rs.getString("video_title")); } catch (SQLException ignored) {}
        try { c.setVideoTopic(rs.getString("video_topic")); } catch (SQLException ignored) {}
        try { c.setVideoLanguage(rs.getString("video_language")); } catch (SQLException ignored) {}
        c.setUserId(rs.getInt("user_id"));
        c.setUserName(rs.getString("user_name"));
        c.setUserRole(rs.getString("user_role"));
        c.setRating(rs.getInt("rating"));
        c.setCommentText(rs.getString("comment_text"));
        c.setTeacherReply(rs.getString("teacher_reply"));
        c.setRepliedAt(rs.getTimestamp("replied_at"));
        c.setCreatedAt(rs.getTimestamp("created_at"));
        return c;
    }

    // =====================================================
    // 125+ MULTI-TOPIC, MULTI-LANGUAGE SEED CATALOG
    // =====================================================
    private List<LearningVideo> buildSeedCatalog() {
        List<LearningVideo> list = new ArrayList<>();
        int id = 1;

        // 1. JAVA (15 videos across English, Bengali, Hindi)
        String[][] javaTopics = {
            {"Java Programming for Beginners: JVM & Syntax", "Master JVM memory architecture, variables, control flow, and your first compiled Java program.", "12:45", "765", "Devkumer Das", "images/course-java.jpg"},
            {"Object-Oriented Programming in Java (OOP Mastery)", "Deep dive into encapsulation, inheritance, polymorphism, interfaces, and SOLID design.", "18:20", "1100", "Devkumer Das", "images/banner-java.jpg"},
            {"Java Collections Framework & Stream API", "ArrayList, HashMap internals, Lambda expressions, and functional Stream pipelines.", "22:10", "1330", "Devkumer Das", "images/course-java.jpg"},
            {"Multithreading, Executors & Virtual Threads", "Concurrent programming with thread pools, CompletableFuture, and Java 21 virtual threads.", "24:05", "1445", "Devkumer Das", "images/banner-java.jpg"},
            {"Spring Boot & JDBC Enterprise Microservices", "Build production REST APIs with Spring Boot, JDBC connection pooling, and MySQL.", "26:40", "1600", "Devkumer Das", "images/course-java.jpg"}
        };
        id = addLocalizedSet(list, id, 1, 3, "Java", javaTopics, new String[]{"English", "Bengali", "Hindi"});

        // 2. PYTHON (15 videos)
        String[][] pythonTopics = {
            {"Python Basics & Algorithmic Thinking", "Learn Pythonic syntax, dynamic typing, loops, functions, and clean problem solving.", "14:15", "855", "Shubaranjan Basu", "images/course-python.jpg"},
            {"Python OOP, Decorators & Generators", "Write scalable Python modules with magic methods, @decorators, and lazy iterators.", "19:30", "1170", "Shubaranjan Basu", "images/banner-python.jpg"},
            {"NumPy & Pandas Data Engineering Lab", "Vectorized computation, DataFrame cleaning, grouping, and high-speed CSV analytics.", "21:45", "1305", "Shubaranjan Basu", "images/python.jpg"},
            {"FastAPI & Async Python Web Backends", "Design ultra-fast typed APIs using FastAPI, Pydantic validation, and async/await.", "17:50", "1070", "Sagen Murmu", "images/course-django.jpg"},
            {"Python Automation & Intelligent Scripting", "Automate file pipelines, REST integrations, and scheduled reports in real workflows.", "15:20", "920", "Shubaranjan Basu", "images/course-python.jpg"}
        };
        id = addLocalizedSet(list, id, 3, 1, "Python", pythonTopics, new String[]{"English", "Bengali", "Hindi"});

        // 3. DATA STRUCTURES (15 videos)
        String[][] dsaTopics = {
            {"Arrays, Two Pointers & Sliding Window", "Solve classic interview array patterns in O(n) time with zero extra memory.", "16:40", "1000", "Devkumer Das", "images/course-data.jpg"},
            {"Linked Lists, Stacks & Monotonic Queues", "Pointer manipulation, cycle detection, LRU cache intuition, and stack monotonic tricks.", "20:15", "1215", "Devkumer Das", "images/course-data.jpg"},
            {"Binary Trees, BST & AVL Balancing", "Recursive DFS, level-order BFS, lowest common ancestor, and balanced tree rotations.", "23:30", "1410", "Devkumer Das", "images/course-data.jpg"},
            {"Graph Algorithms: BFS, DFS & Dijkstra", "Shortest paths, topological sort, union-find DSU, and real map routing graphs.", "25:10", "1510", "Shubaranjan Basu", "images/course-networking.jpg"},
            {"Dynamic Programming: Memoization to Tabulation", "Master knapsack, LIS, grid paths, and state-transition optimization step by step.", "27:00", "1620", "Devkumer Das", "images/course-data.jpg"}
        };
        id = addLocalizedSet(list, id, 1, 3, "Data Structures", dsaTopics, new String[]{"English", "Bengali", "Hindi"});

        // 4. AI & ML (15 videos)
        String[][] aiTopics = {
            {"Supervised Learning: Regression & Classification", "Gradient descent intuition, bias-variance tradeoff, and scikit-learn evaluation.", "18:50", "1130", "Shubaranjan Basu", "images/course-ai.jpg"},
            {"Neural Networks & Backpropagation Deep Dive", "Perceptrons, activation functions, loss surfaces, and PyTorch tensor autograd.", "24:20", "1460", "Shubaranjan Basu", "images/banner-ai.jpg"},
            {"Convolutional Neural Networks & Computer Vision", "Image feature maps, ResNet residual blocks, and real-time object detection.", "21:10", "1270", "Shubaranjan Basu", "images/ai.jpg"},
            {"Transformers, Attention & Large Language Models", "Self-attention math, positional encoding, tokenization, and fine-tuning LLMs.", "28:15", "1695", "Shubaranjan Basu", "images/course-ai.jpg"},
            {"RAG Pipelines & Applied Generative AI Agents", "Vector embeddings, semantic retrieval, prompt engineering, and production AI apps.", "22:45", "1365", "Shubaranjan Basu", "images/banner-ai.jpg"}
        };
        id = addLocalizedSet(list, id, 4, 1, "AI & ML", aiTopics, new String[]{"English", "Bengali", "Hindi"});

        // 5. AGRICULTURE (15 videos)
        String[][] agriTopics = {
            {"Smart Precision Agriculture & IoT Soil Sensors", "Deploy NPK, pH, and soil moisture telemetry sensors for data-driven crop yields.", "16:30", "990", "Dr. Ananya Sen", "images/course-agriculture.jpg"},
            {"Drone Crop Monitoring & Multispectral Imaging", "NDVI vegetation health mapping, pest hotspot detection, and aerial spraying.", "19:15", "1155", "Dr. Ananya Sen", "images/banner-agriculture.jpg"},
            {"Hydroponics, Aeroponics & Vertical Farming", "Nutrient film technique, EC/pH balancing, and year-round urban greenhouse design.", "20:50", "1250", "Dr. Ananya Sen", "images/course-agriculture.jpg"},
            {"Automated Drip Irrigation & Water Conservation", "Evapotranspiration scheduling, solar pumps, and smart solenoid valve automation.", "15:40", "940", "Dr. Ananya Sen", "images/banner-agriculture.jpg"},
            {"AI Yield Prediction & Climate-Resilient Farming", "Satellite weather modeling, disease early-warning AI, and sustainable soil carbon.", "18:10", "1090", "Shubaranjan Basu", "images/course-agriculture.jpg"}
        };
        id = addLocalizedSet(list, id, 4, 1, "Agriculture", agriTopics, new String[]{"English", "Bengali", "Hindi"});

        // 6. WEB DEVELOPMENT (12 videos)
        String[][] webTopics = {
            {"Modern HTML5, CSS Grid & Glassmorphic UI", "Responsive layouts, CSS variables, fluid typography, and smooth app micro-animations.", "15:10", "910", "Sagen Murmu", "images/course-web.jpg"},
            {"JavaScript ES2025, Async & DOM Architecture", "Closures, event loop, Fetch API, and building reactive zero-framework components.", "20:05", "1205", "Sagen Murmu", "images/web.jpg"},
            {"React 19 Hooks, State & Component Patterns", "useState, useEffect, custom hooks, performance memoization, and clean architecture.", "23:40", "1420", "Sagen Murmu", "images/course-web.jpg"},
            {"Full Stack REST APIs & Servlets Integration", "Connecting frontend SPA experiences seamlessly with Java Jakarta Servlets and JSON.", "22:00", "1320", "Sagen Murmu", "images/full-stack.jpg"}
        };
        id = addLocalizedSet(list, id, 2, 2, "Web Development", webTopics, new String[]{"English", "Bengali", "Hindi"});

        // 7. DATABASE & SQL (12 videos)
        String[][] dbTopics = {
            {"Relational Modeling & Normalization (1NF-BCNF)", "Entity-relationship diagrams, foreign keys, and elimination of update anomalies.", "14:55", "895", "Devkumer Das", "images/course-database.jpg"},
            {"SQL Joins, Window Functions & CTE Mastery", "Complex analytical queries with RANK(), PARTITION BY, and recursive CTEs.", "19:40", "1180", "Devkumer Das", "images/database.jpg"},
            {"B-Tree Indexing & MySQL Query Optimization", "Reading EXPLAIN plans, composite indexes, and eliminating full table scans.", "21:25", "1285", "Devkumer Das", "images/course-database.jpg"},
            {"Transactions, ACID Guarantees & Concurrency", "Isolation levels, deadlock prevention, and high-throughput connection pooling.", "17:30", "1050", "Devkumer Das", "images/course-database.jpg"}
        };
        id = addLocalizedSet(list, id, 7, 3, "Database & SQL", dbTopics, new String[]{"English", "Bengali", "Hindi"});

        // 8. CLOUD & DEVOPS (12 videos)
        String[][] cloudTopics = {
            {"Docker Containers, Multi-Stage Builds & Compose", "Package Java and Python apps into lightweight reproducible container images.", "18:15", "1095", "Sagen Murmu", "images/course-cloud.jpg"},
            {"Kubernetes Pods, Services & Auto-Scaling", "Deploy resilient microservices clusters with health probes and rolling updates.", "24:50", "1490", "Sagen Murmu", "images/course-cloud.jpg"},
            {"CI/CD Automation with GitHub Actions", "Automated testing, artifact builds, and zero-downtime deployment pipelines.", "16:20", "980", "Sagen Murmu", "images/course-cloud.jpg"},
            {"AWS Cloud Architecture: EC2, S3 & RDS", "VPC networking, IAM least privilege, S3 static/media storage, and managed MySQL.", "22:35", "1355", "Sagen Murmu", "images/course-cloud.jpg"}
        };
        id = addLocalizedSet(list, id, 5, 2, "Cloud & DevOps", cloudTopics, new String[]{"English", "Bengali", "Hindi"});

        // 9. CYBERSECURITY (9 videos)
        String[][] secTopics = {
            {"OWASP Top 10 & Secure Web Coding", "Defending against SQL injection, XSS, CSRF, and broken access control in Java.", "19:00", "1140", "Shubaranjan Basu", "images/course-cyber.jpg"},
            {"Authentication: JWT, OAuth2 & Password Hashing", "BCrypt/Argon2 salting, short-lived tokens, refresh rotation, and session hardening.", "17:45", "1065", "Shubaranjan Basu", "images/course-cyber.jpg"},
            {"Cryptography Essentials: TLS, AES & RSA", "Symmetric vs asymmetric encryption, digital signatures, and HTTPS certificates.", "20:30", "1230", "Shubaranjan Basu", "images/course-networking.jpg"}
        };
        id = addLocalizedSet(list, id, 8, 1, "Cybersecurity", secTopics, new String[]{"English", "Bengali", "Hindi"});

        // 10. CAREER & MOBILE (6 videos including Tamil & Spanish options for global reach)
        String[][] careerTopics = {
            {"System Design Interviews: Caching & Load Balancers", "Designing scalable YouTube-like video streaming and URL shorteners from scratch.", "26:15", "1575", "Devkumer Das", "images/course-career.jpg"},
            {"Cross-Platform Mobile Apps & Career Portfolio", "Building polished mobile UX, Git workflows, and standing out to top recruiters.", "15:50", "950", "Sagen Murmu", "images/banner-career.jpg"}
        };
        id = addLocalizedSet(list, id, 6, 2, "Mobile & Career", careerTopics, new String[]{"English", "Bengali", "Hindi", "Tamil", "Spanish"});

        return list; // 15+15+15+15+15+12+12+12+9+10 = 130 videos!
    }

    private int addLocalizedSet(List<LearningVideo> list, int startId, int courseId, int teacherId,
                                String topic, String[][] templates, String[] langs) {
        int id = startId;
        for (int t = 0; t < templates.length; t++) {
            String baseTitle = templates[t][0];
            String desc = templates[t][1];
            String durLabel = templates[t][2];
            int durSec = Integer.parseInt(templates[t][3]);
            String instructor = templates[t][4];
            String thumb = templates[t][5];

            for (String lang : langs) {
                LearningVideo v = new LearningVideo();
                v.setId(id);
                v.setCourseId(courseId);
                v.setTeacherId(teacherId);
                v.setTitle(localizeVideoTitle(baseTitle, lang));
                v.setTopic(topic);
                v.setLanguage(lang);
                v.setDescription(desc + " [" + lang + " Edition with synchronized captions & voice explanation]");
                v.setInstructorName(instructor);
                v.setDurationLabel(durLabel);
                v.setDurationSeconds(durSec);
                v.setThumbnailUrl(thumb);
                v.setVideoUrl("lecture://" + topic.toLowerCase().replaceAll("[^a-z0-9]+", "-") + "-" + id);
                v.setSourceType("CURATED");
                v.setViewsCount(120 + (id * 37) % 1850);
                v.setLikesCount(24 + (id * 11) % 320);
                v.setAvgRating(4.6 + ((id % 5) * 0.08));
                v.setReviewCount(3 + (id % 9));
                v.setCreatedAt(new Timestamp(System.currentTimeMillis() - (long) id * 3600_000L));
                list.add(v);
                id++;
            }
        }
        return id;
    }

    private String localizeVideoTitle(String baseTitle, String lang) {
        if ("Bengali".equalsIgnoreCase(lang)) {
            return baseTitle + " (বাংলা লেকচার)";
        } else if ("Hindi".equalsIgnoreCase(lang)) {
            return baseTitle + " (हिन्दी व्याख्यान)";
        } else if ("Tamil".equalsIgnoreCase(lang)) {
            return baseTitle + " (தமிழ்)";
        } else if ("Spanish".equalsIgnoreCase(lang)) {
            return baseTitle + " (Español)";
        }
        return baseTitle;
    }

    private List<VideoComment> buildSeedComments(List<LearningVideo> videos) {
        List<VideoComment> list = new ArrayList<>();
        String[][] samples = {
            {"Prasanjit Bhakta", "5", "Crystal clear explanation! The step-by-step architecture diagrams made everything click immediately.", "Thank you Prasanjit! Try building the mini exercise at minute 08:00 to master it."},
            {"Aarav Sharma", "5", "Best lecture on this topic! Language subtitles and pacing are awesome.", "Glad you enjoyed it Aarav! Keep up the great consistency."},
            {"Ananya Roy", "4", "Very practical examples. Would love an extra follow-up module on edge cases.", "Great suggestion Ananya — adding a bonus walkthrough this week!"},
            {"Rohan Das", "5", "Real-world project focus instead of boring slides. Super helpful for placements.", null},
            {"Meera Nair", "5", "The Bengali & Hindi audio options helped my classmates understand the tough concepts so fast.", "That is why we record multi-language sessions! Happy learning Meera."},
            {"Kabir Verma", "5", "Watched twice at 1.25x speed. Zero fluff and very clean code structure.", null}
        };
        for (int i = 0; i < Math.min(12, videos.size()); i++) {
            String[] s = samples[i % samples.length];
            VideoComment c = new VideoComment();
            c.setId(i + 1);
            c.setVideoId(videos.get(i).getId());
            c.setVideoTitle(videos.get(i).getTitle());
            c.setVideoTopic(videos.get(i).getTopic());
            c.setVideoLanguage(videos.get(i).getLanguage());
            c.setUserId(1);
            c.setUserName(s[0]);
            c.setUserRole("STUDENT");
            c.setRating(Integer.parseInt(s[1]));
            c.setCommentText(s[2]);
            c.setTeacherReply(s[3]);
            c.setCreatedAt(new Timestamp(System.currentTimeMillis() - (long) (i + 1) * 7200_000L));
            list.add(c);
        }
        return list;
    }
}
