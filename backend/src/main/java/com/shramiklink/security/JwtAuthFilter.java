package com.shramiklink.security;

import com.shramiklink.entity.User;
import com.shramiklink.repository.UserRepository;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;

// This filter runs ONCE per HTTP request, BEFORE the controller handles it.
// It reads the JWT from the Authorization header, validates it,
// and sets the user's identity in Spring's SecurityContext.
// After this, controllers can call SecurityContextHolder.getContext().getAuthentication()
@Component
@RequiredArgsConstructor // Lombok: constructor injection for final fields
public class JwtAuthFilter extends OncePerRequestFilter {

    private final JwtUtil jwtUtil;
    private final UserRepository userRepository;

    @Override
    protected void doFilterInternal(
            HttpServletRequest request,
            HttpServletResponse response,
            FilterChain filterChain
    ) throws ServletException, IOException {

        // Get the Authorization header: "Bearer <token>"
        String authHeader = request.getHeader("Authorization");

        // If no token, just continue — public endpoints work without JWT
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            filterChain.doFilter(request, response);
            return;
        }

        // Strip "Bearer " prefix to get the raw token
        String token = authHeader.substring(7);

        if (jwtUtil.validateToken(token)) {
            // Token is valid — extract user info
            String phone = jwtUtil.getPhoneFromToken(token);
            String role = jwtUtil.getRoleFromToken(token);

            // Create a Spring Security "authenticated" object
            // This is what @AuthenticationPrincipal reads in controllers
            UsernamePasswordAuthenticationToken authentication =
                    new UsernamePasswordAuthenticationToken(
                            phone,
                            null,
                            List.of(new SimpleGrantedAuthority("ROLE_" + role))
                    );

            // Store user identity for this request
            SecurityContextHolder.getContext().setAuthentication(authentication);
        }

        // Pass the request to the next filter/controller
        filterChain.doFilter(request, response);
    }
}
