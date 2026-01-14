package com.bibliotheca.persistence.dao.impl;

import com.bibliotheca.domain.entity.Label;
import com.bibliotheca.persistence.dao.AbstractDAO;
import com.bibliotheca.persistence.dao.LabelDAO;
import com.bibliotheca.persistence.util.EntityManagerProvider;

import jakarta.persistence.EntityManager;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * JPA implementation of LabelDAO.
 */
public class LabelDAOImpl extends AbstractDAO<Label, UUID> implements LabelDAO {

    @Override
    protected EntityManager getEntityManager() {
        return EntityManagerProvider.getEntityManager();
    }

    @Override
    public Optional<Label> findByName(String name) {
        String jpql = "SELECT l FROM Label l WHERE LOWER(l.name) = LOWER(:name)";
        return getEntityManager().createQuery(jpql, Label.class)
                .setParameter("name", name.toLowerCase().trim())
                .getResultStream()
                .findFirst();
    }

    @Override
    public List<Label> findByNameContaining(String name) {
        String jpql = "SELECT l FROM Label l WHERE LOWER(l.name) LIKE LOWER(:name) ORDER BY l.name";
        return getEntityManager().createQuery(jpql, Label.class)
                .setParameter("name", "%" + name + "%")
                .getResultList();
    }

    @Override
    public List<Label> findMostUsed(int limit) {
        String jpql = "SELECT l FROM Label l ORDER BY SIZE(l.books) DESC";
        return getEntityManager().createQuery(jpql, Label.class)
                .setMaxResults(limit)
                .getResultList();
    }

    @Override
    public List<Label> findWithBooks() {
        String jpql = "SELECT DISTINCT l FROM Label l WHERE SIZE(l.books) > 0 ORDER BY l.name";
        return getEntityManager().createQuery(jpql, Label.class)
                .getResultList();
    }

    @Override
    public Label getOrCreate(String name) {
        return findByName(name).orElseGet(() -> {
            Label label = new Label(name);
            return save(label);
        });
    }
}
