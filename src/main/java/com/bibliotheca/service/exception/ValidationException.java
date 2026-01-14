package com.bibliotheca.service.exception;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Exception for input validation errors.
 * Collects multiple field errors for user feedback.
 */
public class ValidationException extends RuntimeException {

    private final Map<String, List<String>> fieldErrors;

    public ValidationException(String message) {
        super(message);
        this.fieldErrors = new HashMap<>();
    }

    public ValidationException(String field, String error) {
        super("Validation failed for field: " + field);
        this.fieldErrors = new HashMap<>();
        addFieldError(field, error);
    }

    public ValidationException(Map<String, List<String>> fieldErrors) {
        super("Validation failed");
        this.fieldErrors = new HashMap<>(fieldErrors);
    }

    public void addFieldError(String field, String error) {
        fieldErrors.computeIfAbsent(field, k -> new ArrayList<>()).add(error);
    }

    public Map<String, List<String>> getFieldErrors() {
        return new HashMap<>(fieldErrors);
    }

    public boolean hasFieldErrors() {
        return !fieldErrors.isEmpty();
    }

    public List<String> getErrorsForField(String field) {
        return fieldErrors.getOrDefault(field, List.of());
    }

    @Override
    public String getMessage() {
        if (fieldErrors.isEmpty()) {
            return super.getMessage();
        }
        StringBuilder sb = new StringBuilder("Validation errors: ");
        fieldErrors.forEach((field, errors) -> {
            sb.append(field).append(": ").append(String.join(", ", errors)).append("; ");
        });
        return sb.toString();
    }

    /**
     * Builder for constructing ValidationException with multiple errors.
     */
    public static class Builder {
        private final Map<String, List<String>> errors = new HashMap<>();

        public Builder addError(String field, String message) {
            errors.computeIfAbsent(field, k -> new ArrayList<>()).add(message);
            return this;
        }

        public boolean hasErrors() {
            return !errors.isEmpty();
        }

        public ValidationException build() {
            return new ValidationException(errors);
        }

        public void throwIfHasErrors() throws ValidationException {
            if (hasErrors()) {
                throw build();
            }
        }
    }
}
