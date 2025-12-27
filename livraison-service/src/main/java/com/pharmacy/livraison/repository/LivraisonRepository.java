package com.pharmacy.livraison.repository;

import com.pharmacy.livraison.entity.Livraison;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface LivraisonRepository extends JpaRepository<Livraison, Long> {

    Optional<Livraison> findByNumeroSuivi(String numeroSuivi);

    Optional<Livraison> findByCommandeId(Long commandeId);

    List<Livraison> findByStatut(Livraison.StatutLivraison statut);

    List<Livraison> findByVille(String ville);

    // Nouvelles méthodes pour les livreurs
    List<Livraison> findByLivreur(String livreur);

    List<Livraison> findByLivreurAndStatut(String livreur, Livraison.StatutLivraison statut);
}

