package com.trotot.security;

import java.util.ArrayDeque;
import java.util.Deque;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Bộ giới hạn tốc độ (Sliding Window Rate Limiter) chống tấn công dò mật khẩu (Brute-Force).
 * Giới hạn mặc định: tối đa 5 lần thất bại / 5 phút cho mỗi địa chỉ IP.
 */
public final class RateLimiter {

    private static final int MAX_ATTEMPTS = 5;
    private static final long WINDOW_MS = 5 * 60 * 1000L;
    private static final ConcurrentHashMap<String, Deque<Long>> ATTEMPTS = new ConcurrentHashMap<>();

    private RateLimiter() {}

    public static boolean isBlocked(String key) {
        Deque<Long> deque = ATTEMPTS.get(key);
        if (deque == null) {
            return false;
        }
        long now = System.currentTimeMillis();
        synchronized (deque) {
            prune(deque, now);
            return deque.size() >= MAX_ATTEMPTS;
        }
    }

    public static void recordFailure(String key) {
        Deque<Long> deque = ATTEMPTS.computeIfAbsent(key, k -> new ArrayDeque<>());
        long now = System.currentTimeMillis();
        synchronized (deque) {
            prune(deque, now);
            deque.addLast(now);
        }
    }

    public static void clear(String key) {
        ATTEMPTS.remove(key);
    }

    public static int getRemainingAttempts(String key) {
        Deque<Long> deque = ATTEMPTS.get(key);
        if (deque == null) {
            return MAX_ATTEMPTS;
        }
        long now = System.currentTimeMillis();
        synchronized (deque) {
            prune(deque, now);
            return Math.max(0, MAX_ATTEMPTS - deque.size());
        }
    }

    private static void prune(Deque<Long> deque, long now) {
        while (!deque.isEmpty() && (now - deque.peekFirst()) > WINDOW_MS) {
            deque.pollFirst();
        }
    }
}
