package com.pharmacy.livraison.service;

import com.pharmacy.livraison.dto.GeolocationDTO;
import com.pharmacy.livraison.dto.LivraisonRequest;
import com.pharmacy.livraison.entity.Livraison;
import com.pharmacy.livraison.repository.LivraisonRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.UUID;

@Service
public class LivraisonService {

    private static final Logger logger = LoggerFactory.getLogger(LivraisonService.class);

    @Autowired
    private LivraisonRepository livraisonRepository;

    @Autowired
    private GeolocationService geolocationService;

    // Coordonnées de la pharmacie (exemple : Casablanca)
    private static final Double PHARMACY_LAT = 33.5731;
    private static final Double PHARMACY_LON = -7.5898;
    private static final Double FRAIS_DEFAUT = 5.0;
    private static final int JOURS_LIVRAISON_DEFAUT = 3;

    public Livraison creerLivraison(LivraisonRequest request) {
        Livraison livraison = new Livraison();
        livraison.setNumeroSuivi(genererNumeroSuivi());
        livraison.setCommandeId(request.getCommandeId());
        livraison.setNumeroCommande(request.getNumeroCommande());
        livraison.setAdresse(request.getAdresse());
        livraison.setDateCreation(LocalDateTime.now());
        livraison.setStatut(Livraison.StatutLivraison.EN_ATTENTE);
        livraison.setCommentaire(request.getCommentaire());

        try {
            // Géolocaliser l'adresse avec WebClient
            GeolocationDTO geo = geolocationService.getCoordinates(request.getAdresse());

            if (geo != null && geo.getLatitude() != null && geo.getLongitude() != null) {
                Double latitude = Double.parseDouble(geo.getLatitude());
                Double longitude = Double.parseDouble(geo.getLongitude());

                livraison.setLatitude(latitude);
                livraison.setLongitude(longitude);

                // Extraire les détails d'adresse (avec vérification null)
                if (geo.getAddress() != null) {
                    if (geo.getAddress().getCity() != null) {
                        livraison.setVille(geo.getAddress().getCity());
                    }
                    if (geo.getAddress().getPostcode() != null) {
                        livraison.setCodePostal(geo.getAddress().getPostcode());
                    }
                    if (geo.getAddress().getCountry() != null) {
                        livraison.setPays(geo.getAddress().getCountry());
                    }
                }

                // Calculer la distance et les frais
                Double distance = geolocationService.calculerDistance(
                        PHARMACY_LAT, PHARMACY_LON,
                        latitude, longitude);

                if (distance != null && distance >= 0) {
                    livraison.setFraisLivraison(
                            geolocationService.calculerFraisLivraison(distance));
                } else {
                    logger.warn("Distance invalide pour la commande {}, utilisation frais par défaut",
                            request.getNumeroCommande());
                    livraison.setFraisLivraison(FRAIS_DEFAUT);
                }

                // Estimer la date de livraison (2-3 jours)
                livraison.setDateLivraisonPrevue(LocalDateTime.now().plusDays(2));
            } else {
                // Géolocalisation échouée - utiliser frais/délai par défaut
                logger.warn("Géolocalisation échouée pour l'adresse '{}' de la commande {}",
                        request.getAdresse(), request.getNumeroCommande());
                livraison.setFraisLivraison(FRAIS_DEFAUT);
                livraison.setDateLivraisonPrevue(LocalDateTime.now().plusDays(JOURS_LIVRAISON_DEFAUT));
            }
        } catch (NumberFormatException e) {
            logger.error("Erreur lors du parsing des coordonnées pour la commande {}: {}",
                    request.getNumeroCommande(), e.getMessage(), e);
            livraison.setFraisLivraison(FRAIS_DEFAUT);
            livraison.setDateLivraisonPrevue(LocalDateTime.now().plusDays(JOURS_LIVRAISON_DEFAUT));
        }

        return livraisonRepository.save(livraison);
    }

    private String genererNumeroSuivi() {
        return "LIV-" + UUID.randomUUID().toString().substring(0, 10)
                .toUpperCase();
    }

    public Livraison changerStatut(Long id,
                                   Livraison.StatutLivraison statut) {
        Livraison livraison = livraisonRepository.findById(id)
                .orElseThrow(() -> new RuntimeException(
                        "Livraison non trouvée"));

        livraison.setStatut(statut);

        if (statut == Livraison.StatutLivraison.EN_TRANSIT &&
                livraison.getDateExpedition() == null) {
            livraison.setDateExpedition(LocalDateTime.now());
        }

        if (statut == Livraison.StatutLivraison.LIVREE) {
            livraison.setDateLivraisonReelle(LocalDateTime.now());
        }

        return livraisonRepository.save(livraison);
    }

    public Livraison assignerLivreur(Long id, String livreur,
                                     String telephone) {
        Livraison livraison = livraisonRepository.findById(id)
                .orElseThrow(() -> new RuntimeException(
                        "Livraison non trouvée"));

        livraison.setLivreur(livreur);
        livraison.setTelephoneLivreur(telephone);

        return livraisonRepository.save(livraison);
    }
}

