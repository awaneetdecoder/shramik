package com.shramiklink;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cache.annotation.EnableCaching;
import org.springframework.scheduling.annotation.EnableScheduling;

// @SpringBootApplication = @Configuration + @EnableAutoConfiguration + @ComponentScan
// It tells Spring to scan this package and wire everything together automatically
@SpringBootApplication
@EnableCaching          // Enables Redis caching via @Cacheable annotations
@EnableScheduling       // Enables @Scheduled tasks (e.g., clean expired OTPs)
public class ShramikLinkApplication {

    public static void main(String[] args) {
        // This starts the embedded Tomcat server and the whole Spring context
        SpringApplication.run(ShramikLinkApplication.class, args);
        System.out.println("🔧 ShramikLink Backend is running!");
    }
}
