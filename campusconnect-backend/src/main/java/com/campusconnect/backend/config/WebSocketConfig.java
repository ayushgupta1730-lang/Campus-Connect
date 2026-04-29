package com.campusconnect.backend.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.messaging.simp.config.MessageBrokerRegistry;
import org.springframework.web.socket.config.annotation.*;

@Configuration
@EnableWebSocketMessageBroker
public class WebSocketConfig implements WebSocketMessageBrokerConfigurer {

    @Override
    public void configureMessageBroker(MessageBrokerRegistry config) {

        // 🔥 SEND TO CLIENTS
        config.enableSimpleBroker("/topic");

        // 🔥 RECEIVE FROM CLIENTS
        config.setApplicationDestinationPrefixes("/app");
    }

    @Override
    public void registerStompEndpoints(StompEndpointRegistry registry) {

        // 🔥 PURE WEBSOCKET (NO SOCKJS)
        registry.addEndpoint("/ws")
                .setAllowedOriginPatterns("*");
    }
}