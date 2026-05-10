package com.vastusetu.common.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import java.time.Instant;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;

/**
 * Envelope used by every gateway's REST response. Keeps response shape uniform across all 11
 * gateways for client SDK generation.
 */
@Getter
@Builder
@AllArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class ApiResponse<T> {

    private final boolean success;
    private final T data;
    private final ErrorResponse error;
    private final Instant timestamp;
    private final String requestId;

    public static <T> ApiResponse<T> ok(T data, String requestId) {
        return ApiResponse.<T>builder()
                .success(true)
                .data(data)
                .timestamp(Instant.now())
                .requestId(requestId)
                .build();
    }

    public static <T> ApiResponse<T> failure(ErrorResponse error, String requestId) {
        return ApiResponse.<T>builder()
                .success(false)
                .error(error)
                .timestamp(Instant.now())
                .requestId(requestId)
                .build();
    }
}
