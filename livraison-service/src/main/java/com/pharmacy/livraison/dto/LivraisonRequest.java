package com.pharmacy.livraison.dto;

import lombok.Data;

@Data
public class LivraisonRequest {
    private Long commandeId;
    private String numeroCommande;
    private String adresse;
    private String commentaire;
}

