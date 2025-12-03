package com.pharmacy.produit.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Entity
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Produit {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String nom;

    private String description;

    @Column(nullable = false)
    private Double prix;

    @Column(nullable = false)
    private Integer stock;

    private String categorie;

    private String laboratoire;

    private LocalDate dateExpiration;

    private Boolean prescriptionRequise;

    private String imageUrl;

    @Column(nullable = false)
    private Boolean disponible = true;
}
