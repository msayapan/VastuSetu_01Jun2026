package com.vastusetu.advertising;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication(scanBasePackages = {
    "com.vastusetu.advertising",
    "com.vastusetu.common",
    "com.vastusetu.security"
})
public class VsAdvertisingGatewayApplication {
    public static void main(String[] args) {
        SpringApplication.run(VsAdvertisingGatewayApplication.class, args);
    }
}
