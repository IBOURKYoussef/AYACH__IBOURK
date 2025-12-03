package com.pharmacy.commande.service;

import com.pharmacy.commande.client.ProduitClient;
import com.pharmacy.commande.client.ProduitDTO;
import com.pharmacy.commande.client.StockResponse;
import com.pharmacy.commande.dto.CommandeRequest;
import com.pharmacy.commande.dto.LigneCommandeRequest;
import com.pharmacy.commande.entity.Commande;
import com.pharmacy.commande.entity.LigneCommande;
import com.pharmacy.commande.repository.CommandeRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.UUID;

@Service
public class CommandeService {

    @Autowired
    private CommandeRepository commandeRepository;

    @Autowired
    private ProduitClient produitClient;

    @Autowired
    private EmailService emailService;

    @Transactional
    public Commande creerCommande(CommandeRequest request) {
        // Vérifier le stock pour tous les produits
        for (LigneCommandeRequest ligne : request.getLignes()) {
            StockResponse stock = produitClient.verifierStock(
                    ligne.getProduitId(), ligne.getQuantite());

            if (!stock.disponible()) {
                throw new RuntimeException(
                        "Stock insuffisant pour le produit ID: " +
                                ligne.getProduitId());
            }
        }

        // Créer la commande
        Commande commande = new Commande();
        commande.setNumeroCommande(genererNumeroCommande());
        commande.setDateCommande(LocalDateTime.now());
        commande.setClientNom(request.getClientNom());
        commande.setClientEmail(request.getClientEmail());
        commande.setClientTelephone(request.getClientTelephone());
        commande.setAdresseLivraison(request.getAdresseLivraison());
        commande.setCommentaire(request.getCommentaire());
        commande.setStatut(Commande.StatutCommande.EN_ATTENTE);

        double montantTotal = 0.0;

        // Créer les lignes de commande et réduire le stock
        for (LigneCommandeRequest ligneReq : request.getLignes()) {
            ProduitDTO produit = produitClient.getProduit(
                    ligneReq.getProduitId());

            LigneCommande ligne = new LigneCommande();
            ligne.setCommande(commande);
            ligne.setProduitId(produit.getId());
            ligne.setProduitNom(produit.getNom());
            ligne.setQuantite(ligneReq.getQuantite());
            ligne.setPrixUnitaire(produit.getPrix());
            ligne.setSousTotal(produit.getPrix() * ligneReq.getQuantite());

            commande.getLignes().add(ligne);
            montantTotal += ligne.getSousTotal();

            // Réduire le stock
            produitClient.reduireStock(produit.getId(),
                    ligneReq.getQuantite());
        }

        commande.setMontantTotal(montantTotal);

        Commande savedCommande = commandeRepository.save(commande);

        // Envoyer l'email de confirmation
        emailService.envoyerConfirmationCommande(savedCommande);

        return savedCommande;
    }

    private String genererNumeroCommande() {
        return "CMD-" + UUID.randomUUID().toString().substring(0, 8)
                .toUpperCase();
    }

    public Commande changerStatut(Long id, Commande.StatutCommande statut) {
        Commande commande = commandeRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Commande non trouvée"));
        commande.setStatut(statut);
        return commandeRepository.save(commande);
    }
}
