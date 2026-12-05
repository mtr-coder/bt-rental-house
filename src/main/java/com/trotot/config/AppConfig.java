package com.trotot.config;

/**
 * Cấu hình trung tâm cho Database, Connection Pool và Cluster Node.
 * Hỗ trợ ghi đè thông qua biến môi trường hoặc JVM system properties (-Dtrotot.*).
 */
public final class AppConfig {

    private AppConfig() {}

    public static String getDbUrl() {
        return getProp("trotot.db.url",
            "jdbc:mysql://127.0.0.1:3306/trotot_db?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Ho_Chi_Minh&useSSL=false&allowPublicKeyRetrieval=true");
    }

    public static String getDbUser() {
        return getProp("trotot.db.user", "root");
    }

    public static String getDbPassword() {
        return getProp("trotot.db.password", "");
    }

    public static int getPoolInitialSize() {
        return getIntProp("trotot.pool.initialSize", 5);
    }

    public static int getPoolMaxSize() {
        return getIntProp("trotot.pool.maxSize", 25);
    }

    public static long getPoolMaxWaitMs() {
        return getLongProp("trotot.pool.maxWaitMs", 5000L);
    }

    public static long getPoolMaxIdleMs() {
        return getLongProp("trotot.pool.maxIdleMs", 300_000L);
    }

    /**
     * Mã định danh của node Tomcat đang phục vụ request (vd: node1, node2).
     * Dùng để chứng minh Load Balancing (Apache mod_proxy_balancer -> nhiều Tomcat).
     */
    public static String getNodeId() {
        return getProp("trotot.node.id", "node1");
    }

    private static String getProp(String key, String defaultValue) {
        String val = System.getProperty(key);
        if (val != null && !val.trim().isEmpty()) {
            return val.trim();
        }
        String envKey = key.toUpperCase().replace('.', '_');
        val = System.getenv(envKey);
        if (val != null && !val.trim().isEmpty()) {
            return val.trim();
        }
        return defaultValue;
    }

    private static int getIntProp(String key, int defaultValue) {
        try {
            return Integer.parseInt(getProp(key, String.valueOf(defaultValue)));
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    private static long getLongProp(String key, long defaultValue) {
        try {
            return Long.parseLong(getProp(key, String.valueOf(defaultValue)));
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }
}
