package com.pharmacy.commande.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Commande {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String numeroCommande;

    @Column(nullable = false)
    private LocalDateTime dateCommande;

    @Column(nullable = false)
    private String clientNom;

    @Column(nullable = false)
    private String clientEmail;

    private String clientTelephone;

    @Column(nullable = false)
    private String adresseLivraison;

    @OneToMany(mappedBy = "commande", cascade = CascadeType.ALL,
            orphanRemoval = true)
    private List<LigneCommande> lignes = new ArrayList<>();

    @Column(nullable = false)
    private Double montantTotal;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private StatutCommande statut;

    private String commentaire;

    public enum StatutCommande {
        EN_ATTENTE,
        CONFIRMEE,
        EN_PREPARATION,
        EXPEDIEE,
        LIVREE,
        ANNULEE
    }
}
