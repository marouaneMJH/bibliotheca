package com.bibliotheca.persistence.dao.impl;

import com.bibliotheca.domain.entity.Book;
import com.bibliotheca.domain.entity.BookFormat;
import com.bibliotheca.persistence.dao.AbstractDAO;
import com.bibliotheca.persistence.dao.BookDAO;
import com.bibliotheca.persistence.dao.BookFilterCriteria;
import com.bibliotheca.persistence.util.EntityManagerProvider;

import jakarta.persistence.EntityManager;
import jakarta.persistence.TypedQuery;
import jakarta.persistence.criteria.*;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

/**
 * JPA implementation of BookDAO.
 * Provides comprehensive query capabilities for books.
 */
public class BookDAOImpl extends AbstractDAO<Book, UUID> implements BookDAO {

    @Override
    protected EntityManager getEntityManager() {
        return EntityManagerProvider.getEntityManager();
    }

    @Override
    public List<Book> findByTitleContaining(String title, int page, int pageSize) {
        String jpql = "SELECT b FROM Book b WHERE LOWER(b.title) LIKE LOWER(:title) ORDER BY b.title";
        return getEntityManager().createQuery(jpql, Book.class)
                .setParameter("title", "%" + title + "%")
                .setFirstResult(page * pageSize)
                .setMaxResults(pageSize)
                .getResultList();
    }

    @Override
    public List<Book> findByAuthorId(UUID authorId, int page, int pageSize) {
        String jpql = "SELECT DISTINCT b FROM Book b JOIN b.authors a WHERE a.id = :authorId ORDER BY b.title";
        return getEntityManager().createQuery(jpql, Book.class)
                .setParameter("authorId", authorId)
                .setFirstResult(page * pageSize)
                .setMaxResults(pageSize)
                .getResultList();
    }

    @Override
    public List<Book> findByCategoryId(UUID categoryId, int page, int pageSize) {
        // Include books from subcategories using category path
        String jpql = """
            SELECT DISTINCT b FROM Book b 
            JOIN b.categories c 
            WHERE c.id = :categoryId 
               OR c.path LIKE (SELECT CONCAT(cat.path, '/%') FROM Category cat WHERE cat.id = :categoryId)
            ORDER BY b.title
            """;
        return getEntityManager().createQuery(jpql, Book.class)
                .setParameter("categoryId", categoryId)
                .setFirstResult(page * pageSize)
                .setMaxResults(pageSize)
                .getResultList();
    }

    @Override
    public List<Book> findByLabelId(UUID labelId, int page, int pageSize) {
        String jpql = "SELECT DISTINCT b FROM Book b JOIN b.labels l WHERE l.id = :labelId ORDER BY b.title";
        return getEntityManager().createQuery(jpql, Book.class)
                .setParameter("labelId", labelId)
                .setFirstResult(page * pageSize)
                .setMaxResults(pageSize)
                .getResultList();
    }

    @Override
    public List<Book> findByLabelIds(List<UUID> labelIds, int page, int pageSize) {
        if (labelIds == null || labelIds.isEmpty()) {
            return List.of();
        }
        // Books that have ALL specified labels
        String jpql = """
            SELECT b FROM Book b 
            WHERE (SELECT COUNT(DISTINCT l.id) FROM Book b2 JOIN b2.labels l WHERE b2 = b AND l.id IN :labelIds) = :labelCount
            ORDER BY b.title
            """;
        return getEntityManager().createQuery(jpql, Book.class)
                .setParameter("labelIds", labelIds)
                .setParameter("labelCount", (long) labelIds.size())
                .setFirstResult(page * pageSize)
                .setMaxResults(pageSize)
                .getResultList();
    }

    @Override
    public List<Book> findFavorites(int page, int pageSize) {
        String jpql = "SELECT b FROM Book b WHERE b.favorite = true ORDER BY b.title";
        return getEntityManager().createQuery(jpql, Book.class)
                .setFirstResult(page * pageSize)
                .setMaxResults(pageSize)
                .getResultList();
    }

    @Override
    public List<Book> findByFormat(BookFormat format, int page, int pageSize) {
        String jpql = "SELECT b FROM Book b WHERE b.format = :format ORDER BY b.title";
        return getEntityManager().createQuery(jpql, Book.class)
                .setParameter("format", format)
                .setFirstResult(page * pageSize)
                .setMaxResults(pageSize)
                .getResultList();
    }

    @Override
    public List<Book> findOutOfStock() {
        String jpql = "SELECT b FROM Book b WHERE b.physical = true AND (b.physicalQuantity IS NULL OR b.physicalQuantity = 0) ORDER BY b.title";
        return getEntityManager().createQuery(jpql, Book.class)
                .getResultList();
    }

    @Override
    public List<Book> findLowStock(int threshold) {
        String jpql = "SELECT b FROM Book b WHERE b.physical = true AND b.physicalQuantity <= :threshold ORDER BY b.physicalQuantity ASC";
        return getEntityManager().createQuery(jpql, Book.class)
                .setParameter("threshold", threshold)
                .getResultList();
    }

    @Override
    public List<Book> findRecentlyAdded(int limit) {
        String jpql = "SELECT b FROM Book b ORDER BY b.createdAt DESC";
        return getEntityManager().createQuery(jpql, Book.class)
                .setMaxResults(limit)
                .getResultList();
    }

    @Override
    public List<Book> findRecentlyRead(int limit) {
        String jpql = "SELECT b FROM Book b WHERE b.lastReadAt IS NOT NULL ORDER BY b.lastReadAt DESC";
        return getEntityManager().createQuery(jpql, Book.class)
                .setMaxResults(limit)
                .getResultList();
    }

    @Override
    public List<Book> search(String query, int page, int pageSize) {
        String jpql = """
            SELECT DISTINCT b FROM Book b 
            LEFT JOIN b.authors a 
            WHERE LOWER(b.title) LIKE LOWER(:query) 
               OR LOWER(b.description) LIKE LOWER(:query)
               OR LOWER(a.name) LIKE LOWER(:query)
               OR LOWER(b.isbn) LIKE LOWER(:query)
            ORDER BY b.title
            """;
        return getEntityManager().createQuery(jpql, Book.class)
                .setParameter("query", "%" + query + "%")
                .setFirstResult(page * pageSize)
                .setMaxResults(pageSize)
                .getResultList();
    }

    @Override
    public List<Book> findWithFilters(BookFilterCriteria criteria, int page, int pageSize) {
        CriteriaBuilder cb = getEntityManager().getCriteriaBuilder();
        CriteriaQuery<Book> cq = cb.createQuery(Book.class);
        Root<Book> book = cq.from(Book.class);

        List<Predicate> predicates = buildPredicates(cb, book, criteria);
        
        if (!predicates.isEmpty()) {
            cq.where(cb.and(predicates.toArray(new Predicate[0])));
        }

        // Sorting
        if (criteria.getSortBy() != null) {
            if (criteria.isAscending()) {
                cq.orderBy(cb.asc(book.get(criteria.getSortBy())));
            } else {
                cq.orderBy(cb.desc(book.get(criteria.getSortBy())));
            }
        }

        cq.distinct(true);

        return getEntityManager().createQuery(cq)
                .setFirstResult(page * pageSize)
                .setMaxResults(pageSize)
                .getResultList();
    }

    @Override
    public long countWithFilters(BookFilterCriteria criteria) {
        CriteriaBuilder cb = getEntityManager().getCriteriaBuilder();
        CriteriaQuery<Long> cq = cb.createQuery(Long.class);
        Root<Book> book = cq.from(Book.class);

        List<Predicate> predicates = buildPredicates(cb, book, criteria);
        
        cq.select(cb.countDistinct(book));
        
        if (!predicates.isEmpty()) {
            cq.where(cb.and(predicates.toArray(new Predicate[0])));
        }

        return getEntityManager().createQuery(cq).getSingleResult();
    }

    @Override
    public long countByAuthorId(UUID authorId) {
        String jpql = "SELECT COUNT(DISTINCT b) FROM Book b JOIN b.authors a WHERE a.id = :authorId";
        return getEntityManager().createQuery(jpql, Long.class)
                .setParameter("authorId", authorId)
                .getSingleResult();
    }

    @Override
    public long countByCategoryId(UUID categoryId) {
        String jpql = """
            SELECT COUNT(DISTINCT b) FROM Book b 
            JOIN b.categories c 
            WHERE c.id = :categoryId 
               OR c.path LIKE (SELECT CONCAT(cat.path, '/%') FROM Category cat WHERE cat.id = :categoryId)
            """;
        return getEntityManager().createQuery(jpql, Long.class)
                .setParameter("categoryId", categoryId)
                .getSingleResult();
    }

    private List<Predicate> buildPredicates(CriteriaBuilder cb, Root<Book> book, BookFilterCriteria criteria) {
        List<Predicate> predicates = new ArrayList<>();

        if (criteria.getTitleQuery() != null && !criteria.getTitleQuery().isBlank()) {
            predicates.add(cb.like(cb.lower(book.get("title")), 
                "%" + criteria.getTitleQuery().toLowerCase() + "%"));
        }

        if (criteria.getAuthorIds() != null && !criteria.getAuthorIds().isEmpty()) {
            Join<?, ?> authors = book.join("authors");
            predicates.add(authors.get("id").in(criteria.getAuthorIds()));
        }

        if (criteria.getCategoryIds() != null && !criteria.getCategoryIds().isEmpty()) {
            Join<?, ?> categories = book.join("categories");
            predicates.add(categories.get("id").in(criteria.getCategoryIds()));
        }

        if (criteria.getLabelIds() != null && !criteria.getLabelIds().isEmpty()) {
            Join<?, ?> labels = book.join("labels");
            predicates.add(labels.get("id").in(criteria.getLabelIds()));
        }

        if (criteria.getFormat() != null) {
            predicates.add(cb.equal(book.get("format"), criteria.getFormat()));
        }

        if (criteria.getLanguage() != null) {
            predicates.add(cb.equal(book.get("language"), criteria.getLanguage()));
        }

        if (criteria.getYearFrom() != null) {
            predicates.add(cb.greaterThanOrEqualTo(book.get("publicationYear"), criteria.getYearFrom()));
        }

        if (criteria.getYearTo() != null) {
            predicates.add(cb.lessThanOrEqualTo(book.get("publicationYear"), criteria.getYearTo()));
        }

        if (criteria.getPhysical() != null) {
            predicates.add(cb.equal(book.get("physical"), criteria.getPhysical()));
        }

        if (criteria.getHasDigitalCopy() != null && criteria.getHasDigitalCopy()) {
            predicates.add(cb.isNotNull(book.get("filePath")));
        }

        if (criteria.getFavorite() != null) {
            predicates.add(cb.equal(book.get("favorite"), criteria.getFavorite()));
        }

        if (criteria.getInStock() != null) {
            if (criteria.getInStock()) {
                predicates.add(cb.and(
                    cb.equal(book.get("physical"), true),
                    cb.greaterThan(book.get("physicalQuantity"), 0)
                ));
            } else {
                predicates.add(cb.and(
                    cb.equal(book.get("physical"), true),
                    cb.or(
                        cb.isNull(book.get("physicalQuantity")),
                        cb.equal(book.get("physicalQuantity"), 0)
                    )
                ));
            }
        }

        return predicates;
    }
}
