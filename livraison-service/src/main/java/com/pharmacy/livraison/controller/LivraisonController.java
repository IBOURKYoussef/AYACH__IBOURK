package com.pharmacy.livraison.controller;

import com.pharmacy.livraison.dto.LivraisonRequest;
import com.pharmacy.livraison.entity.Livraison;
import com.pharmacy.livraison.repository.LivraisonRepository;
import com.pharmacy.livraison.service.LivraisonService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/livraisons")
public class LivraisonController {

    @Autowired
    private LivraisonService livraisonService;

    @Autowired
    private LivraisonRepository livraisonRepository;

    @PostMapping
    public ResponseEntity<?> creerLivraison(
            @RequestBody LivraisonRequest request) {
        try {
            Livraison livraison = livraisonService.creerLivraison(request);
            return ResponseEntity.status(HttpStatus.CREATED)
                    .body(livraison);
        } catch (Exception e) {
            return ResponseEntity.badRequest()
                    .body("Erreur: " + e.getMessage());
        }
    }

    @GetMapping
    public List<Livraison> getAllLivraisons() {
        return livraisonRepository.findAll();
    }

    @GetMapping("/{id}")
    public ResponseEntity<Livraison> getLivraison(@PathVariable Long id) {
        return livraisonRepository.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @GetMapping("/suivi/{numero}")
    public ResponseEntity<Livraison> suivreLivraison(
            @PathVariable String numero) {
        return livraisonRepository.findByNumeroSuivi(numero)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @GetMapping("/commande/{commandeId}")
    public ResponseEntity<Livraison> getLivraisonByCommande(
            @PathVariable Long commandeId) {
        return livraisonRepository.findByCommandeId(commandeId)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}/statut")
    public ResponseEntity<Livraison> changerStatut(
            @PathVariable Long id,
            @RequestParam Livraison.StatutLivraison statut) {
        try {
            Livraison livraison = livraisonService.changerStatut(
                    id, statut);
            return ResponseEntity.ok(livraison);
        } catch (Exception e) {
            return ResponseEntity.notFound().build();
        }
    }

    @PutMapping("/{id}/livreur")
    public ResponseEntity<Livraison> assignerLivreur(
            @PathVariable Long id,
            @RequestParam String livreur,
            @RequestParam String telephone) {
        try {
            Livraison livraison = livraisonService.assignerLivreur(
                    id, livreur, telephone);
            return ResponseEntity.ok(livraison);
        } catch (Exception e) {
            return ResponseEntity.notFound().build();
        }
    }
}
