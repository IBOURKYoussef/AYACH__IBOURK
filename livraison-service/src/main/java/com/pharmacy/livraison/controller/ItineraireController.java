package com.pharmacy.livraison.controller;

import com.pharmacy.livraison.dto.ItineraireResponseDTO;
import com.pharmacy.livraison.entity.Livraison;
import com.pharmacy.livraison.repository.LivraisonRepository;
import com.pharmacy.livraison.service.ItineraireService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

/**
 * Contrôleur pour les itinéraires de livraison
 * Fournit les données géographiques pour afficher les trajets sur une carte
 * Utilise OpenStreetMap / Leaflet côté frontend
 * API gratuite: Nominatim (géolocalisation) + OSRM (routing optionnel)
 */
@RestController
@RequestMapping("/api/itineraires")
@CrossOrigin(origins = {"http://localhost:4200", "http://localhost:8080"})
public class ItineraireController {

    private static final Logger logger = LoggerFactory.getLogger(ItineraireController.class);

    @Autowired
    private LivraisonRepository livraisonRepository;

    @Autowired
    private ItineraireService itineraireService;

    /**
     * Obtenir l'itinéraire complet pour une livraison avec tous les détails
     * GET /api/itineraires/{livraison-id}?livreurNom={nom}&livreurLat={lat}&livreurLon={lon}
     *
     * Retourne:
     * - Coordonnées de la pharmacie (départ)
     * - Coordonnées du client (arrivée)
     * - Distance totale en km
     * - Durée estimée en minutes
     * - Position actuelle du livreur
     */
    @GetMapping("/{livraisonId}")
    @PreAuthorize("hasAnyRole('LIVREUR', 'PHARMACIST', 'ADMIN')")
    public ResponseEntity<?> obtenirItineraire(
            @PathVariable Long livraisonId,
            @RequestParam(required = false) String livreurNom,
            @RequestParam(required = false) Double livreurLat,
            @RequestParam(required = false) Double livreurLon) {
        try {
            Livraison livraison = livraisonRepository.findById(livraisonId)
                    .orElse(null);

            if (livraison == null) {
                return ResponseEntity.notFound().build();
            }

            ItineraireResponseDTO itineraire = itineraireService.construireItineraire(
                    livraison,
                    livreurNom != null ? livreurNom : "Livreur",
                    livreurLat,
                    livreurLon
            );

            logger.info("Itinéraire obtenu pour la livraison: {}", livraisonId);
            return ResponseEntity.ok(itineraire);
        } catch (Exception e) {
            logger.error("Erreur lors de l'obtention de l'itinéraire: {}", e.getMessage(), e);
            return ResponseEntity.badRequest()
                    .body("Erreur: " + e.getMessage());
        }
    }

    /**
     * Obtenir les données minimales pour afficher une livraison sur la carte
     * GET /api/itineraires/map/{livraison-id}
     *
     * Utile pour un affichage rapide sans paramètres externes
     */
    @GetMapping("/map/{livraisonId}")
    @PreAuthorize("hasAnyRole('LIVREUR', 'PHARMACIST', 'ADMIN')")
    public ResponseEntity<?> obtenirDonneesMap(@PathVariable Long livraisonId) {
        try {
            Livraison livraison = livraisonRepository.findById(livraisonId)
                    .orElse(null);

            if (livraison == null) {
                return ResponseEntity.notFound().build();
            }

            ItineraireResponseDTO donnees = itineraireService.obtenirDonneesMap(livraison);
            return ResponseEntity.ok(donnees);
        } catch (Exception e) {
            logger.error("Erreur lors de l'obtention des données de carte: {}", e.getMessage(), e);
            return ResponseEntity.badRequest()
                    .body("Erreur: " + e.getMessage());
        }
    }

    /**
     * Obtenir les coordonnées de la pharmacie (point de départ)
     * GET /api/itineraires/pharmacie
     */
    @GetMapping("/pharmacie")
    public ResponseEntity<?> obtenirCoordinatesPharmacy() {
        return ResponseEntity.ok(new Object() {
            public final Double latitude = 33.5731;
            public final Double longitude = -7.5898;
            public final String adresse = "Pharmacie Centrale, Casablanca, Maroc";
            public final String nom = "Pharmacie Centrale";
        });
    }
}

