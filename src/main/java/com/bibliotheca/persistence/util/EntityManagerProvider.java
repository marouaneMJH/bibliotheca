package com.bibliotheca.persistence.util;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.persistence.Persistence;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Thread-safe EntityManager provider using ThreadLocal pattern.
 * Ensures one EntityManager per thread for request-scoped transactions.
 */
public final class EntityManagerProvider {

    private static final Logger logger = LoggerFactory.getLogger(EntityManagerProvider.class);
    private static final String PERSISTENCE_UNIT = "bibliotheca-pu";

    private static EntityManagerFactory emf;
    private static final ThreadLocal<EntityManager> threadLocalEntityManager = new ThreadLocal<>();

    private EntityManagerProvider() {
        // Utility class
    }

    /**
     * Initializes the EntityManagerFactory.
     * Should be called once at application startup.
     */
    public static synchronized void initialize() {
        if (emf == null || !emf.isOpen()) {
            logger.info("Initializing EntityManagerFactory for persistence unit: {}", PERSISTENCE_UNIT);
            emf = Persistence.createEntityManagerFactory(PERSISTENCE_UNIT);
            logger.info("EntityManagerFactory initialized successfully");
        }
    }

    /**
     * Gets the EntityManager for the current thread.
     * Creates a new one if none exists.
     */
    public static EntityManager getEntityManager() {
        EntityManager em = threadLocalEntityManager.get();
        if (em == null || !em.isOpen()) {
            if (emf == null) {
                initialize();
            }
            em = emf.createEntityManager();
            threadLocalEntityManager.set(em);
        }
        return em;
    }

    /**
     * Closes the EntityManager for the current thread.
     * Should be called at the end of each request.
     */
    public static void closeEntityManager() {
        EntityManager em = threadLocalEntityManager.get();
        if (em != null && em.isOpen()) {
            em.close();
        }
        threadLocalEntityManager.remove();
    }

    /**
     * Begins a transaction on the current thread's EntityManager.
     */
    public static void beginTransaction() {
        EntityManager em = getEntityManager();
        if (!em.getTransaction().isActive()) {
            em.getTransaction().begin();
        }
    }

    /**
     * Commits the transaction on the current thread's EntityManager.
     */
    public static void commitTransaction() {
        EntityManager em = threadLocalEntityManager.get();
        if (em != null && em.getTransaction().isActive()) {
            em.getTransaction().commit();
        }
    }

    /**
     * Rolls back the transaction on the current thread's EntityManager.
     */
    public static void rollbackTransaction() {
        EntityManager em = threadLocalEntityManager.get();
        if (em != null && em.getTransaction().isActive()) {
            em.getTransaction().rollback();
        }
    }

    /**
     * Checks if a transaction is active on the current thread.
     */
    public static boolean isTransactionActive() {
        EntityManager em = threadLocalEntityManager.get();
        return em != null && em.getTransaction().isActive();
    }

    /**
     * Shuts down the EntityManagerFactory.
     * Should be called at application shutdown.
     */
    public static synchronized void shutdown() {
        logger.info("Shutting down EntityManagerFactory");
        closeEntityManager();
        if (emf != null && emf.isOpen()) {
            emf.close();
        }
        emf = null;
        logger.info("EntityManagerFactory shutdown complete");
    }
}
