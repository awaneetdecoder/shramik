package com.shramiklink.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.data.redis.cache.RedisCacheConfiguration;
import org.springframework.data.redis.cache.RedisCacheManager;
import org.springframework.data.redis.connection.RedisConnectionFactory;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.data.redis.serializer.GenericJackson2JsonRedisSerializer;
import org.springframework.data.redis.serializer.RedisSerializationContext;
import org.springframework.data.redis.serializer.StringRedisSerializer;

import java.time.Duration;

// Redis is our cache layer. Instead of hitting PostgreSQL for every
// "show available workers in pincode 201001", we cache the result in Redis.
// Redis stores data in RAM — 10x faster than disk-based PostgreSQL.
@Configuration
public class RedisConfig {

    // RedisTemplate: the main object we use to read/write Redis in our services
    @Bean
    public RedisTemplate<String, Object> redisTemplate(RedisConnectionFactory factory) {
        RedisTemplate<String, Object> template = new RedisTemplate<>();
        template.setConnectionFactory(factory);

        // Keys are plain strings: "workers:201001:PLUMBER"
        template.setKeySerializer(new StringRedisSerializer());

        // Values are serialized as JSON (human-readable, debuggable)
        template.setValueSerializer(new GenericJackson2JsonRedisSerializer());

        return template;
    }

    // Cache manager used by @Cacheable annotations
    @Bean
    public RedisCacheManager cacheManager(RedisConnectionFactory factory) {
        RedisCacheConfiguration config = RedisCacheConfiguration.defaultCacheConfig()
                // Cache entries expire after 5 minutes
                // Worker availability changes often, so we don't cache too long
                .entryTtl(Duration.ofMinutes(5))
                .serializeKeysWith(
                    RedisSerializationContext.SerializationPair.fromSerializer(new StringRedisSerializer())
                )
                .serializeValuesWith(
                    RedisSerializationContext.SerializationPair.fromSerializer(new GenericJackson2JsonRedisSerializer())
                );

        return RedisCacheManager.builder(factory)
                .cacheDefaults(config)
                .build();
    }
}
