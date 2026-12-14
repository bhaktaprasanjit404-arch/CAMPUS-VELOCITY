<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!-- YouTube-Grade Video Theater Lightbox + Reviews & Comments Modal -->
<div class="modal-overlay" id="videoModalOverlay">
    <div class="modal-card-dialog video-modal-dialog xl">
        <div class="modal-card-header" style="background: #0F172A; border-color: #1E293B; padding: 14px 22px;">
            <h3 style="color: #FFFFFF; font-size: 16px; display: flex; align-items: center; gap: 10px;">
                <i class="fa-solid fa-circle-play" style="color: #FF385C; font-size: 20px;"></i>
                <span id="theaterModalTitle">Interactive Learning Video</span>
            </h3>
            <div style="display: flex; align-items: center; gap: 10px;">
                <select id="theaterLangSelect" class="yt-inline-select" title="Video Language">
                    <option value="English">English</option>
                    <option value="Bengali">বাংলা (Bengali)</option>
                    <option value="Hindi">हिन्दी (Hindi)</option>
                    <option value="Tamil">தமிழ் (Tamil)</option>
                    <option value="Spanish">Español (Spanish)</option>
                </select>
                <button type="button" class="btn-modal-close-icon" style="color: #CBD5E1;" onclick="closeTheaterVideoModal()">&times;</button>
            </div>
        </div>

        <div style="background: #000000; width: 100%; aspect-ratio: 16 / 9; max-height: 480px;">
            <div id="theaterPlayerViewport" style="width: 100%; height: 100%;"></div>
        </div>

        <div style="padding: 20px 24px; background: #F8FAFC;">
            <!-- Video Meta & Action Pills -->
            <div style="display: flex; align-items: flex-start; justify-content: space-between; gap: 16px; flex-wrap: wrap;">
                <div style="flex: 1; min-width: 240px;">
                    <div id="theaterMetaBadges" style="display: flex; align-items: center; gap: 8px; flex-wrap: wrap; margin-bottom: 8px;"></div>
                    <p id="theaterVideoDesc" style="font-size: 13px; color: #475569; line-height: 1.55;"></p>
                </div>

                <div style="display: flex; align-items: center; gap: 10px; flex-wrap: wrap;">
                    <span class="yt-action-pill" style="cursor: default;">
                        <i class="fa-regular fa-eye"></i>
                        <span id="theaterViewsCount">0 views</span>
                    </span>
                    <button type="button" class="yt-action-pill" id="theaterLikeBtn">
                        <i class="fa-solid fa-thumbs-up"></i>
                        <span id="theaterLikeCount">0</span>
                    </button>
                    <span class="yt-action-pill" style="cursor: default;">
                        <i class="fa-solid fa-star" style="color: #F59E0B;"></i>
                        <span id="theaterRatingBadge">4.8 (0)</span>
                    </span>
                    <a href="#" target="_blank" rel="noopener noreferrer" class="yt-action-pill yt-watch-on-yt-pill" id="theaterYoutubeLinkBtn" style="display: none; text-decoration: none;" title="Watch this video directly on YouTube">
                        <i class="fa-brands fa-youtube" style="color: #FF0000; font-size: 16px;"></i>
                        <span>YouTube</span>
                    </a>
                </div>
            </div>

            <!-- Reviews & Comments Box -->
            <div class="yt-comments-box">
                <h4 style="font-size: 15px; font-weight: 800; color: #0F172A; margin-bottom: 12px; display: flex; align-items: center; gap: 8px;">
                    <i class="fa-regular fa-comments" style="color: #FF385C;"></i>
                    <span data-i18n="reviews_comments_title">Student Reviews &amp; Comments</span>
                </h4>

                <form id="theaterCommentForm" style="margin-bottom: 16px;">
                    <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 10px; margin-bottom: 8px;">
                        <span style="font-size: 12px; font-weight: 700; color: #475569;" data-i18n="rate_this_video">Rate this video</span>
                        <div class="star-rating-picker">
                            <button type="button" class="star-rate-btn active" data-star="1">★</button>
                            <button type="button" class="star-rate-btn active" data-star="2">★</button>
                            <button type="button" class="star-rate-btn active" data-star="3">★</button>
                            <button type="button" class="star-rate-btn active" data-star="4">★</button>
                            <button type="button" class="star-rate-btn active" data-star="5">★</button>
                        </div>
                    </div>
                    <div style="display: flex; gap: 10px; flex-wrap: wrap;">
                        <textarea name="commentText" class="modal-form-input" rows="2" style="flex: 1; min-width: 240px;"
                                  data-i18n-placeholder="write_comment_placeholder"
                                  placeholder="Write a review or ask a question about this lecture..." required></textarea>
                        <button type="submit" class="btn-modal-primary" style="align-self: flex-end; height: 42px;">
                            <i class="fa-solid fa-paper-plane"></i>
                            <span data-i18n="post_review_btn">Post Review</span>
                        </button>
                    </div>
                </form>

                <div id="theaterCommentsList"></div>
            </div>
        </div>
    </div>
</div>
