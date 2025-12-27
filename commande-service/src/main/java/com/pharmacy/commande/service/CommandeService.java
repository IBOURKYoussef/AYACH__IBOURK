package com.pharmacy.commande.service;

import com.pharmacy.commande.client.LivreurInfo;
import com.pharmacy.commande.client.LivraisonRequest;
import com.pharmacy.commande.client.ProduitClient;
import com.pharmacy.commande.client.ProduitDTO;
import com.pharmacy.commande.client.StockResponse;
import com.pharmacy.commande.dto.CommandeRequest;
import com.pharmacy.commande.dto.LigneCommandeRequest;
import com.pharmacy.commande.entity.Commande;
import com.pharmacy.commande.entity.LigneCommande;
import com.pharmacy.commande.repository.CommandeRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestTemplate;

import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.List;
import java.util.Random;
import java.util.UUID;

@Service
public class CommandeService {

    @Autowired
    private CommandeRepository commandeRepository;

    @Autowired
    private ProduitClient produitClient;

    @Autowired
    private EmailService emailService;

    @Autowired
    private LivraisonService livraisonService;

    @Value("${user.service.url:http://localhost:8084}")
    private String userServiceUrl; // ex: http://localhost:8084

    private final RestTemplate restTemplate = new RestTemplate();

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

        // Configuration de la livraison
        Commande.ModeLivraison modeLivraison = request.getModeLivraison() != null 
                ? request.getModeLivraison() 
                : Commande.ModeLivraison.STANDARD;
        
        commande.setModeLivraison(modeLivraison);
        commande.setInstructionsLivraison(request.getInstructionsLivraison());
        commande.setFraisLivraison(livraisonService.calculerFraisLivraison(modeLivraison));
        commande.setDateLivraisonEstimee(livraisonService.calculerDateLivraisonEstimee(modeLivraison));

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

        // Montant total = produits + frais de livraison
        commande.setMontantTotal(montantTotal + commande.getFraisLivraison());

        Commande savedCommande = commandeRepository.save(commande);

        // Envoyer l'email de confirmation
        emailService.envoyerConfirmationCommande(savedCommande);

        // ---- NOUVEAU: affecter un livreur disponible (aléatoire) ----
        try {
            String url = userServiceUrl + "/api/livreurs/available";
            LivreurInfo[] livreurs = restTemplate.getForObject(url, LivreurInfo[].class);
            if (livreurs != null && livreurs.length > 0) {
                List<LivreurInfo> list = Arrays.asList(livreurs);
                LivreurInfo choisi = list.get(new Random().nextInt(list.size()));

                // Créer une demande de livraison vers le service de livraison (si présent)
                try {
                    LivraisonRequest lreq = new LivraisonRequest(
                        savedCommande.getId(),
                        savedCommande.getNumeroCommande(),
                        savedCommande.getClientNom(),
                        savedCommande.getClientEmail(),
                        savedCommande.getClientTelephone(),
                        savedCommande.getAdresseLivraison(),
                        savedCommande.getModeLivraison() != null ? savedCommande.getModeLivraison().name() : "STANDARD"
                    );

                    // Appel au service livraison local (implémentation existante)
                    // méthode supposée: creerLivraison(LivraisonRequest)
                    livraisonService.creerLivraison(lreq);

                } catch (Exception e) {
                    // log et continuer: création de livraison non critique ici
                    System.err.println("Erreur création livraison: " + e.getMessage());
                }

                // Préparer lien vers dashboard livreur (frontend)
                String dashboardLink = "http://localhost:4200/livreur?userId=" + choisi.getUserId() + "&commandeId=" + savedCommande.getId();

                // Envoyer email d'affectation au livreur
                emailService.envoyerAffectationLivreur(choisi.getEmail(),
                        choisi.getPrenom() + " " + choisi.getNom(),
                        savedCommande,
                        dashboardLink);
            } else {
                System.out.println("Aucun livreur disponible pour l'affectation automatique.");
            }
        } catch (Exception ex) {
            System.err.println("Erreur lors de la recherche de livreurs disponibles: " + ex.getMessage());
        }
        // ---- FIN affectation ----

        return savedCommande;
    }

    private String genererNumeroCommande() {
        return "CMD-" + UUID.randomUUID().toString().substring(0, 8)
                .toUpperCase();
    }
    public Commande changerStatut(Long id, Commande.StatutCommande statut) {
        Commande commande = commandeRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Commande non trouvée"));
        
        Commande.StatutCommande ancienStatut = commande.getStatut();
        commande.setStatut(statut);
        Commande updatedCommande = commandeRepository.save(commande);
        
        // Envoyer email selon le nouveau statut
        if (statut == Commande.StatutCommande.EXPEDIEE || 
            statut == Commande.StatutCommande.EN_COURS_DE_LIVRAISON) {
            emailService.envoyerEmailExpedition(updatedCommande);
        } else if (statut == Commande.StatutCommande.LIVREE) {
            emailService.envoyerEmailLivraison(updatedCommande);
        }
        
        return updatedCommande;
    }
}
