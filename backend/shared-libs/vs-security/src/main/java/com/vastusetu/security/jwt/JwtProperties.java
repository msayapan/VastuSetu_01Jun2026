package com.vastusetu.security.jwt;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import java.time.Duration;
import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * Configuration for JWT issuance and validation. Bound from {@code application.yml} under prefix
 * {@code vastusetu.jwt}.
 *
 * <pre>
 * vastusetu:
 *   jwt:
 *     issuer: vastusetu-auth
 *     access-ttl: PT15M
 *     refresh-ttl: P7D
 *     public-key-pem: classpath:keys/jwt-public.pem
 *     private-key-pem: classpath:keys/jwt-private.pem  # only on auth gateway
 * </pre>
 */
@Data
@Validated
@ConfigurationProperties("vastusetu.jwt")
public class JwtProperties {

    /** Issuer claim ({@code iss}). Used to reject tokens from other systems. */
    @NotBlank private String issuer = "vastusetu-auth";

    /** Audience claim ({@code aud}). */
    @NotBlank private String audience = "vastusetu-platform";

    /** Access token TTL. Per security doc: 15 minutes. */
    @NotNull private Duration accessTtl = Duration.ofMinutes(15);

    /** Refresh token TTL. Per security doc: 7 days. */
    @NotNull private Duration refreshTtl = Duration.ofDays(7);

    /** Path to RSA public key PEM (used by all gateways for validation). */
    @NotBlank private String publicKeyPem = "classpath:keys/jwt-public.pem";

    /**
     * Path to RSA private key PEM (only deployed on the auth gateway, which is the issuer). Other
     * gateways must NOT have this set.
     */
    private String privateKeyPem;

    /** Allowed clock skew when validating exp/nbf claims. */
    @NotNull private Duration allowedClockSkew = Duration.ofSeconds(30);
}
