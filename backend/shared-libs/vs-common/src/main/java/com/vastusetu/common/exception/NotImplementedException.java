package com.vastusetu.common.exception;

import org.springframework.http.HttpStatus;

/**
 * Thrown by stubbed gateway methods that have a defined API contract but no business logic yet.
 * Clear, loud failure mode so stubs cannot silently reach production.
 */
public class NotImplementedException extends BusinessException {

    public NotImplementedException(String operation) {
        super(
                "NOT_IMPLEMENTED",
                "Operation not yet implemented: " + operation,
                HttpStatus.NOT_IMPLEMENTED);
    }
}
