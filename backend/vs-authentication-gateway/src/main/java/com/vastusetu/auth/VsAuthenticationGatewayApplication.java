package com.vastusetu.auth;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication(scanBasePackages = {
    "com.vastusetu.auth",
    "com.vastusetu.common",
    "com.vastusetu.security"
})
public class VsAuthenticationGatewayApplication {
    public static void main(String[] args) {
        SpringApplication.run(VsAuthenticationGatewayApplication.class, args);
    }
}
