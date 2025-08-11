package com.example.vaadinapp;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.web.servlet.support.SpringBootServletInitializer;

/**
 * Main Spring Boot application class for Vaadin cluster deployment.
 * Extends SpringBootServletInitializer for external Tomcat deployment.
 * Session clustering is handled by Tomcat's native clustering capabilities.
 */
@SpringBootApplication
public class VaadinClusterApplication extends SpringBootServletInitializer {

    public static void main(String[] args) {
        SpringApplication.run(VaadinClusterApplication.class, args);
    }
}

