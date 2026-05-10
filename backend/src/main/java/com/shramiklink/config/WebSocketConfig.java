package com.shramiklink.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.messaging.simp.config.MessageBrokerRegistry;
import org.springframework.web.socket.config.annotation.EnableWebSocketMessageBroker;
import org.springframework.web.socket.config.annotation.StompEndpointRegistry;
import org.springframework.web.socket.config.annotation.WebSocketMessageBrokerConfigurer;

// WebSocket enables PUSH notifications from server to client.
// Without it: Flutter app must poll "any new jobs?" every few seconds (wasteful).
// With it: server instantly pushes "new job request!" when it arrives (efficient).
// We use STOMP protocol on top of WebSocket — it's like HTTP but persistent.
@Configuration
@EnableWebSocketMessageBroker
public class WebSocketConfig implements WebSocketMessageBrokerConfigurer {

    @Override
    public void configureMessageBroker(MessageBrokerRegistry config) {
        // "/topic" prefix: broadcasts to ALL subscribers (e.g., job posted in pincode)
        // "/queue" prefix: sends to ONE specific user (e.g., "your job was accepted")
        config.enableSimpleBroker("/topic", "/queue");

        // "/app" prefix: routes messages to @MessageMapping methods in controllers
        config.setApplicationDestinationPrefixes("/app");
    }

    @Override
    public void registerStompEndpoints(StompEndpointRegistry registry) {
        // Flutter app connects to: ws://server:8080/ws
        registry.addEndpoint("/ws")
                .setAllowedOriginPatterns("*") // In production: restrict to your domain
                .withSockJS(); // Fallback for environments that don't support WebSocket
    }
}
