package com.pharmacy.livraison.controller;

import com.pharmacy.livraison.entity.Livraison;
import com.pharmacy.livraison.repository.LivraisonRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/livraisons-livreur")
@CrossOrigin(origins = {"http://localhost:4200", "http://localhost:8080"})
public class LivreurLivraisonController {

    @Autowired
    private LivraisonRepository livraisonRepository;

    /**
     * Récupérer toutes les livraisons d'un livreur spécifique
     */
    @GetMapping("/mes-livraisons")
    @PreAuthorize("hasAnyRole('LIVREUR', 'ADMIN')")
    public ResponseEntity<List<Livraison>> getMesLivraisons(
            @RequestParam(required = false) String livreur) {
        try {
            List<Livraison> livraisons;
            if (livreur != null && !livreur.isEmpty()) {
                livraisons = livraisonRepository.findByLivreur(livreur);
            } else {
                // Récupérer toutes les livraisons en attente d'assignation
                livraisons = livraisonRepository.findByStatut(Livraison.StatutLivraison.EN_ATTENTE);
            }
            return ResponseEntity.ok(livraisons);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }

    /**
     * Récupérer les livraisons en cours pour un livreur
     */
    @GetMapping("/en-cours")
    @PreAuthorize("hasAnyRole('LIVREUR', 'ADMIN')")
    public ResponseEntity<List<Livraison>> getLivraisonsEnCours(
            @RequestParam(required = false) String livreur) {
        try {
            List<Livraison> livraisons;
            if (livreur != null && !livreur.isEmpty()) {
                livraisons = livraisonRepository.findByLivreurAndStatut(
                        livreur,
                        Livraison.StatutLivraison.EN_TRANSIT
                );
            } else {
                // Récupérer toutes les livraisons en transit
                livraisons = livraisonRepository.findByStatut(Livraison.StatutLivraison.EN_TRANSIT);
            }
            return ResponseEntity.ok(livraisons);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }

    /**
     * Récupérer toutes les livraisons (toutes statuts)
     */
    @GetMapping
    @PreAuthorize("hasAnyRole('LIVREUR', 'ADMIN')")
    public ResponseEntity<List<Livraison>> getAllLivraisons() {
        try {
            List<Livraison> livraisons = livraisonRepository.findAll();
            return ResponseEntity.ok(livraisons);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }
}

