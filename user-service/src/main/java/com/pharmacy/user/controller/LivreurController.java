package com.pharmacy.user.controller;

import com.pharmacy.user.dto.LivreurRegisterRequest;
import com.pharmacy.user.entity.Livreur;
import com.pharmacy.user.service.LivreurService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/livreurs")
@CrossOrigin(origins = {"http://localhost:4200", "http://localhost:8080"})
public class LivreurController {

    @Autowired
    private LivreurService livreurService;

    @PostMapping("/register")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> enregistrerLivreur(@Valid @RequestBody LivreurRegisterRequest request) {
        try {
            Livreur livreur = livreurService.enregistrerLivreur(request);
            return ResponseEntity.status(HttpStatus.CREATED).body(livreur);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Erreur: " + e.getMessage());
        }
    }

    @GetMapping("/user/{userId}")
    public ResponseEntity<?> getLivreurByUserId(@PathVariable Long userId) {
        try {
            Livreur livreur = livreurService.getLivreurByUserId(userId);
            return ResponseEntity.ok(livreur);
        } catch (Exception e) {
            return ResponseEntity.notFound().build();
        }
    }

    @PutMapping("/{id}/position")
    @PreAuthorize("hasAnyRole('LIVREUR', 'ADMIN')")
    public ResponseEntity<?> updatePositionGPS(@PathVariable Long id,
                                               @RequestParam Double latitude,
                                               @RequestParam Double longitude) {
        try {
            Livreur livreur = livreurService.updatePositionGPS(id, latitude, longitude);
            return ResponseEntity.ok(livreur);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Erreur: " + e.getMessage());
        }
    }

    @PutMapping("/{id}/statut")
    @PreAuthorize("hasAnyRole('LIVREUR', 'ADMIN')")
    public ResponseEntity<?> updateStatut(@PathVariable Long id,
                                          @RequestParam Livreur.StatutLivreur statut) {
        try {
            Livreur livreur = livreurService.updateStatut(id, statut);
            return ResponseEntity.ok(livreur);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Erreur: " + e.getMessage());
        }
    }

    @GetMapping("/check/{userId}")
    public ResponseEntity<Boolean> isLivreur(@PathVariable Long userId) {
        boolean is = livreurService.isLivreur(userId);
        return ResponseEntity.ok(is);
    }

    @GetMapping("/available")
    @PreAuthorize("hasAnyRole('PHARMACIST', 'ADMIN')")
    public ResponseEntity<List<Livreur>> getAvailableLivreurs() {
        try {
            List<Livreur> disponibles = livreurService.findByStatut(Livreur.StatutLivreur.DISPONIBLE);
            return ResponseEntity.ok(disponibles);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }
}

