package com.vastusetu.common.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import java.util.List;
import java.util.Map;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
@AllArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class ErrorResponse {

    /** Machine-readable error code, e.g. {@code USER_NOT_FOUND}, {@code KYC_VERIFICATION_FAILED}. */
    private final String code;

    /** Human-readable message for end users. Never includes PII or internal stack traces. */
    private final String message;

    /** Optional list of field-level violations from validation errors. */
    private final List<FieldError> fieldErrors;

    /** Optional context (e.g. failed external API name, retry-after seconds). */
    private final Map<String, Object> context;

    @Getter
    @Builder
    @AllArgsConstructor
    public static class FieldError {
        private final String field;
        private final Object rejectedValue;
        private final String message;
    }
}
