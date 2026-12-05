package com.trotot.controller;

import com.trotot.config.AppConfig;
import com.trotot.config.ConnectionPool;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.Locale;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Endpoint kiểm tra sức khỏe (Health Check) cho Apache mod_proxy_balancer
 * và trả về thông số Connection Pool dạng JSON.
 */
public class HealthServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        ConnectionPool pool = ConnectionPool.getInstance();
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");

        try (PrintWriter out = response.getWriter()) {
            out.printf(Locale.US,
                "{\"status\":\"UP\",\"nodeId\":\"%s\",\"pool\":{\"active\":%d,\"available\":%d,\"total\":%d,\"max\":%d,\"peakActive\":%d,\"totalBorrowed\":%d,\"totalReturned\":%d,\"waitTimeouts\":%d,\"avgWaitMs\":%.3f}}",
                AppConfig.getNodeId(),
                pool.getActiveCount(),
                pool.getAvailableCount(),
                pool.getTotalConnections(),
                pool.getMaxPoolSize(),
                pool.getPeakActive(),
                pool.getTotalBorrowed(),
                pool.getTotalReturned(),
                pool.getWaitTimeouts(),
                pool.getAvgWaitTimeMs()
            );
        }
    }
}
