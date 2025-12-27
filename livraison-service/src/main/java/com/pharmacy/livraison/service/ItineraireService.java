package com.pharmacy.livraison.service;

import com.pharmacy.livraison.dto.ItineraireResponseDTO;
import com.pharmacy.livraison.entity.Livraison;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

@Service
public class ItineraireService {

    private static final Logger logger = LoggerFactory.getLogger(ItineraireService.class);

    @Autowired
    private GeolocationService geolocationService;

    // Coordonnées de la pharmacie (exemple : Casablanca)
    private static final Double PHARMACY_LAT = 33.5731;
    private static final Double PHARMACY_LON = -7.5898;
    private static final String PHARMACY_ADRESSE = "Pharmacie Centrale, Casablanca, Maroc";

    /**
     * Construire l'itinéraire complet pour une livraison
     * Calcule la distance et la durée estimée entre la pharmacie, le livreur et le client
     */
    public ItineraireResponseDTO construireItineraire(
            Livraison livraison,
            String livreurNom,
            Double livreurLatitude,
            Double livreurLongitude) {

        if (livraison == null) {
            throw new RuntimeException("Livraison non trouvée");
        }

        if (livraison.getLatitude() == null || livraison.getLongitude() == null) {
            logger.warn("Coordonnées manquantes pour la livraison {}", livraison.getId());
            throw new RuntimeException("Coordonnées de livraison manquantes");
        }

        // Calculer la distance entre la pharmacie et le client
        Double distanceTotale = geolocationService.calculerDistance(
                PHARMACY_LAT, PHARMACY_LON,
                livraison.getLatitude(), livraison.getLongitude());

        if (distanceTotale == null) {
            logger.warn("Impossible de calculer la distance pour la livraison {}", livraison.getId());
            distanceTotale = 0.0;
        }

        ItineraireResponseDTO itineraire = new ItineraireResponseDTO(
                livraison,
                PHARMACY_LAT,
                PHARMACY_LON,
                PHARMACY_ADRESSE,
                distanceTotale,
                livreurNom,
                livreurLatitude,
                livreurLongitude
        );

        logger.info("Itinéraire construit pour la livraison {}: distance = {} km, durée estimée = {} min",
                livraison.getId(), distanceTotale, itineraire.getDureeEstimee());

        return itineraire;
    }

    /**
     * Obtenir les données pour afficher la carte (points de géolocalisation)
     */
    public ItineraireResponseDTO obtenirDonneesMap(Livraison livraison) {
        if (livraison == null || livraison.getLatitude() == null || livraison.getLongitude() == null) {
            throw new RuntimeException("Données de géolocalisation insuffisantes");
        }

        Double distance = geolocationService.calculerDistance(
                PHARMACY_LAT, PHARMACY_LON,
                livraison.getLatitude(), livraison.getLongitude());

        return new ItineraireResponseDTO(
                livraison,
                PHARMACY_LAT,
                PHARMACY_LON,
                PHARMACY_ADRESSE,
                distance,
                livraison.getLivreur(),
                null,
                null
        );
    }
}

