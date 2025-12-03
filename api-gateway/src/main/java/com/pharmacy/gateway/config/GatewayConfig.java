package com.pharmacy.gateway.config;

import org.springframework.cloud.gateway.route.RouteLocator;
import org.springframework.cloud.gateway.route.builder.RouteLocatorBuilder;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class GatewayConfig {

    @Bean
    public RouteLocator customRoutes(RouteLocatorBuilder builder) {
        return builder.routes()
                // Routes pour Produit Service
                .route("produit-service-api", r -> r
                        .path("/api/produits/**", "/api/custom/produits/**")
                        .uri("lb://produit-service"))

                // Routes pour Commande Service
                .route("commande-service-api", r -> r
                        .path("/api/commandes/**")
                        .uri("lb://commande-service"))

                // Routes pour Livraison Service
                .route("livraison-service-api", r -> r
                        .path("/api/livraisons/**")
                        .uri("lb://livraison-service"))

                .build();
    }
}
