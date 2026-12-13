package com.capacityconnect.service;

import com.capacityconnect.model.LearningVideo;

import java.io.InputStream;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.sql.Timestamp;
import java.time.Duration;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Real YouTube Data API v3 + oEmbed + Live Educational YouTube Search Service.
 *
 * Priority:
 *  1) If a YouTube Data API v3 key is configured (via YOUTUBE_API_KEY env var,
 *     -Dyoutube.api.key, or youtube.api.key in db.properties), queries the official
 *     YouTube Data API v3 (search + videos endpoints with videoEmbeddable=true and
 *     Education category filtering), copying exact titles, channel names, descriptions,
 *     durations, thumbnails, and view/like counts.
 *  2) If no API key is configured, falls back to live YouTube search + YouTube oEmbed
 *     verification so real embeddable YouTube educational videos still work out of the box.
 */
public class YouTubeService {

    private static final String USER_AGENT =
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36";

    private static final Pattern YT_ID_PATTERN = Pattern.compile(
            "(?:youtube\\.com/(?:watch\\?.*v=|embed/|shorts/|live/)|youtu\\.be/)([a-zA-Z0-9_-]{11})");

    private static final Pattern YT_RENDERER_ID_PATTERN = Pattern.compile(
            "\"videoRenderer\":\\{\"videoId\":\"([a-zA-Z0-9_-]{11})\"");

    private static final Pattern DURATION_ACCESSIBILITY_PATTERN = Pattern.compile(
            "\"lengthText\":\\{\"accessibility\":\\{[^}]*\\},\"simpleText\":\"([0-9:]+)\"");

    private static final Pattern DURATION_SIMPLE_PATTERN = Pattern.compile(
            "\"lengthText\":\\{\"simpleText\":\"([0-9:]+)\"");

    private static final HttpClient HTTP = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(12))
            .followRedirects(HttpClient.Redirect.NORMAL)
            .build();

    private static volatile String cachedApiKey;

    public static String getApiKey() {
        String env = System.getenv("YOUTUBE_API_KEY");
        if (env != null && !env.trim().isEmpty()) {
            return env.trim();
        }
        String sys = System.getProperty("youtube.api.key");
        if (sys != null && !sys.trim().isEmpty()) {
            return sys.trim();
        }
        if (cachedApiKey == null) {
            String found = "";
            try (InputStream in = YouTubeService.class.getClassLoader().getResourceAsStream("db.properties")) {
                if (in != null) {
                    Properties props = new Properties();
                    props.load(in);
                    String k = props.getProperty("youtube.api.key");
                    if (k != null && !k.trim().isEmpty() && !k.trim().startsWith("YOUR_")) {
                        found = k.trim();
                    }
                }
            } catch (Exception ignored) {}
            cachedApiKey = found;
        }
        return cachedApiKey;
    }

    public static void setRuntimeApiKey(String key) {
        cachedApiKey = key != null ? key.trim() : "";
    }

    public static boolean isApiKeyConfigured() {
        String k = getApiKey();
        return k != null && !k.isEmpty();
    }

    public static String extractVideoId(String url) {
        if (url == null) return null;
        String trimmed = url.trim();
        if (trimmed.matches("^[a-zA-Z0-9_-]{11}$")) {
            return trimmed;
        }
        Matcher m = YT_ID_PATTERN.matcher(trimmed);
        return m.find() ? m.group(1) : null;
    }

    /**
     * Searches YouTube for real, embeddable, learning-related videos matching query and optional language.
     */
    public List<LearningVideo> searchEducationalVideos(String rawQuery, String topicHint, String language, int maxResults) {
        if (rawQuery == null || rawQuery.trim().isEmpty()) {
            return Collections.emptyList();
        }
        int limit = Math.min(20, Math.max(1, maxResults));
        String query = ensureEducationalQuery(rawQuery.trim(), language);

        if (isApiKeyConfigured()) {
            List<LearningVideo> apiResults = searchViaDataApiV3(query, rawQuery.trim(), topicHint, language, limit);
            if (!apiResults.isEmpty()) {
                return apiResults;
            }
        }
        return searchViaPublicYouTube(query, topicHint, language, limit);
    }

    /**
     * Fetches exact YouTube metadata (title, channel, thumbnail, duration) for a single YouTube URL or ID.
     */
    public LearningVideo lookupByUrl(String youtubeUrl, String topicHint, String languageHint) {
        String videoId = extractVideoId(youtubeUrl);
        if (videoId == null) return null;

        if (isApiKeyConfigured()) {
            List<LearningVideo> list = fetchDetailsViaDataApiV3(Collections.singletonList(videoId), topicHint, languageHint);
            if (!list.isEmpty()) {
                return list.get(0);
            }
        }
        return fetchViaOEmbed(videoId, topicHint, languageHint, "15:00");
    }

    // =========================================================================
    // 1. OFFICIAL YOUTUBE DATA API v3 (search + videos)
    // =========================================================================
    private List<LearningVideo> searchViaDataApiV3(String enrichedQuery, String rawQuery, String topicHint, String language, int limit) {
        String key = getApiKey();
        List<String> videoIds = executeApiSearch(enrichedQuery, key, language, limit, true);
        if (videoIds.size() < 3) {
            List<String> broader = executeApiSearch(rawQuery + " tutorial course", key, language, limit, false);
            for (String id : broader) {
                if (!videoIds.contains(id)) {
                    videoIds.add(id);
                }
            }
        }
        if (videoIds.isEmpty()) {
            return Collections.emptyList();
        }
        if (videoIds.size() > limit) {
            videoIds = videoIds.subList(0, limit);
        }
        return fetchDetailsViaDataApiV3(videoIds, topicHint, language);
    }

    @SuppressWarnings("unchecked")
    private List<String> executeApiSearch(String query, String apiKey, String language, int maxResults, boolean educationCategoryOnly) {
        List<String> ids = new ArrayList<>();
        try {
            StringBuilder url = new StringBuilder("https://www.googleapis.com/youtube/v3/search")
                    .append("?part=snippet")
                    .append("&type=video")
                    .append("&videoEmbeddable=true")
                    .append("&safeSearch=strict")
                    .append("&maxResults=").append(maxResults)
                    .append("&q=").append(URLEncoder.encode(query, StandardCharsets.UTF_8))
                    .append("&key=").append(URLEncoder.encode(apiKey, StandardCharsets.UTF_8));
            if (educationCategoryOnly) {
                url.append("&videoCategoryId=27");
            }
            String relLang = mapLanguageToIso(language);
            if (relLang != null) {
                url.append("&relevanceLanguage=").append(relLang);
            }

            String json = httpGet(url.toString(), 12);
            if (json == null) return ids;
            Object parsed = parseJson(json);
            if (!(parsed instanceof Map)) return ids;
            Object itemsObj = ((Map<String, Object>) parsed).get("items");
            if (!(itemsObj instanceof List)) return ids;

            for (Object itemObj : (List<Object>) itemsObj) {
                if (!(itemObj instanceof Map)) continue;
                Map<String, Object> item = (Map<String, Object>) itemObj;
                Object idObj = item.get("id");
                if (idObj instanceof Map) {
                    Object vid = ((Map<String, Object>) idObj).get("videoId");
                    if (vid instanceof String && !((String) vid).isEmpty()) {
                        ids.add((String) vid);
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("YouTube Data API v3 search error: " + e.getMessage());
        }
        return ids;
    }

    @SuppressWarnings("unchecked")
    private List<LearningVideo> fetchDetailsViaDataApiV3(List<String> videoIds, String topicHint, String languageHint) {
        List<LearningVideo> out = new ArrayList<>();
        if (videoIds == null || videoIds.isEmpty()) return out;
        try {
            String joined = String.join(",", videoIds);
            String url = "https://www.googleapis.com/youtube/v3/videos"
                    + "?part=snippet,contentDetails,statistics,status"
                    + "&id=" + URLEncoder.encode(joined, StandardCharsets.UTF_8)
                    + "&key=" + URLEncoder.encode(getApiKey(), StandardCharsets.UTF_8);

            String json = httpGet(url, 12);
            if (json == null) return out;
            Object parsed = parseJson(json);
            if (!(parsed instanceof Map)) return out;
            Object itemsObj = ((Map<String, Object>) parsed).get("items");
            if (!(itemsObj instanceof List)) return out;

            for (Object itemObj : (List<Object>) itemsObj) {
                if (!(itemObj instanceof Map)) continue;
                Map<String, Object> item = (Map<String, Object>) itemObj;

                Map<String, Object> status = asMap(item.get("status"));
                if (status != null && Boolean.FALSE.equals(status.get("embeddable"))) {
                    continue;
                }

                String id = asString(item.get("id"));
                Map<String, Object> snippet = asMap(item.get("snippet"));
                if (id == null || snippet == null) continue;

                String title = asString(snippet.get("title"));
                String channel = asString(snippet.get("channelTitle"));
                String desc = asString(snippet.get("description"));
                String thumb = extractBestThumbnail(asMap(snippet.get("thumbnails")), id);

                Map<String, Object> details = asMap(item.get("contentDetails"));
                String isoDur = details != null ? asString(details.get("duration")) : null;
                int durSeconds = parseIsoDurationSeconds(isoDur);
                String durLabel = formatSecondsToLabel(durSeconds);

                Map<String, Object> stats = asMap(item.get("statistics"));
                int views = stats != null ? parseSafeInt(asString(stats.get("viewCount")), 1000) : 1000;
                int likes = stats != null ? parseSafeInt(asString(stats.get("likeCount")), 50) : 50;

                LearningVideo v = new LearningVideo();
                v.setTitle(title != null ? title : "YouTube Learning Lecture");
                v.setTopic(inferTopic(topicHint, title, desc));
                v.setLanguage(inferLanguage(languageHint, title));
                v.setDescription(trimDescription(desc, title, channel));
                v.setInstructorName(channel != null && !channel.isEmpty() ? channel : "YouTube Educator");
                v.setDurationLabel(durLabel);
                v.setDurationSeconds(durSeconds > 0 ? durSeconds : 900);
                v.setThumbnailUrl(thumb);
                v.setVideoUrl("https://www.youtube.com/watch?v=" + id);
                v.setSourceType("YOUTUBE");
                v.setViewsCount(views);
                v.setLikesCount(likes);
                v.setAvgRating(4.85);
                v.setReviewCount(0);
                v.setCreatedAt(new Timestamp(System.currentTimeMillis()));
                out.add(v);
            }
        } catch (Exception e) {
            System.err.println("YouTube Data API v3 details error: " + e.getMessage());
        }
        return out;
    }

    // =========================================================================
    // 2. PUBLIC YOUTUBE SEARCH + OEMBED FALLBACK (NO API KEY REQUIRED)
    // =========================================================================
    private List<LearningVideo> searchViaPublicYouTube(String query, String topicHint, String language, int limit) {
        List<LearningVideo> out = new ArrayList<>();
        try {
            String searchUrl = "https://www.youtube.com/results?search_query="
                    + URLEncoder.encode(query, StandardCharsets.UTF_8)
                    + "&sp=EgIQAQ%3D%3D";
            String html = httpGet(searchUrl, 16);
            if (html == null || html.isEmpty()) return out;

            Matcher m = YT_RENDERER_ID_PATTERN.matcher(html);
            Set<String> seen = new LinkedHashSet<>();
            while (m.find() && out.size() < limit) {
                String vid = m.group(1);
                if (!seen.add(vid)) continue;

                int end = Math.min(html.length(), m.start() + 6000);
                String chunk = html.substring(m.start(), end);
                String durLabel = "15:00";
                Matcher dm1 = DURATION_ACCESSIBILITY_PATTERN.matcher(chunk);
                if (dm1.find()) {
                    durLabel = dm1.group(1);
                } else {
                    Matcher dm2 = DURATION_SIMPLE_PATTERN.matcher(chunk);
                    if (dm2.find()) {
                        durLabel = dm2.group(1);
                    }
                }

                LearningVideo v = fetchViaOEmbed(vid, topicHint, language, durLabel);
                if (v != null) {
                    out.add(v);
                }
            }
        } catch (Exception e) {
            System.err.println("Public YouTube search fallback error: " + e.getMessage());
        }
        return out;
    }

    @SuppressWarnings("unchecked")
    private LearningVideo fetchViaOEmbed(String videoId, String topicHint, String languageHint, String durLabel) {
        try {
            String watchUrl = "https://www.youtube.com/watch?v=" + videoId;
            String oeUrl = "https://www.youtube.com/oembed?url="
                    + URLEncoder.encode(watchUrl, StandardCharsets.UTF_8)
                    + "&format=json";
            String json = httpGet(oeUrl, 8);
            if (json == null) return null;

            Object parsed = parseJson(json);
            if (!(parsed instanceof Map)) return null;
            Map<String, Object> map = (Map<String, Object>) parsed;
            String title = asString(map.get("title"));
            String author = asString(map.get("author_name"));
            String thumb = asString(map.get("thumbnail_url"));
            if (title == null || title.trim().isEmpty()) return null;

            LearningVideo v = new LearningVideo();
            v.setTitle(title.trim());
            v.setTopic(inferTopic(topicHint, title, author));
            v.setLanguage(inferLanguage(languageHint, title));
            v.setDescription("Real YouTube Educational Lecture by " + (author != null ? author : "YouTube Educator")
                    + " — " + title.trim() + ".");
            v.setInstructorName(author != null && !author.trim().isEmpty() ? author.trim() : "YouTube Educator");
            v.setDurationLabel(durLabel != null ? durLabel : "15:00");
            v.setDurationSeconds(parseDurationLabelToSeconds(v.getDurationLabel()));
            v.setThumbnailUrl(thumb != null && !thumb.isEmpty() ? thumb : ("https://i.ytimg.com/vi/" + videoId + "/hqdefault.jpg"));
            v.setVideoUrl(watchUrl);
            v.setSourceType("YOUTUBE");
            v.setViewsCount(1250);
            v.setLikesCount(95);
            v.setAvgRating(4.85);
            v.setReviewCount(0);
            v.setCreatedAt(new Timestamp(System.currentTimeMillis()));
            return v;
        } catch (Exception e) {
            return null;
        }
    }

    // =========================================================================
    // HTTP & HELPERS
    // =========================================================================
    private String httpGet(String url, int timeoutSec) {
        try {
            HttpRequest req = HttpRequest.newBuilder()
                    .uri(URI.create(url))
                    .timeout(Duration.ofSeconds(timeoutSec))
                    .header("User-Agent", USER_AGENT)
                    .header("Accept-Language", "en-US,en;q=0.9")
                    .GET()
                    .build();
            HttpResponse<String> resp = HTTP.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            if (resp.statusCode() >= 200 && resp.statusCode() < 300) {
                return resp.body();
            }
        } catch (Exception ignored) {}
        return null;
    }

    private static String ensureEducationalQuery(String q, String language) {
        String lower = q.toLowerCase();
        boolean hasEdu = lower.contains("tutorial") || lower.contains("course") || lower.contains("lecture")
                || lower.contains("programming") || lower.contains("learn") || lower.contains("class")
                || lower.contains("explained") || lower.contains("full") || lower.contains("for beginners")
                || lower.contains("agriculture") || lower.contains("farming");
        StringBuilder sb = new StringBuilder(q);
        if (!hasEdu) {
            sb.append(" tutorial course lecture");
        }
        if (language != null && !language.trim().isEmpty()
                && !"All".equalsIgnoreCase(language.trim())
                && !"English".equalsIgnoreCase(language.trim())
                && !lower.contains(language.trim().toLowerCase())) {
            sb.append(" ").append(language.trim());
        }
        return sb.toString();
    }

    private static String mapLanguageToIso(String language) {
        if (language == null) return null;
        switch (language.trim().toLowerCase()) {
            case "english": return "en";
            case "bengali": return "bn";
            case "hindi": return "hi";
            case "tamil": return "ta";
            case "spanish": return "es";
            default: return null;
        }
    }

    private static String inferTopic(String topicHint, String title, String desc) {
        if (topicHint != null && !topicHint.trim().isEmpty() && !"All".equalsIgnoreCase(topicHint.trim())) {
            return topicHint.trim();
        }
        String text = ((title != null ? title : "") + " " + (desc != null ? desc : "")).toLowerCase();
        if (text.contains("java") && !text.contains("javascript")) return "Java";
        if (text.contains("python") || text.contains("django") || text.contains("pandas")) return "Python";
        if (text.contains("data structure") || text.contains("algorithm") || text.contains("dsa")) return "Data Structures";
        if (text.contains("machine learning") || text.contains("deep learning") || text.contains("artificial intelligence") || text.contains("neural")) return "AI & ML";
        if (text.contains("agricult") || text.contains("farming") || text.contains("hydroponic") || text.contains("crop")) return "Agriculture";
        if (text.contains("react") || text.contains("html") || text.contains("css") || text.contains("javascript") || text.contains("web dev")) return "Web Development";
        if (text.contains("sql") || text.contains("mysql") || text.contains("database") || text.contains("postgres")) return "Database & SQL";
        if (text.contains("docker") || text.contains("kubernetes") || text.contains("aws") || text.contains("devops") || text.contains("cloud")) return "Cloud & DevOps";
        if (text.contains("cyber") || text.contains("hacking") || text.contains("owasp") || text.contains("security")) return "Cybersecurity";
        return "Mobile & Career";
    }

    private static String inferLanguage(String languageHint, String title) {
        if (languageHint != null && !languageHint.trim().isEmpty() && !"All".equalsIgnoreCase(languageHint.trim())) {
            return languageHint.trim();
        }
        String t = title != null ? title.toLowerCase() : "";
        if (t.contains("hindi") || t.contains("हिन्दी") || t.contains("हिंदी")) return "Hindi";
        if (t.contains("bengali") || t.contains("bangla") || t.contains("বাংলা")) return "Bengali";
        if (t.contains("tamil") || t.contains("தமிழ்")) return "Tamil";
        if (t.contains("spanish") || t.contains("español") || t.contains("espanol")) return "Spanish";
        return "English";
    }

    private static String trimDescription(String desc, String title, String channel) {
        if (desc == null || desc.trim().isEmpty()) {
            return "YouTube Lecture: " + (title != null ? title : "") + (channel != null ? " by " + channel : "");
        }
        String clean = desc.replaceAll("\\s+", " ").trim();
        return clean.length() > 360 ? clean.substring(0, 357) + "..." : clean;
    }

    @SuppressWarnings("unchecked")
    private static String extractBestThumbnail(Map<String, Object> thumbs, String videoId) {
        if (thumbs != null) {
            for (String key : new String[]{"high", "medium", "standard", "default"}) {
                Object obj = thumbs.get(key);
                if (obj instanceof Map) {
                    String u = asString(((Map<String, Object>) obj).get("url"));
                    if (u != null && !u.isEmpty()) return u;
                }
            }
        }
        return "https://i.ytimg.com/vi/" + videoId + "/hqdefault.jpg";
    }

    public static int parseDurationLabelToSeconds(String label) {
        if (label == null || label.trim().isEmpty()) return 900;
        String[] parts = label.trim().split(":");
        try {
            if (parts.length == 2) {
                return Integer.parseInt(parts[0]) * 60 + Integer.parseInt(parts[1]);
            }
            if (parts.length == 3) {
                return Integer.parseInt(parts[0]) * 3600 + Integer.parseInt(parts[1]) * 60 + Integer.parseInt(parts[2]);
            }
        } catch (NumberFormatException ignored) {}
        return 900;
    }

    public static int parseIsoDurationSeconds(String iso) {
        if (iso == null || !iso.startsWith("PT")) return 900;
        int h = 0, m = 0, s = 0;
        Matcher hm = Pattern.compile("(\\d+)H").matcher(iso);
        Matcher mm = Pattern.compile("(\\d+)M").matcher(iso);
        Matcher sm = Pattern.compile("(\\d+)S").matcher(iso);
        if (hm.find()) h = Integer.parseInt(hm.group(1));
        if (mm.find()) m = Integer.parseInt(mm.group(1));
        if (sm.find()) s = Integer.parseInt(sm.group(1));
        return h * 3600 + m * 60 + s;
    }

    public static String formatSecondsToLabel(int totalSec) {
        if (totalSec <= 0) return "15:00";
        int h = totalSec / 3600;
        int m = (totalSec % 3600) / 60;
        int s = totalSec % 60;
        if (h > 0) {
            return String.format(Locale.US, "%d:%02d:%02d", h, m, s);
        }
        return String.format(Locale.US, "%02d:%02d", m, s);
    }

    private static int parseSafeInt(String s, int def) {
        if (s == null) return def;
        try {
            long val = Long.parseLong(s.trim());
            return val > Integer.MAX_VALUE ? Integer.MAX_VALUE : (int) val;
        } catch (NumberFormatException e) {
            return def;
        }
    }

    @SuppressWarnings("unchecked")
    private static Map<String, Object> asMap(Object obj) {
        return (obj instanceof Map) ? (Map<String, Object>) obj : null;
    }

    private static String asString(Object obj) {
        return obj != null ? String.valueOf(obj) : null;
    }

    // =========================================================================
    // LIGHTWEIGHT RECURSIVE-DESCENT JSON PARSER (ZERO EXTERNAL DEPENDENCIES)
    // =========================================================================
    private static Object parseJson(String json) {
        return new JsonParser(json).parseValue();
    }

    private static final class JsonParser {
        private final String s;
        private int pos = 0;

        JsonParser(String s) {
            this.s = s != null ? s : "";
        }

        void skipWs() {
            while (pos < s.length()) {
                char c = s.charAt(pos);
                if (c == ' ' || c == '\t' || c == '\n' || c == '\r') pos++;
                else break;
            }
        }

        Object parseValue() {
            skipWs();
            if (pos >= s.length()) return null;
            char c = s.charAt(pos);
            if (c == '{') return parseObject();
            if (c == '[') return parseArray();
            if (c == '"') return parseString();
            if (c == 't' && s.startsWith("true", pos)) { pos += 4; return Boolean.TRUE; }
            if (c == 'f' && s.startsWith("false", pos)) { pos += 5; return Boolean.FALSE; }
            if (c == 'n' && s.startsWith("null", pos)) { pos += 4; return null; }
            return parseNumber();
        }

        Map<String, Object> parseObject() {
            Map<String, Object> map = new LinkedHashMap<>();
            pos++; // {
            skipWs();
            if (pos < s.length() && s.charAt(pos) == '}') { pos++; return map; }
            while (pos < s.length()) {
                skipWs();
                if (pos >= s.length() || s.charAt(pos) != '"') break;
                String key = parseString();
                skipWs();
                if (pos < s.length() && s.charAt(pos) == ':') pos++;
                Object val = parseValue();
                map.put(key, val);
                skipWs();
                if (pos < s.length() && s.charAt(pos) == ',') { pos++; continue; }
                if (pos < s.length() && s.charAt(pos) == '}') { pos++; break; }
                break;
            }
            return map;
        }

        List<Object> parseArray() {
            List<Object> list = new ArrayList<>();
            pos++; // [
            skipWs();
            if (pos < s.length() && s.charAt(pos) == ']') { pos++; return list; }
            while (pos < s.length()) {
                list.add(parseValue());
                skipWs();
                if (pos < s.length() && s.charAt(pos) == ',') { pos++; continue; }
                if (pos < s.length() && s.charAt(pos) == ']') { pos++; break; }
                break;
            }
            return list;
        }

        String parseString() {
            StringBuilder sb = new StringBuilder();
            pos++; // "
            while (pos < s.length()) {
                char c = s.charAt(pos++);
                if (c == '"') return sb.toString();
                if (c == '\\' && pos < s.length()) {
                    char esc = s.charAt(pos++);
                    switch (esc) {
                        case '"': sb.append('"'); break;
                        case '\\': sb.append('\\'); break;
                        case '/': sb.append('/'); break;
                        case 'b': sb.append('\b'); break;
                        case 'f': sb.append('\f'); break;
                        case 'n': sb.append('\n'); break;
                        case 'r': sb.append('\r'); break;
                        case 't': sb.append('\t'); break;
                        case 'u':
                            if (pos + 4 <= s.length()) {
                                String hex = s.substring(pos, pos + 4);
                                pos += 4;
                                try {
                                    sb.append((char) Integer.parseInt(hex, 16));
                                } catch (NumberFormatException ignored) {}
                            }
                            break;
                        default: sb.append(esc);
                    }
                } else {
                    sb.append(c);
                }
            }
            return sb.toString();
        }

        Object parseNumber() {
            int start = pos;
            while (pos < s.length()) {
                char c = s.charAt(pos);
                if ((c >= '0' && c <= '9') || c == '-' || c == '+' || c == '.' || c == 'e' || c == 'E') {
                    pos++;
                } else {
                    break;
                }
            }
            String num = s.substring(start, pos);
            try {
                if (num.contains(".") || num.contains("e") || num.contains("E")) {
                    return Double.parseDouble(num);
                }
                return Long.parseLong(num);
            } catch (NumberFormatException e) {
                return 0;
            }
        }
    }
}
