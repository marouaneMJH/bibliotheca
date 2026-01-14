package com.bibliotheca.persistence.dao;

import com.bibliotheca.domain.entity.Author;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * DAO interface for Author entity.
 */
public interface AuthorDAO extends GenericDAO<Author, UUID> {

    /**
     * Finds authors by name (case-insensitive partial match).
     */
    List<Author> findByNameContaining(String name, int page, int pageSize);

    /**
     * Finds author by exact name.
     */
    Optional<Author> findByName(String name);

    /**
     * Finds authors by nationality.
     */
    List<Author> findByNationality(String nationality, int page, int pageSize);

    /**
     * Finds authors with at least one book.
     */
    List<Author> findWithBooks(int page, int pageSize);

    /**
     * Finds most prolific authors (by book count).
     */
    List<Author> findMostProlific(int limit);

    /**
     * Gets all unique nationalities.
     */
    List<String> findAllNationalities();
}
