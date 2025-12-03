package com.pharmacy.livraison.service;

import com.pharmacy.livraison.dto.GeolocationDTO;
import com.pharmacy.livraison.dto.LivraisonRequest;
import com.pharmacy.livraison.entity.Livraison;
import com.pharmacy.livraison.repository.LivraisonRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.UUID;

@Service
public class LivraisonService {

    @Autowired
    private LivraisonRepository livraisonRepository;

    @Autowired
    private GeolocationService geolocationService;

    // Coordonnées de la pharmacie (exemple : Casablanca)
    private static final Double PHARMACY_LAT = 33.5731;
    private static final Double PHARMACY_LON = -7.5898;

    public Livraison creerLivraison(LivraisonRequest request) {
        Livraison livraison = new Livraison();
        livraison.setNumeroSuivi(genererNumeroSuivi());
        livraison.setCommandeId(request.getCommandeId());
        livraison.setNumeroCommande(request.getNumeroCommande());
        livraison.setAdresse(request.getAdresse());
        livraison.setDateCreation(LocalDateTime.now());
        livraison.setStatut(Livraison.StatutLivraison.EN_ATTENTE);
        livraison.setCommentaire(request.getCommentaire());

        // Géolocaliser l'adresse avec WebClient
        GeolocationDTO geo = geolocationService.getCoordinates(
                request.getAdresse());

        if (geo != null) {
            livraison.setLatitude(Double.parseDouble(geo.getLatitude()));
            livraison.setLongitude(Double.parseDouble(geo.getLongitude()));

            if (geo.getAddress() != null) {
                livraison.setVille(geo.getAddress().getCity());
                livraison.setCodePostal(geo.getAddress().getPostcode());
                livraison.setPays(geo.getAddress().getCountry());
            }

            // Calculer la distance et les frais
            Double distance = geolocationService.calculerDistance(
                    PHARMACY_LAT, PHARMACY_LON,
                    livraison.getLatitude(), livraison.getLongitude());

            livraison.setFraisLivraison(
                    geolocationService.calculerFraisLivraison(distance));

            // Estimer la date de livraison (2-3 jours)
            livraison.setDateLivraisonPrevue(
                    LocalDateTime.now().plusDays(2));
        } else {
            // Frais par défaut si géolocalisation échoue
            livraison.setFraisLivraison(5.0);
            livraison.setDateLivraisonPrevue(
                    LocalDateTime.now().plusDays(3));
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

