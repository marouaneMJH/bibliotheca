package com.bibliotheca.service;

import com.bibliotheca.service.exception.ServiceException;
import com.bibliotheca.service.exception.ValidationException;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * Generic service interface for common CRUD operations.
 *
 * @param <T>  Entity type
 * @param <D>  DTO type for create/update
 */
public interface GenericService<T, D> {

    /**
     * Creates a new entity.
     * 
     * @param dto Data transfer object with entity data
     * @return Created entity
     * @throws ValidationException if validation fails
     * @throws ServiceException if operation fails
     */
    T create(D dto) throws ValidationException, ServiceException;

    /**
     * Updates an existing entity.
     * 
     * @param id Entity identifier
     * @param dto Data transfer object with updated data
     * @return Updated entity
     * @throws ValidationException if validation fails
     * @throws ServiceException if operation fails
     */
    T update(UUID id, D dto) throws ValidationException, ServiceException;

    /**
     * Finds entity by ID.
     * 
     * @param id Entity identifier
     * @return Optional containing entity if found
     */
    Optional<T> findById(UUID id);

    /**
     * Retrieves all entities with pagination.
     * 
     * @param page Page number (0-based)
     * @param pageSize Page size
     * @return List of entities
     */
    List<T> findAll(int page, int pageSize);

    /**
     * Counts all entities.
     * 
     * @return Total count
     */
    long count();

    /**
     * Deletes entity by ID.
     * 
     * @param id Entity identifier
     * @throws ServiceException if operation fails
     */
    void delete(UUID id) throws ServiceException;
}
