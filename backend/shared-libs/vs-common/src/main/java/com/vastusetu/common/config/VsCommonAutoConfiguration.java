package com.vastusetu.common.config;

import com.vastusetu.common.audit.AuditorAwareImpl;
import com.vastusetu.common.exception.GlobalExceptionHandler;
import org.springframework.boot.autoconfigure.AutoConfiguration;
import org.springframework.context.annotation.Import;

/**
 * Auto-configuration entry point for {@code vs-common}. Imported automatically when this jar is on
 * the classpath via {@code META-INF/spring/org.springframework.boot.autoconfigure.AutoConfiguration.imports}.
 */
@AutoConfiguration
@Import({JpaAuditingConfig.class, AuditorAwareImpl.class, GlobalExceptionHandler.class})
public class VsCommonAutoConfiguration {}
