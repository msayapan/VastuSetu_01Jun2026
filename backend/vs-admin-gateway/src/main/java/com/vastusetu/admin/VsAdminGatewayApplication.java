package com.vastusetu.admin;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication(scanBasePackages = {
    "com.vastusetu.admin",
    "com.vastusetu.common",
    "com.vastusetu.security"
})
public class VsAdminGatewayApplication {
    public static void main(String[] args) {
        SpringApplication.run(VsAdminGatewayApplication.class, args);
    }
}
