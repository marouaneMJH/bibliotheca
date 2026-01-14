package com.bibliotheca.persistence.dao.impl;

import com.bibliotheca.domain.entity.Category;
import com.bibliotheca.persistence.dao.AbstractDAO;
import com.bibliotheca.persistence.dao.CategoryDAO;
import com.bibliotheca.persistence.util.EntityManagerProvider;

import jakarta.persistence.EntityManager;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * JPA implementation of CategoryDAO.
 */
public class CategoryDAOImpl extends AbstractDAO<Category, UUID> implements CategoryDAO {

    @Override
    protected EntityManager getEntityManager() {
        return EntityManagerProvider.getEntityManager();
    }

    @Override
    public List<Category> findRootCategories() {
        String jpql = "SELECT c FROM Category c WHERE c.parent IS NULL ORDER BY c.name";
        return getEntityManager().createQuery(jpql, Category.class)
                .getResultList();
    }

    @Override
    public List<Category> findChildren(UUID parentId) {
        String jpql = "SELECT c FROM Category c WHERE c.parent.id = :parentId ORDER BY c.name";
        return getEntityManager().createQuery(jpql, Category.class)
                .setParameter("parentId", parentId)
                .getResultList();
    }

    @Override
    public Optional<Category> findByNameAndParent(String name, UUID parentId) {
        String jpql;
        if (parentId == null) {
            jpql = "SELECT c FROM Category c WHERE LOWER(c.name) = LOWER(:name) AND c.parent IS NULL";
            return getEntityManager().createQuery(jpql, Category.class)
                    .setParameter("name", name)
                    .getResultStream()
                    .findFirst();
        } else {
            jpql = "SELECT c FROM Category c WHERE LOWER(c.name) = LOWER(:name) AND c.parent.id = :parentId";
            return getEntityManager().createQuery(jpql, Category.class)
                    .setParameter("name", name)
                    .setParameter("parentId", parentId)
                    .getResultStream()
                    .findFirst();
        }
    }

    @Override
    public Optional<Category> findByPath(String path) {
        String jpql = "SELECT c FROM Category c WHERE c.path = :path";
        return getEntityManager().createQuery(jpql, Category.class)
                .setParameter("path", path)
                .getResultStream()
                .findFirst();
    }

    @Override
    public List<Category> findByNameContaining(String name) {
        String jpql = "SELECT c FROM Category c WHERE LOWER(c.name) LIKE LOWER(:name) ORDER BY c.path";
        return getEntityManager().createQuery(jpql, Category.class)
                .setParameter("name", "%" + name + "%")
                .getResultList();
    }

    @Override
    public List<Category> findAllWithHierarchy() {
        String jpql = "SELECT c FROM Category c LEFT JOIN FETCH c.children ORDER BY c.depth, c.name";
        return getEntityManager().createQuery(jpql, Category.class)
                .getResultList();
    }

    @Override
    public List<Category> findDescendants(UUID categoryId) {
        // Use materialized path for efficient descendant lookup
        String jpql = """
            SELECT c FROM Category c 
            WHERE c.path LIKE (SELECT CONCAT(cat.path, '/%') FROM Category cat WHERE cat.id = :categoryId)
            ORDER BY c.path
            """;
        return getEntityManager().createQuery(jpql, Category.class)
                .setParameter("categoryId", categoryId)
                .getResultList();
    }
}
