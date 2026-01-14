package com.bibliotheca.persistence.dao;

import com.bibliotheca.domain.entity.Book;
import com.bibliotheca.domain.entity.BookFormat;

import java.util.List;
import java.util.UUID;

/**
 * DAO interface for Book entity with specialized query methods.
 */
public interface BookDAO extends GenericDAO<Book, UUID> {

    /**
     * Finds books by title (case-insensitive partial match).
     */
    List<Book> findByTitleContaining(String title, int page, int pageSize);

    /**
     * Finds all books by a specific author.
     */
    List<Book> findByAuthorId(UUID authorId, int page, int pageSize);

    /**
     * Finds all books in a specific category (including subcategories).
     */
    List<Book> findByCategoryId(UUID categoryId, int page, int pageSize);

    /**
     * Finds all books with a specific label.
     */
    List<Book> findByLabelId(UUID labelId, int page, int pageSize);

    /**
     * Finds books by multiple labels (AND logic - must have all labels).
     */
    List<Book> findByLabelIds(List<UUID> labelIds, int page, int pageSize);

    /**
     * Finds all favorite books.
     */
    List<Book> findFavorites(int page, int pageSize);

    /**
     * Finds books by format.
     */
    List<Book> findByFormat(BookFormat format, int page, int pageSize);

    /**
     * Finds physical books with zero stock.
     */
    List<Book> findOutOfStock();

    /**
     * Finds physical books with stock below threshold.
     */
    List<Book> findLowStock(int threshold);

    /**
     * Finds recently added books.
     */
    List<Book> findRecentlyAdded(int limit);

    /**
     * Finds recently read books.
     */
    List<Book> findRecentlyRead(int limit);

    /**
     * Full-text search across title, description, and author names.
     */
    List<Book> search(String query, int page, int pageSize);

    /**
     * Advanced filtering with multiple criteria.
     */
    List<Book> findWithFilters(BookFilterCriteria criteria, int page, int pageSize);

    /**
     * Counts books matching filter criteria.
     */
    long countWithFilters(BookFilterCriteria criteria);

    /**
     * Counts books by author.
     */
    long countByAuthorId(UUID authorId);

    /**
     * Counts books by category.
     */
    long countByCategoryId(UUID categoryId);
}
