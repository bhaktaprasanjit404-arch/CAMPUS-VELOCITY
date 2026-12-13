package com.capacityconnect.model;

import java.sql.Timestamp;

/**
 * Model representing a student review (1-5 stars) and comment on a learning video,
 * along with an optional verified instructor reply.
 */
public class VideoComment {

    private int id;
    private int videoId;
    private String videoTitle;
    private String videoTopic;
    private String videoLanguage;
    private int userId;
    private String userName;
    private String userRole;
    private int rating;
    private String commentText;
    private String teacherReply;
    private Timestamp repliedAt;
    private Timestamp createdAt;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getVideoId() { return videoId; }
    public void setVideoId(int videoId) { this.videoId = videoId; }

    public String getVideoTitle() { return videoTitle; }
    public void setVideoTitle(String videoTitle) { this.videoTitle = videoTitle; }

    public String getVideoTopic() { return videoTopic; }
    public void setVideoTopic(String videoTopic) { this.videoTopic = videoTopic; }

    public String getVideoLanguage() { return videoLanguage; }
    public void setVideoLanguage(String videoLanguage) { this.videoLanguage = videoLanguage; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getUserName() { return userName; }
    public void setUserName(String userName) { this.userName = userName; }

    public String getUserRole() { return userRole; }
    public void setUserRole(String userRole) { this.userRole = userRole; }

    public int getRating() { return rating; }
    public void setRating(int rating) { this.rating = rating; }

    public String getCommentText() { return commentText; }
    public void setCommentText(String commentText) { this.commentText = commentText; }

    public String getTeacherReply() { return teacherReply; }
    public void setTeacherReply(String teacherReply) { this.teacherReply = teacherReply; }

    public Timestamp getRepliedAt() { return repliedAt; }
    public void setRepliedAt(Timestamp repliedAt) { this.repliedAt = repliedAt; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
