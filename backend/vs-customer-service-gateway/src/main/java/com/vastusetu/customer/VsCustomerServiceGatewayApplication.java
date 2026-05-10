package com.vastusetu.customer;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication(scanBasePackages = {
    "com.vastusetu.customer",
    "com.vastusetu.common",
    "com.vastusetu.security"
})
public class VsCustomerServiceGatewayApplication {
    public static void main(String[] args) {
        SpringApplication.run(VsCustomerServiceGatewayApplication.class, args);
    }
}
