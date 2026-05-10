package com.vastusetu.common.exception;

import lombok.Getter;
import org.springframework.http.HttpStatus;

/**
 * Domain-level exception. Carries a stable error code (used by clients for branching) and the HTTP
 * status that the global handler should map to.
 */
@Getter
public class BusinessException extends RuntimeException {

    private final String code;
    private final HttpStatus status;

    public BusinessException(String code, String message, HttpStatus status) {
        super(message);
        this.code = code;
        this.status = status;
    }

    public BusinessException(String code, String message, HttpStatus status, Throwable cause) {
        super(message, cause);
        this.code = code;
        this.status = status;
    }

    public static BusinessException notFound(String entity, Object id) {
        return new BusinessException(
                entity.toUpperCase() + "_NOT_FOUND",
                "%s not found: %s".formatted(entity, id),
                HttpStatus.NOT_FOUND);
    }

    public static BusinessException badRequest(String code, String message) {
        return new BusinessException(code, message, HttpStatus.BAD_REQUEST);
    }

    public static BusinessException conflict(String code, String message) {
        return new BusinessException(code, message, HttpStatus.CONFLICT);
    }

    public static BusinessException unauthorized(String code, String message) {
        return new BusinessException(code, message, HttpStatus.UNAUTHORIZED);
    }

    public static BusinessException forbidden(String code, String message) {
        return new BusinessException(code, message, HttpStatus.FORBIDDEN);
    }
}
