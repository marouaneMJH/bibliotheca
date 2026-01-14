package com.bibliotheca.persistence.dao;

import com.bibliotheca.domain.entity.Label;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * DAO interface for Label entity.
 */
public interface LabelDAO extends GenericDAO<Label, UUID> {

    /**
     * Finds label by exact name.
     */
    Optional<Label> findByName(String name);

    /**
     * Finds labels by name (partial match).
     */
    List<Label> findByNameContaining(String name);

    /**
     * Finds most used labels.
     */
    List<Label> findMostUsed(int limit);

    /**
     * Finds labels with at least one book.
     */
    List<Label> findWithBooks();

    /**
     * Gets or creates a label by name.
     */
    Label getOrCreate(String name);
}
