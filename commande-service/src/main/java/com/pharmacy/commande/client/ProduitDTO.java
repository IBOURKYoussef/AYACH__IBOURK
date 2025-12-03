package com.pharmacy.commande.client;

import lombok.Data;

@Data
public class ProduitDTO {
    private Long id;
    private String nom;
    private String description;
    private Double prix;
    private Integer stock;
    private String categorie;
    private Boolean disponible;
}

