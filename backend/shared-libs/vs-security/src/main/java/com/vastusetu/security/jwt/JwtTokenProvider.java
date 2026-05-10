package com.vastusetu.security.jwt;

import com.vastusetu.common.exception.BusinessException;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import java.security.PrivateKey;
import java.security.PublicKey;
import java.time.Instant;
import java.util.Date;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;

/**
 * Issues and validates JWT tokens (RS256). The auth gateway holds both public and private keys
 * (issues access + refresh tokens). All other gateways hold only the public key (validate only).
 */
@Slf4j
@Component
public class JwtTokenProvider {

    public static final String CLAIM_ROLE = "role";
    public static final String CLAIM_RISK_SCORE = "rsk";
    public static final String CLAIM_TOKEN_TYPE = "typ";
    public static final String TYPE_ACCESS = "access";
    public static final String TYPE_REFRESH = "refresh";

    private final JwtProperties props;
    private final PublicKey publicKey;
    private final PrivateKey privateKey;

    public JwtTokenProvider(JwtProperties props, JwtKeyLoader loader) {
        this.props = props;
        this.publicKey = loader.loadPublicKey(props.getPublicKeyPem());
        this.privateKey =
                props.getPrivateKeyPem() != null && !props.getPrivateKeyPem().isBlank()
                        ? loader.loadPrivateKey(props.getPrivateKeyPem())
                        : null;
    }

    /** Issue an access token. Only the auth gateway should call this (must hold private key). */
    public String issueAccessToken(String userId, List<String> roles, int riskScore) {
        requirePrivateKey();
        Instant now = Instant.now();
        return Jwts.builder()
                .header().keyId("vastusetu-2026-05").and()
                .id(UUID.randomUUID().toString())
                .issuer(props.getIssuer())
                .audience().add(props.getAudience()).and()
                .subject(userId)
                .issuedAt(Date.from(now))
                .expiration(Date.from(now.plus(props.getAccessTtl())))
                .claims(Map.of(CLAIM_ROLE, roles, CLAIM_RISK_SCORE, riskScore, CLAIM_TOKEN_TYPE, TYPE_ACCESS))
                .signWith(privateKey, Jwts.SIG.RS256)
                .compact();
    }

    public String issueRefreshToken(String userId) {
        requirePrivateKey();
        Instant now = Instant.now();
        return Jwts.builder()
                .header().keyId("vastusetu-2026-05").and()
                .id(UUID.randomUUID().toString())
                .issuer(props.getIssuer())
                .audience().add(props.getAudience()).and()
                .subject(userId)
                .issuedAt(Date.from(now))
                .expiration(Date.from(now.plus(props.getRefreshTtl())))
                .claims(Map.of(CLAIM_TOKEN_TYPE, TYPE_REFRESH))
                .signWith(privateKey, Jwts.SIG.RS256)
                .compact();
    }

    public Claims validate(String token) {
        try {
            return Jwts.parser()
                    .verifyWith(publicKey)
                    .requireIssuer(props.getIssuer())
                    .requireAudience(props.getAudience())
                    .clockSkewSeconds(props.getAllowedClockSkew().toSeconds())
                    .build()
                    .parseSignedClaims(token)
                    .getPayload();
        } catch (JwtException e) {
            log.debug("JWT validation failed: {}", e.getMessage());
            throw BusinessException.unauthorized("INVALID_TOKEN", "Token validation failed");
        }
    }

    /** Returns the JWT ID ({@code jti}) — used by token blacklist / revocation. */
    public String extractJti(String token) {
        return validate(token).getId();
    }

    private void requirePrivateKey() {
        if (privateKey == null) {
            throw new BusinessException(
                    "JWT_PRIVATE_KEY_MISSING",
                    "This gateway is not configured to issue JWTs (private key missing)",
                    HttpStatus.INTERNAL_SERVER_ERROR);
        }
    }
}
