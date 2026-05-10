package com.vastusetu.user;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication(scanBasePackages = {
    "com.vastusetu.user",
    "com.vastusetu.common",
    "com.vastusetu.security"
})
public class VsUserGatewayApplication {
    public static void main(String[] args) {
        SpringApplication.run(VsUserGatewayApplication.class, args);
    }
}
