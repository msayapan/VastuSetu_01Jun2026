package com.vastusetu.fetcher;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication(scanBasePackages = {
    "com.vastusetu.fetcher",
    "com.vastusetu.common",
    "com.vastusetu.security"
})
public class VsPropertyFetcherJobApplication {
    public static void main(String[] args) {
        SpringApplication.run(VsPropertyFetcherJobApplication.class, args);
    }
}
