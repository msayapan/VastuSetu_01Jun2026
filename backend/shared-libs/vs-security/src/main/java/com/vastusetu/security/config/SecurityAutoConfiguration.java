package com.vastusetu.security.config;

import com.vastusetu.security.crypto.AesGcmEncryptor;
import com.vastusetu.security.jwt.JwtAuthenticationFilter;
import com.vastusetu.security.jwt.JwtKeyLoader;
import com.vastusetu.security.jwt.JwtProperties;
import com.vastusetu.security.jwt.JwtTokenProvider;
import com.vastusetu.security.jwt.TokenBlacklistService;
import org.springframework.boot.autoconfigure.AutoConfiguration;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Import;

/**
 * Auto-config that wires up every JWT-related bean for any gateway that includes {@code
 * vs-security} on the classpath. Each gateway must still declare its own {@link
 * org.springframework.security.config.annotation.web.builders.HttpSecurity} chain to apply the
 * {@link JwtAuthenticationFilter}.
 */
@AutoConfiguration
@EnableConfigurationProperties(JwtProperties.class)
@Import({
    JwtKeyLoader.class,
    JwtTokenProvider.class,
    JwtAuthenticationFilter.class,
    TokenBlacklistService.class,
    AesGcmEncryptor.class
})
public class SecurityAutoConfiguration {}
