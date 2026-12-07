package model.bo;

/**
 * Tiện ích làm sạch chuỗi và escape HTML chống XSS.
 */
public final class HtmlSanitizer {

    private HtmlSanitizer() {}

    public static String escape(String input) {
        if (input == null) {
            return "";
        }
        StringBuilder sb = new StringBuilder(input.length() + 16);
        for (int i = 0; i < input.length(); i++) {
            char c = input.charAt(i);
            switch (c) {
                case '&':  sb.append("&amp;"); break;
                case '<':  sb.append("&lt;"); break;
                case '>':  sb.append("&gt;"); break;
                case '"':  sb.append("&quot;"); break;
                case '\'': sb.append("&#x27;"); break;
                case '/':  sb.append("&#x2F;"); break;
                default:   sb.append(c);
            }
        }
        return sb.toString();
    }

    public static String cleanText(String input, int maxLen) {
        if (input == null) {
            return "";
        }
        String trimmed = input.trim().replaceAll("[\\p{Cntrl}&&[^\r\n\t]]", "");
        if (trimmed.length() > maxLen) {
            return trimmed.substring(0, maxLen);
        }
        return trimmed;
    }

    /**
     * Chỉ cho phép đường dẫn ảnh http(s) hoặc đường dẫn nội bộ /uploads/ an toàn (chống javascript: URL).
     */
    public static boolean isSafeImageUrl(String url) {
        if (url == null || url.trim().isEmpty()) {
            return false;
        }
        String lower = url.trim().toLowerCase();
        return lower.startsWith("https://")
            || lower.startsWith("http://")
            || lower.startsWith("/uploads/")
            || lower.startsWith("uploads/")
            || lower.contains("/assets/img/");
    }
}
