package com.pharmacy.livraison.service;

import com.pharmacy.livraison.dto.GeolocationDTO;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.web.reactive.function.client.WebClient;

@Service
public class GeolocationService {

    private static final Logger logger = LoggerFactory.getLogger(GeolocationService.class);

    @Autowired
    private WebClient geocodingWebClient;

    public GeolocationDTO getCoordinates(String adresse) {
        if (adresse == null || adresse.trim().isEmpty()) {
            logger.warn("Tentative de géolocalisation avec adresse vide");
            return null;
        }

        try {
            GeolocationDTO[] results = geocodingWebClient.get()
                    .uri(uriBuilder -> uriBuilder
                            .path("/search")
                            .queryParam("q", adresse)
                            .queryParam("format", "json")
                            .queryParam("addressdetails", "1")
                            .queryParam("limit", "1")
                            .build())
                    .retrieve()
                    .bodyToMono(GeolocationDTO[].class)
                    .block();

            if (results != null && results.length > 0) {
                return results[0];
            }
        } catch (Exception e) {
            logger.error("Erreur lors de la géolocalisation de l'adresse '{}': {}",
                    adresse, e.getMessage(), e);
        }

        return null;
    }

    public Double calculerDistance(Double lat1, Double lon1,
                                   Double lat2, Double lon2) {
        // Validation des paramètres
        if (lat1 == null || lon1 == null || lat2 == null || lon2 == null) {
            logger.warn("Tentative de calcul de distance avec coordonnées nulles: " +
                    "lat1={}, lon1={}, lat2={}, lon2={}", lat1, lon1, lat2, lon2);
            return null;
        }

        // Formule de Haversine pour calculer la distance
        final int R = 6371; // Rayon de la Terre en km

        double latDistance = Math.toRadians(lat2 - lat1);
        double lonDistance = Math.toRadians(lon2 - lon1);

        double a = Math.sin(latDistance / 2) * Math.sin(latDistance / 2)
                + Math.cos(Math.toRadians(lat1)) *
                Math.cos(Math.toRadians(lat2))
                * Math.sin(lonDistance / 2) * Math.sin(lonDistance / 2);

        double c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));

        return R * c;
    }

    public Double calculerFraisLivraison(Double distance) {
        // Frais de base + frais par km
        double fraisBase = 5.0;
        double fraisParKm = 0.5;

        if (distance == null || distance == 0) {
            return fraisBase;
        }

        double frais = fraisBase + (distance * fraisParKm);

        // Arrondir à 2 décimales
        return Math.round(frais * 100.0) / 100.0;
    }
}
