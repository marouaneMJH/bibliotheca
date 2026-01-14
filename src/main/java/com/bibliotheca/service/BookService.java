package com.bibliotheca.service;

import com.bibliotheca.domain.entity.Book;
import com.bibliotheca.domain.entity.BookFormat;
import com.bibliotheca.persistence.dao.BookFilterCriteria;
import com.bibliotheca.service.dto.BookDTO;
import com.bibliotheca.service.exception.ServiceException;
import com.bibliotheca.service.exception.ValidationException;

import java.io.InputStream;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * Service interface for Book operations.
 * Handles all book-related business logic.
 */
public interface BookService extends GenericService<Book, BookDTO> {

    /**
     * Uploads a book file (PDF or EPUB).
     *
     * @param bookId      Book to attach file to
     * @param inputStream File input stream
     * @param fileName    Original file name
     * @param fileSize    File size in bytes
     * @return Updated book
     * @throws ServiceException if upload fails
     */
    Book uploadBookFile(UUID bookId, InputStream inputStream, String fileName, long fileSize)
            throws ServiceException;

    /**
     * Uploads a cover image for a book.
     *
     * @param bookId      Book to attach cover to
     * @param inputStream Image input stream
     * @param fileName    Original file name
     * @return Updated book
     * @throws ServiceException if upload fails
     */
    Book uploadCoverImage(UUID bookId, InputStream inputStream, String fileName)
            throws ServiceException;

    /**
     * Gets the file path for reading a book.
     *
     * @param bookId Book identifier
     * @return File path or empty if no file attached
     */
    Optional<String> getBookFilePath(UUID bookId);

    /**
     * Updates reading progress.
     *
     * @param bookId      Book identifier
     * @param currentPage Current page number
     * @return Updated book
     */
    Book updateReadingProgress(UUID bookId, int currentPage);

    /**
     * Toggles favorite status.
     *
     * @param bookId Book identifier
     * @return Updated book
     */
    Book toggleFavorite(UUID bookId);

    /**
     * Searches books by query string.
     *
     * @param query    Search query
     * @param page     Page number
     * @param pageSize Page size
     * @return Matching books
     */
    List<Book> search(String query, int page, int pageSize);

    /**
     * Finds books with advanced filters.
     *
     * @param criteria Filter criteria
     * @param page     Page number
     * @param pageSize Page size
     * @return Matching books
     */
    List<Book> findWithFilters(BookFilterCriteria criteria, int page, int pageSize);

    /**
     * Counts books matching criteria.
     *
     * @param criteria Filter criteria
     * @return Count
     */
    long countWithFilters(BookFilterCriteria criteria);

    /**
     * Finds books by author.
     *
     * @param authorId Author identifier
     * @param page     Page number
     * @param pageSize Page size
     * @return Books by author
     */
    List<Book> findByAuthor(UUID authorId, int page, int pageSize);

    /**
     * Finds books by category.
     *
     * @param categoryId Category identifier
     * @param page       Page number
     * @param pageSize   Page size
     * @return Books in category
     */
    List<Book> findByCategory(UUID categoryId, int page, int pageSize);

    /**
     * Finds books by label.
     *
     * @param labelId  Label identifier
     * @param page     Page number
     * @param pageSize Page size
     * @return Books with label
     */
    List<Book> findByLabel(UUID labelId, int page, int pageSize);

    /**
     * Finds recently added books.
     *
     * @param limit Maximum number to return
     * @return Recently added books
     */
    List<Book> findRecentlyAdded(int limit);

    /**
     * Finds recently read books.
     *
     * @param limit Maximum number to return
     * @return Recently read books
     */
    List<Book> findRecentlyRead(int limit);

    /**
     * Finds favorite books.
     *
     * @param page     Page number
     * @param pageSize Page size
     * @return Favorite books
     */
    List<Book> findFavorites(int page, int pageSize);

    /**
     * Adds an author to a book.
     *
     * @param bookId   Book identifier
     * @param authorId Author identifier
     * @return Updated book
     */
    Book addAuthor(UUID bookId, UUID authorId);

    /**
     * Removes an author from a book.
     *
     * @param bookId   Book identifier
     * @param authorId Author identifier
     * @return Updated book
     */
    Book removeAuthor(UUID bookId, UUID authorId);

    /**
     * Adds a category to a book.
     *
     * @param bookId     Book identifier
     * @param categoryId Category identifier
     * @return Updated book
     */
    Book addCategory(UUID bookId, UUID categoryId);

    /**
     * Removes a category from a book.
     *
     * @param bookId     Book identifier
     * @param categoryId Category identifier
     * @return Updated book
     */
    Book removeCategory(UUID bookId, UUID categoryId);

    /**
     * Adds a label to a book.
     *
     * @param bookId    Book identifier
     * @param labelName Label name (created if doesn't exist)
     * @return Updated book
     */
    Book addLabel(UUID bookId, String labelName);

    /**
     * Removes a label from a book.
     *
     * @param bookId  Book identifier
     * @param labelId Label identifier
     * @return Updated book
     */
    Book removeLabel(UUID bookId, UUID labelId);
}
