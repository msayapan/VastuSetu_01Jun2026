package com.vastusetu.user.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.time.Instant;
import java.util.Map;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/")
@Tag(name = "Health", description = "Service info endpoints (Spring Actuator at /actuator/health for full health)")
public class HealthController {

    @Operation(summary = "Service info — version, build time, gateway name")
    @GetMapping("/info")
    public Map<String, Object> info() {
        return Map.of(
                "service", "vs-user-gateway",
                "version", "0.1.0-SNAPSHOT",
                "timestamp", Instant.now().toString());
    }
}
