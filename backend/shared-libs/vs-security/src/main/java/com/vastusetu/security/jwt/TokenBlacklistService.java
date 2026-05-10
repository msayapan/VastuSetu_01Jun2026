package com.vastusetu.security.jwt;

import java.time.Duration;
import lombok.RequiredArgsConstructor;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Service;

/**
 * Redis-backed JWT blacklist. On logout, the access token's {@code jti} is added with TTL equal to
 * its remaining lifetime; subsequent validation rejects blacklisted JTIs.
 */
@Service
@RequiredArgsConstructor
public class TokenBlacklistService {

    private static final String KEY_PREFIX = "vs:jwt:blacklist:";

    private final StringRedisTemplate redis;

    public void blacklist(String jti, Duration ttl) {
        redis.opsForValue().set(KEY_PREFIX + jti, "revoked", ttl);
    }

    public boolean isBlacklisted(String jti) {
        return Boolean.TRUE.equals(redis.hasKey(KEY_PREFIX + jti));
    }
}
