package com.pharmacy.produit.controller;

import com.pharmacy.produit.entity.Produit;
import com.pharmacy.produit.repository.ProduitRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/custom")
public class ProduitController {

    @Autowired
    private ProduitRepository produitRepository;

    @PutMapping("/produits/{id}/reduire-stock")
    public ResponseEntity<?> reduireStock(@PathVariable Long id,
                                          @RequestParam Integer quantite) {
        return produitRepository.findById(id)
                .map(produit -> {
                    if (produit.getStock() >= quantite) {
                        produit.setStock(produit.getStock() - quantite);
                        if (produit.getStock() == 0) {
                            produit.setDisponible(false);
                        }
                        produitRepository.save(produit);
                        return ResponseEntity.ok(produit);
                    } else {
                        return ResponseEntity.badRequest()
                                .body("Stock insuffisant");
                    }
                })
                .orElse(ResponseEntity.notFound().build());
    }

    @GetMapping("/produits/{id}/verifier-stock")
    public ResponseEntity<?> verifierStock(@PathVariable Long id,
                                           @RequestParam Integer quantite) {
        return produitRepository.findById(id)
                .map(produit -> {
                    boolean disponible = produit.getStock() >= quantite &&
                            produit.getDisponible();
                    return ResponseEntity.ok(new StockResponse(disponible,
                            produit.getStock()));
                })
                .orElse(ResponseEntity.notFound().build());
    }

    record StockResponse(boolean disponible, int stockActuel) {}
}
