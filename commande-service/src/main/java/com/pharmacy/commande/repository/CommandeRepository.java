package com.pharmacy.commande.repository;

import com.pharmacy.commande.entity.Commande;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface CommandeRepository extends JpaRepository<Commande, Long> {

    Optional<Commande> findByNumeroCommande(String numeroCommande);

    List<Commande> findByClientEmail(String email);

    List<Commande> findByStatut(Commande.StatutCommande statut);
}
