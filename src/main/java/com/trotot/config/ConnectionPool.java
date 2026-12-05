package com.trotot.config;

import java.lang.reflect.InvocationHandler;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.lang.reflect.Proxy;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;

/**
 * Custom Thread-Safe JDBC Connection Pool (tự xây dựng từ đầu).
 *
 * Tính năng chính:
 *  - Pre-warm initialSize kết nối sẵn sàng khi khởi động ứng dụng.
 *  - Mở rộng động tới maxPoolSize khi tải cao, xếp hàng chờ có giới hạn maxWaitMs.
 *  - Bọc kết nối bằng Dynamic Proxy để DAO gọi try-with-resources (conn.close()) sẽ
 *    tự động hoàn trả kết nối về pool thay vì đóng TCP socket.
 *  - Kiểm tra sức khỏe kết nối (isValid) & loại bỏ kết nối quá hạn nhàn rỗi (maxIdleMs).
 *  - Thu thập chỉ số thời gian thực phục vụ trang giám sát Admin & Health Check.
 */
public final class ConnectionPool {

    private static volatile ConnectionPool instance;

    private final String url;
    private final String user;
    private final String password;
    private final int initialSize;
    private final int maxPoolSize;
    private final long maxWaitMs;
    private final long maxIdleMs;

    private final BlockingQueue<PooledConnection> idlePool;
    private final AtomicInteger totalConnections = new AtomicInteger(0);
    private final AtomicInteger activeConnections = new AtomicInteger(0);
    private final AtomicInteger peakActive = new AtomicInteger(0);
    private final AtomicLong totalCreated = new AtomicLong(0);
    private final AtomicLong totalBorrowed = new AtomicLong(0);
    private final AtomicLong totalReturned = new AtomicLong(0);
    private final AtomicLong waitTimeouts = new AtomicLong(0);
    private final AtomicLong totalWaitTimeNanos = new AtomicLong(0);
    private final AtomicBoolean shutdown = new AtomicBoolean(false);

    private static final class PooledConnection {
        final Connection physical;
        volatile long lastUsedAt;

        PooledConnection(Connection physical) {
            this.physical = physical;
            this.lastUsedAt = System.currentTimeMillis();
        }
    }

    private ConnectionPool() {
        this.url = AppConfig.getDbUrl();
        this.user = AppConfig.getDbUser();
        this.password = AppConfig.getDbPassword();
        this.initialSize = AppConfig.getPoolInitialSize();
        this.maxPoolSize = Math.max(initialSize, AppConfig.getPoolMaxSize());
        this.maxWaitMs = AppConfig.getPoolMaxWaitMs();
        this.maxIdleMs = AppConfig.getPoolMaxIdleMs();
        this.idlePool = new LinkedBlockingQueue<>(this.maxPoolSize);

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new IllegalStateException("Không tìm thấy MySQL JDBC Driver (mysql-connector-j).", e);
        }

        // Khởi tạo sẵn initialSize kết nối
        for (int i = 0; i < initialSize; i++) {
            try {
                PooledConnection pc = createPhysicalConnection();
                idlePool.offer(pc);
            } catch (SQLException e) {
                System.err.println("[ConnectionPool] Cảnh báo không thể tạo kết nối khởi tạo #" + (i + 1) + ": " + e.getMessage());
            }
        }
        System.out.println("[ConnectionPool] Khởi tạo thành công (" + idlePool.size() + "/" + maxPoolSize + " kết nối) trên node " + AppConfig.getNodeId());
    }

    public static ConnectionPool getInstance() {
        if (instance == null) {
            synchronized (ConnectionPool.class) {
                if (instance == null) {
                    instance = new ConnectionPool();
                }
            }
        }
        return instance;
    }

    private PooledConnection createPhysicalConnection() throws SQLException {
        Connection raw = DriverManager.getConnection(url, user, password);
        raw.setAutoCommit(true);
        totalConnections.incrementAndGet();
        totalCreated.incrementAndGet();
        return new PooledConnection(raw);
    }

    private void destroyPhysicalConnection(PooledConnection pc) {
        if (pc != null && pc.physical != null) {
            try {
                if (!pc.physical.isClosed()) {
                    pc.physical.close();
                }
            } catch (SQLException ignored) {
            } finally {
                totalConnections.decrementAndGet();
            }
        }
    }

    private boolean isConnectionHealthy(PooledConnection pc) {
        if (pc == null || pc.physical == null) {
            return false;
        }
        long idleDuration = System.currentTimeMillis() - pc.lastUsedAt;
        if (idleDuration > maxIdleMs) {
            return false;
        }
        try {
            return !pc.physical.isClosed() && pc.physical.isValid(2);
        } catch (SQLException e) {
            return false;
        }
    }

    /**
     * Mượn một Connection từ pool (được bọc proxy để conn.close() trả về pool).
     */
    public Connection getConnection() throws SQLException {
        if (shutdown.get()) {
            throw new SQLException("ConnectionPool đã đóng.");
        }

        long startNanos = System.nanoTime();
        long deadline = System.currentTimeMillis() + maxWaitMs;
        PooledConnection pc = null;

        while (pc == null) {
            // 1. Thử lấy ngay kết nối nhàn rỗi
            PooledConnection candidate = idlePool.poll();
            if (candidate != null) {
                if (isConnectionHealthy(candidate)) {
                    pc = candidate;
                    break;
                } else {
                    destroyPhysicalConnection(candidate);
                    continue;
                }
            }

            // 2. Nếu chưa đạt giới hạn maxPoolSize, tạo thêm kết nối mới
            int currentTotal = totalConnections.get();
            if (currentTotal < maxPoolSize) {
                if (totalConnections.compareAndSet(currentTotal, currentTotal + 1)) {
                    try {
                        Connection raw = DriverManager.getConnection(url, user, password);
                        raw.setAutoCommit(true);
                        totalCreated.incrementAndGet();
                        pc = new PooledConnection(raw);
                        break;
                    } catch (SQLException e) {
                        totalConnections.decrementAndGet();
                        throw e;
                    }
                }
                continue;
            }

            // 3. Đã đạt maxPoolSize -> chờ kết nối được trả về
            long remaining = deadline - System.currentTimeMillis();
            if (remaining <= 0) {
                waitTimeouts.incrementAndGet();
                throw new SQLException("Hết thời gian chờ kết nối từ ConnectionPool (" + maxWaitMs + "ms). Pool hiện đầy (" + maxPoolSize + ").");
            }
            try {
                candidate = idlePool.poll(Math.min(remaining, 250L), TimeUnit.MILLISECONDS);
                if (candidate != null) {
                    if (isConnectionHealthy(candidate)) {
                        pc = candidate;
                        break;
                    } else {
                        destroyPhysicalConnection(candidate);
                    }
                }
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
                throw new SQLException("Luồng bị gián đoạn khi chờ kết nối từ ConnectionPool.", e);
            }
        }

        totalWaitTimeNanos.addAndGet(System.nanoTime() - startNanos);
        totalBorrowed.incrementAndGet();
        int active = activeConnections.incrementAndGet();
        peakActive.accumulateAndGet(active, Math::max);

        return wrapProxy(pc);
    }

    private void releaseConnection(PooledConnection pc) {
        activeConnections.decrementAndGet();
        totalReturned.incrementAndGet();

        if (shutdown.get()) {
            destroyPhysicalConnection(pc);
            return;
        }

        try {
            if (!pc.physical.getAutoCommit()) {
                pc.physical.rollback();
                pc.physical.setAutoCommit(true);
            }
            pc.lastUsedAt = System.currentTimeMillis();
            if (!idlePool.offer(pc)) {
                destroyPhysicalConnection(pc);
            }
        } catch (SQLException e) {
            destroyPhysicalConnection(pc);
        }
    }

    private Connection wrapProxy(final PooledConnection pc) {
        final AtomicBoolean closed = new AtomicBoolean(false);
        InvocationHandler handler = new InvocationHandler() {
            @Override
            public Object invoke(Object proxy, Method method, Object[] args) throws Throwable {
                String name = method.getName();
                if ("close".equals(name)) {
                    if (closed.compareAndSet(false, true)) {
                        releaseConnection(pc);
                    }
                    return null;
                }
                if ("isClosed".equals(name)) {
                    return closed.get() || pc.physical.isClosed();
                }
                if (closed.get()) {
                    throw new SQLException("Kết nối đã được trả về ConnectionPool.");
                }
                try {
                    return method.invoke(pc.physical, args);
                } catch (InvocationTargetException e) {
                    throw e.getTargetException();
                }
            }
        };

        return (Connection) Proxy.newProxyInstance(
            Connection.class.getClassLoader(),
            new Class<?>[]{Connection.class},
            handler
        );
    }

    public void shutdown() {
        if (shutdown.compareAndSet(false, true)) {
            PooledConnection pc;
            while ((pc = idlePool.poll()) != null) {
                destroyPhysicalConnection(pc);
            }
            System.out.println("[ConnectionPool] Đã giải phóng toàn bộ kết nối.");
            instance = null;
        }
    }

    // ========================================================================
    // Chỉ số giám sát (Metrics) cho Admin Dashboard & /health
    // ========================================================================
    public int getInitialSize() { return initialSize; }
    public int getMaxPoolSize() { return maxPoolSize; }
    public int getAvailableCount() { return idlePool.size(); }
    public int getActiveCount() { return activeConnections.get(); }
    public int getTotalConnections() { return totalConnections.get(); }
    public int getPeakActive() { return peakActive.get(); }
    public long getTotalCreated() { return totalCreated.get(); }
    public long getTotalBorrowed() { return totalBorrowed.get(); }
    public long getTotalReturned() { return totalReturned.get(); }
    public long getWaitTimeouts() { return waitTimeouts.get(); }

    public double getAvgWaitTimeMs() {
        long borrowed = totalBorrowed.get();
        if (borrowed == 0) return 0.0;
        return (totalWaitTimeNanos.get() / (double) borrowed) / 1_000_000.0;
    }
}
