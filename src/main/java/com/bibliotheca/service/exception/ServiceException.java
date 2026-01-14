package com.bibliotheca.service.exception;

/**
 * Base exception for service layer errors.
 */
public class ServiceException extends RuntimeException {

    private final ErrorCode errorCode;

    public ServiceException(String message) {
        super(message);
        this.errorCode = ErrorCode.GENERAL_ERROR;
    }

    public ServiceException(String message, ErrorCode errorCode) {
        super(message);
        this.errorCode = errorCode;
    }

    public ServiceException(String message, Throwable cause) {
        super(message, cause);
        this.errorCode = ErrorCode.GENERAL_ERROR;
    }

    public ServiceException(String message, ErrorCode errorCode, Throwable cause) {
        super(message, cause);
        this.errorCode = errorCode;
    }

    public ErrorCode getErrorCode() {
        return errorCode;
    }

    public enum ErrorCode {
        GENERAL_ERROR,
        NOT_FOUND,
        DUPLICATE_ENTRY,
        INVALID_OPERATION,
        FILE_OPERATION_FAILED,
        UNSUPPORTED_FORMAT,
        CONSTRAINT_VIOLATION
    }
}
