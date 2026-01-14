package com.bibliotheca.web.filter;

import com.bibliotheca.persistence.util.EntityManagerProvider;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.slf4j.MDC;

import java.io.IOException;
import java.util.UUID;

/**
 * Filter for managing JPA transactions per request.
 * Also handles request logging and MDC context.
 */
@WebFilter(urlPatterns = "/*", filterName = "TransactionFilter")
public class TransactionFilter implements Filter {

    private static final Logger logger = LoggerFactory.getLogger(TransactionFilter.class);

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        logger.info("TransactionFilter initialized");
        EntityManagerProvider.initialize();
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        String requestId = UUID.randomUUID().toString().substring(0, 8);
        
        // Set MDC for logging context
        MDC.put("requestId", requestId);
        MDC.put("method", httpRequest.getMethod());
        MDC.put("uri", httpRequest.getRequestURI());

        long startTime = System.currentTimeMillis();
        logger.debug("Request started: {} {}", httpRequest.getMethod(), httpRequest.getRequestURI());

        try {
            // Begin transaction
            EntityManagerProvider.beginTransaction();
            
            chain.doFilter(request, response);
            
            // Commit if transaction is still active
            if (EntityManagerProvider.isTransactionActive()) {
                EntityManagerProvider.commitTransaction();
            }
            
        } catch (Exception e) {
            // Rollback on any error
            if (EntityManagerProvider.isTransactionActive()) {
                logger.warn("Rolling back transaction due to error");
                EntityManagerProvider.rollbackTransaction();
            }
            throw e;
        } finally {
            // Always close EntityManager
            EntityManagerProvider.closeEntityManager();
            
            long duration = System.currentTimeMillis() - startTime;
            logger.debug("Request completed in {}ms", duration);
            
            MDC.clear();
        }
    }

    @Override
    public void destroy() {
        logger.info("TransactionFilter destroyed");
        EntityManagerProvider.shutdown();
    }
}
