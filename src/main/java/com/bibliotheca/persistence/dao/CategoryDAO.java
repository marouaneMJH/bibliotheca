package com.bibliotheca.persistence.dao;

import com.bibliotheca.domain.entity.Category;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * DAO interface for Category entity.
 */
public interface CategoryDAO extends GenericDAO<Category, UUID> {

    /**
     * Finds root categories (no parent).
     */
    List<Category> findRootCategories();

    /**
     * Finds children of a category.
     */
    List<Category> findChildren(UUID parentId);

    /**
     * Finds category by name within a parent.
     */
    Optional<Category> findByNameAndParent(String name, UUID parentId);

    /**
     * Finds category by path.
     */
    Optional<Category> findByPath(String path);

    /**
     * Finds categories by name (partial match).
     */
    List<Category> findByNameContaining(String name);

    /**
     * Gets the full category tree.
     */
    List<Category> findAllWithHierarchy();

    /**
     * Gets all descendants of a category.
     */
    List<Category> findDescendants(UUID categoryId);
}
