package com.pharmacy.commande.client;

import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.*;

@FeignClient(name = "produit-service")
public interface ProduitClient {

    @GetMapping("/api/produits/{id}")
    ProduitDTO getProduit(@PathVariable Long id);

    @GetMapping("/api/custom/produits/{id}/verifier-stock")
    StockResponse verifierStock(@PathVariable Long id,
                                @RequestParam Integer quantite);

    @PutMapping("/api/custom/produits/{id}/reduire-stock")
    ProduitDTO reduireStock(@PathVariable Long id,
                            @RequestParam Integer quantite);
}
