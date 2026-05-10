package com.vastusetu.navigation;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication(scanBasePackages = {
    "com.vastusetu.navigation",
    "com.vastusetu.common",
    "com.vastusetu.security"
})
public class VsNavigationGatewayApplication {
    public static void main(String[] args) {
        SpringApplication.run(VsNavigationGatewayApplication.class, args);
    }
}
