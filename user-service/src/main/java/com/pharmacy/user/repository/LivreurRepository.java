package com.pharmacy.user.repository;

import com.pharmacy.user.entity.Livreur;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface LivreurRepository extends JpaRepository<Livreur, Long> {
    Optional<Livreur> findByUserId(Long userId);
    boolean existsByUserId(Long userId);

    List<Livreur> findByStatut(Livreur.StatutLivreur statut);
}

