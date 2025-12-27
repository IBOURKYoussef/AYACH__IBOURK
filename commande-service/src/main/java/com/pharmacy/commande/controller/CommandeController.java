package com.pharmacy.commande.controller;

import com.pharmacy.commande.dto.CommandeRequest;
import com.pharmacy.commande.entity.Commande;
import com.pharmacy.commande.repository.CommandeRepository;
import com.pharmacy.commande.service.CommandeService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/commandes")
public class CommandeController {

    @Autowired
    private CommandeService commandeService;

    @Autowired
    private CommandeRepository commandeRepository;

    @PostMapping
    @PreAuthorize("hasAnyRole('USER', 'PHARMACIST', 'ADMIN')")
    public ResponseEntity<?> creerCommande(
            @RequestBody CommandeRequest request) {
        try {
            Commande commande = commandeService.creerCommande(request);
            return ResponseEntity.status(HttpStatus.CREATED)
                    .body(commande);
        } catch (Exception e) {
            return ResponseEntity.badRequest()
                    .body("Erreur: " + e.getMessage());
        }
    }

    @GetMapping
    @PreAuthorize("hasAnyRole('PHARMACIST', 'ADMIN')")
    public List<Commande> getAllCommandes() {
        return commandeRepository.findAll();
    }

    @GetMapping("/{id}")
    public ResponseEntity<Commande> getCommande(@PathVariable Long id) {
        return commandeRepository.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @GetMapping("/numero/{numero}")
    public ResponseEntity<Commande> getCommandeByNumero(
            @PathVariable String numero) {
        return commandeRepository.findByNumeroCommande(numero)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @GetMapping("/client/{email}")
    public List<Commande> getCommandesByClient(@PathVariable String email) {
        return commandeRepository.findByClientEmail(email);
    }

    @PutMapping("/{id}/statut")
    @PreAuthorize("hasAnyRole('PHARMACIST', 'ADMIN')")
    public ResponseEntity<Commande> changerStatut(
            @PathVariable Long id,
            @RequestParam Commande.StatutCommande statut) {
        try {
            Commande commande = commandeService.changerStatut(id, statut);
            return ResponseEntity.ok(commande);
        } catch (Exception e) {
            return ResponseEntity.notFound().build();
        }
    }
}
