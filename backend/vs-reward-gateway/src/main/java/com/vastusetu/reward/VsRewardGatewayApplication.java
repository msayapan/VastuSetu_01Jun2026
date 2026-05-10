package com.vastusetu.reward;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication(scanBasePackages = {
    "com.vastusetu.reward",
    "com.vastusetu.common",
    "com.vastusetu.security"
})
public class VsRewardGatewayApplication {
    public static void main(String[] args) {
        SpringApplication.run(VsRewardGatewayApplication.class, args);
    }
}
