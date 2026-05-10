package com.vastusetu.reporting;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication(scanBasePackages = {
    "com.vastusetu.reporting",
    "com.vastusetu.common",
    "com.vastusetu.security"
})
public class VsAdminReportingGatewayApplication {
    public static void main(String[] args) {
        SpringApplication.run(VsAdminReportingGatewayApplication.class, args);
    }
}
