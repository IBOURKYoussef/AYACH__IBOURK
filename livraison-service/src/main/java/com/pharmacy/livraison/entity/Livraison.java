package com.pharmacy.livraison.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Entity
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Livraison {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true)
    private String numeroSuivi;

    @Column(nullable = false)
    private Long commandeId;

    @Column(nullable = false)
    private String numeroCommande;

    @Column(nullable = false)
    private String adresse;

    private String ville;

    private String codePostal;

    private String pays;

    private Double latitude;

    private Double longitude;

    @Column(nullable = false)
    private LocalDateTime dateCreation;

    private LocalDateTime dateExpedition;

    private LocalDateTime dateLivraisonPrevue;

    private LocalDateTime dateLivraisonReelle;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private StatutLivraison statut;

    private String livreur;

    private String telephoneLivreur;

    private String commentaire;

    @Column(nullable = false)
    private Double fraisLivraison;

    public enum StatutLivraison {
        EN_ATTENTE,
        PREPAREE,
        EN_TRANSIT,
        EN_COURS_DE_LIVRAISON,
        LIVREE,
        ECHEC,
        RETOURNEE
    }
}
