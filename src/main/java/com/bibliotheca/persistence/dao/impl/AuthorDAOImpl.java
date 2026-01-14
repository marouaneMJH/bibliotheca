package com.bibliotheca.persistence.dao.impl;

import com.bibliotheca.domain.entity.Author;
import com.bibliotheca.persistence.dao.AbstractDAO;
import com.bibliotheca.persistence.dao.AuthorDAO;
import com.bibliotheca.persistence.util.EntityManagerProvider;

import jakarta.persistence.EntityManager;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * JPA implementation of AuthorDAO.
 */
public class AuthorDAOImpl extends AbstractDAO<Author, UUID> implements AuthorDAO {

    @Override
    protected EntityManager getEntityManager() {
        return EntityManagerProvider.getEntityManager();
    }

    @Override
    public List<Author> findByNameContaining(String name, int page, int pageSize) {
        String jpql = "SELECT a FROM Author a WHERE LOWER(a.name) LIKE LOWER(:name) ORDER BY a.name";
        return getEntityManager().createQuery(jpql, Author.class)
                .setParameter("name", "%" + name + "%")
                .setFirstResult(page * pageSize)
                .setMaxResults(pageSize)
                .getResultList();
    }

    @Override
    public Optional<Author> findByName(String name) {
        String jpql = "SELECT a FROM Author a WHERE LOWER(a.name) = LOWER(:name)";
        return getEntityManager().createQuery(jpql, Author.class)
                .setParameter("name", name)
                .getResultStream()
                .findFirst();
    }

    @Override
    public List<Author> findByNationality(String nationality, int page, int pageSize) {
        String jpql = "SELECT a FROM Author a WHERE a.nationality = :nationality ORDER BY a.name";
        return getEntityManager().createQuery(jpql, Author.class)
                .setParameter("nationality", nationality)
                .setFirstResult(page * pageSize)
                .setMaxResults(pageSize)
                .getResultList();
    }

    @Override
    public List<Author> findWithBooks(int page, int pageSize) {
        String jpql = "SELECT DISTINCT a FROM Author a WHERE SIZE(a.books) > 0 ORDER BY a.name";
        return getEntityManager().createQuery(jpql, Author.class)
                .setFirstResult(page * pageSize)
                .setMaxResults(pageSize)
                .getResultList();
    }

    @Override
    public List<Author> findMostProlific(int limit) {
        String jpql = "SELECT a FROM Author a ORDER BY SIZE(a.books) DESC";
        return getEntityManager().createQuery(jpql, Author.class)
                .setMaxResults(limit)
                .getResultList();
    }

    @Override
    public List<String> findAllNationalities() {
        String jpql = "SELECT DISTINCT a.nationality FROM Author a WHERE a.nationality IS NOT NULL ORDER BY a.nationality";
        return getEntityManager().createQuery(jpql, String.class)
                .getResultList();
    }
}
