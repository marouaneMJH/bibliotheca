package com.bibliotheca.persistence.dao;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * Generic DAO interface defining common CRUD operations.
 * All entity-specific DAOs extend this interface.
 *
 * @param <T>  Entity type
 * @param <ID> Entity identifier type
 */
public interface GenericDAO<T, ID> {

    /**
     * Persists a new entity.
     */
    T save(T entity);

    /**
     * Updates an existing entity.
     */
    T update(T entity);

    /**
     * Finds entity by its identifier.
     */
    Optional<T> findById(ID id);

    /**
     * Retrieves all entities.
     */
    List<T> findAll();

    /**
     * Retrieves entities with pagination.
     */
    List<T> findAll(int page, int pageSize);

    /**
     * Retrieves entities with pagination and sorting.
     */
    List<T> findAll(int page, int pageSize, String sortBy, boolean ascending);

    /**
     * Counts all entities.
     */
    long count();

    /**
     * Deletes an entity by its identifier.
     */
    void deleteById(ID id);

    /**
     * Deletes an entity.
     */
    void delete(T entity);

    /**
     * Checks if an entity exists by its identifier.
     */
    boolean existsById(ID id);

    /**
     * Flushes pending changes to the database.
     */
    void flush();
}
