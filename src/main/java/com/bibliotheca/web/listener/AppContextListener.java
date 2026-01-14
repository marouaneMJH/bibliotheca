package com.bibliotheca.web.listener;

import jakarta.servlet.ServletContext;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

/**
 * Application lifecycle listener.
 * Initializes and cleans up application resources.
 * 
 * NOTE: Using mock data - JPA initialization disabled.
 */
@WebListener
public class AppContextListener implements ServletContextListener {
    
    private static final Logger logger = LoggerFactory.getLogger(AppContextListener.class);
    
    @Override
    public void contextInitialized(ServletContextEvent sce) {
        ServletContext ctx = sce.getServletContext();
        
        logger.info("===========================================");
        logger.info("Bibliotheca - Starting up (MOCK MODE)...");
        logger.info("===========================================");
        
        try {
            // Initialize file storage directory
            initializeStorage(ctx);
            
            // Store context path for JSPs
            ctx.setAttribute("contextPath", ctx.getContextPath());
            
            logger.info("Bibliotheca started successfully with mock data!");
            
        } catch (Exception e) {
            logger.error("Failed to initialize application", e);
            throw new RuntimeException("Application startup failed", e);
        }
    }
    
    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        logger.info("===========================================");
        logger.info("Bibliotheca - Shutting down...");
        logger.info("===========================================");
        
        logger.info("Bibliotheca shutdown complete");
    }
    
    private void initializeStorage(ServletContext ctx) {
        String storagePath = ctx.getInitParameter("storage.basePath");
        if (storagePath == null || storagePath.isEmpty()) {
            storagePath = "/var/lib/bibliotheca/storage";
        }
        
        Path storageDir = Paths.get(storagePath);
        
        try {
            if (!Files.exists(storageDir)) {
                Files.createDirectories(storageDir);
                logger.info("Created storage directory: {}", storagePath);
            }
            
            // Create subdirectories
            Files.createDirectories(storageDir.resolve("books"));
            Files.createDirectories(storageDir.resolve("covers"));
            Files.createDirectories(storageDir.resolve("temp"));
            
            ctx.setAttribute("storagePath", storagePath);
            logger.info("Storage initialized at: {}", storagePath);
            
        } catch (IOException e) {
            logger.warn("Could not create storage directory: {}. Using temp directory.", storagePath);
            String tempDir = System.getProperty("java.io.tmpdir") + "/bibliotheca";
            try {
                Files.createDirectories(Paths.get(tempDir));
                Files.createDirectories(Paths.get(tempDir, "books"));
                Files.createDirectories(Paths.get(tempDir, "covers"));
                Files.createDirectories(Paths.get(tempDir, "temp"));
                ctx.setAttribute("storagePath", tempDir);
                logger.info("Using temp storage: {}", tempDir);
            } catch (IOException ex) {
                logger.error("Failed to create temp storage", ex);
            }
        }
    }
}
