package com.vastusetu.property;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication(scanBasePackages = {
    "com.vastusetu.property",
    "com.vastusetu.common",
    "com.vastusetu.security"
})
public class VsPropertyGatewayApplication {
    public static void main(String[] args) {
        SpringApplication.run(VsPropertyGatewayApplication.class, args);
    }
}
