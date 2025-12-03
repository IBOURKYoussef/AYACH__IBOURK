package com.pharmacy.livraison.service;

import com.pharmacy.livraison.dto.GeolocationDTO;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.core.publisher.Mono;

@Service
public class GeolocationService {

    @Autowired
    private WebClient geocodingWebClient;

    public GeolocationDTO getCoordinates(String adresse) {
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
            System.err.println("Erreur de géolocalisation: " +
                    e.getMessage());
        }

        return null;
    }

    public Double calculerDistance(Double lat1, Double lon1,
                                   Double lat2, Double lon2) {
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
