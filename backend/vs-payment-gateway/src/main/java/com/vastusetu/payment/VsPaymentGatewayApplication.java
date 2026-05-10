package com.vastusetu.payment;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication(scanBasePackages = {
    "com.vastusetu.payment",
    "com.vastusetu.common",
    "com.vastusetu.security"
})
public class VsPaymentGatewayApplication {
    public static void main(String[] args) {
        SpringApplication.run(VsPaymentGatewayApplication.class, args);
    }
}
