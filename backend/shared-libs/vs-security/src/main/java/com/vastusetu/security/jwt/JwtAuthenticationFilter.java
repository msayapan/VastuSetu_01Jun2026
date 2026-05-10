package com.vastusetu.security.jwt;

import com.vastusetu.common.exception.BusinessException;
import io.jsonwebtoken.Claims;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.Collection;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.authentication.WebAuthenticationDetailsSource;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

/**
 * Validates the incoming {@code Authorization: Bearer <token>} header on every request, populates
 * the {@link SecurityContextHolder} with user ID + roles, and rejects blacklisted tokens.
 */
@Component
@RequiredArgsConstructor
public class JwtAuthenticationFilter extends OncePerRequestFilter {

    private static final String BEARER_PREFIX = "Bearer ";

    private final JwtTokenProvider tokenProvider;
    private final TokenBlacklistService blacklistService;

    @Override
    protected void doFilterInternal(
            HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {

        String header = request.getHeader(HttpHeaders.AUTHORIZATION);
        if (header == null || !header.startsWith(BEARER_PREFIX)) {
            chain.doFilter(request, response);
            return;
        }

        String token = header.substring(BEARER_PREFIX.length());
        try {
            Claims claims = tokenProvider.validate(token);

            if (blacklistService.isBlacklisted(claims.getId())) {
                throw BusinessException.unauthorized("TOKEN_REVOKED", "Token has been revoked");
            }

            String userId = claims.getSubject();
            @SuppressWarnings("unchecked")
            List<String> roles =
                    (List<String>) claims.getOrDefault(JwtTokenProvider.CLAIM_ROLE, List.of());
            Collection<SimpleGrantedAuthority> authorities =
                    roles.stream().map(r -> new SimpleGrantedAuthority("ROLE_" + r)).toList();

            UsernamePasswordAuthenticationToken auth =
                    new UsernamePasswordAuthenticationToken(userId, null, authorities);
            auth.setDetails(new WebAuthenticationDetailsSource().buildDetails(request));
            SecurityContextHolder.getContext().setAuthentication(auth);
        } catch (BusinessException e) {
            // Let the entry point translate this into 401
            SecurityContextHolder.clearContext();
            request.setAttribute("vs.auth.error", e.getMessage());
        }

        chain.doFilter(request, response);
    }
}
