package com.pharmacy.commande.config;

import com.pharmacy.commande.entity.Commande;
import com.pharmacy.commande.entity.LigneCommande;
import com.pharmacy.commande.repository.CommandeRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.time.LocalDateTime;
import java.util.List;

@Configuration
public class DataInitializer {

    @Bean
    CommandLineRunner initCommandes(CommandeRepository commandeRepository) {
        return args -> {
            if (commandeRepository.count() == 0) {
                // Commande 1
                Commande commande1 = new Commande();
                commande1.setNumeroCommande("CMD-A1B2C3D4");
                commande1.setDateCommande(LocalDateTime.now().minusDays(5));
                commande1.setClientNom("Jean Dupont");
                commande1.setClientEmail("jean.dupont@email.com");
                commande1.setClientTelephone("0612345678");
                commande1.setAdresseLivraison("12 Rue de la Paix, 75002 Paris");
                commande1.setStatut(Commande.StatutCommande.LIVREE);
                commande1.setMontantTotal(18.2);

                LigneCommande ligne1_1 = new LigneCommande();
                ligne1_1.setCommande(commande1);
                ligne1_1.setProduitId(1L);
                ligne1_1.setProduitNom("Paracétamol 500mg");
                ligne1_1.setQuantite(2);
                ligne1_1.setPrixUnitaire(5.5);
                ligne1_1.setSousTotal(11.0);

                LigneCommande ligne1_2 = new LigneCommande();
                ligne1_2.setCommande(commande1);
                ligne1_2.setProduitId(2L);
                ligne1_2.setProduitNom("Ibuprofène 400mg");
                ligne1_2.setQuantite(1);
                ligne1_2.setPrixUnitaire(7.2);
                ligne1_2.setSousTotal(7.2);

                commande1.setLignes(List.of(ligne1_1, ligne1_2));

                // Commande 2
                Commande commande2 = new Commande();
                commande2.setNumeroCommande("CMD-E5F6G7H8");
                commande2.setDateCommande(LocalDateTime.now().minusDays(3));
                commande2.setClientNom("Marie Martin");
                commande2.setClientEmail("marie.martin@email.com");
                commande2.setClientTelephone("0698765432");
                commande2.setAdresseLivraison("45 Avenue des Champs, 69001 Lyon");
                commande2.setStatut(Commande.StatutCommande.EN_ATTENTE);
                commande2.setMontantTotal(12.5);

                LigneCommande ligne2_1 = new LigneCommande();
                ligne2_1.setCommande(commande2);
                ligne2_1.setProduitId(3L);
                ligne2_1.setProduitNom("Amoxicilline 1g");
                ligne2_1.setQuantite(1);
                ligne2_1.setPrixUnitaire(12.5);
                ligne2_1.setSousTotal(12.5);

                commande2.setLignes(List.of(ligne2_1));

                // Commande 3
                Commande commande3 = new Commande();
                commande3.setNumeroCommande("CMD-I9J0K1L2");
                commande3.setDateCommande(LocalDateTime.now().minusDays(1));
                commande3.setClientNom("Pierre Dubois");
                commande3.setClientEmail("pierre.dubois@email.com");
                commande3.setClientTelephone("0645678901");
                commande3.setAdresseLivraison("78 Boulevard Victor Hugo, 33000 Bordeaux");
                commande3.setStatut(Commande.StatutCommande.EN_ATTENTE);
                commande3.setMontantTotal(24.8);

                LigneCommande ligne3_1 = new LigneCommande();
                ligne3_1.setCommande(commande3);
                ligne3_1.setProduitId(4L);
                ligne3_1.setProduitNom("Doliprane 1000mg");
                ligne3_1.setQuantite(2);
                ligne3_1.setPrixUnitaire(6.8);
                ligne3_1.setSousTotal(13.6);

                LigneCommande ligne3_2 = new LigneCommande();
                ligne3_2.setCommande(commande3);
                ligne3_2.setProduitId(5L);
                ligne3_2.setProduitNom("Aspirine 100mg");
                ligne3_2.setQuantite(2);
                ligne3_2.setPrixUnitaire(4.5);
                ligne3_2.setSousTotal(9.0);

                LigneCommande ligne3_3 = new LigneCommande();
                ligne3_3.setCommande(commande3);
                ligne3_3.setProduitId(1L);
                ligne3_3.setProduitNom("Paracétamol 500mg");
                ligne3_3.setQuantite(1);
                ligne3_3.setPrixUnitaire(5.5);
                ligne3_3.setSousTotal(5.5);

                commande3.setLignes(List.of(ligne3_1, ligne3_2, ligne3_3));

                // Commande 4
                Commande commande4 = new Commande();
                commande4.setNumeroCommande("CMD-M3N4O5P6");
                commande4.setDateCommande(LocalDateTime.now().minusHours(12));
                commande4.setClientNom("Sophie Lefebvre");
                commande4.setClientEmail("sophie.lefebvre@email.com");
                commande4.setClientTelephone("0687654321");
                commande4.setAdresseLivraison("23 Rue Nationale, 59000 Lille");
                commande4.setStatut(Commande.StatutCommande.EN_PREPARATION);
                commande4.setMontantTotal(19.7);

                LigneCommande ligne4_1 = new LigneCommande();
                ligne4_1.setCommande(commande4);
                ligne4_1.setProduitId(2L);
                ligne4_1.setProduitNom("Ibuprofène 400mg");
                ligne4_1.setQuantite(2);
                ligne4_1.setPrixUnitaire(7.2);
                ligne4_1.setSousTotal(14.4);

                LigneCommande ligne4_2 = new LigneCommande();
                ligne4_2.setCommande(commande4);
                ligne4_2.setProduitId(1L);
                ligne4_2.setProduitNom("Paracétamol 500mg");
                ligne4_2.setQuantite(1);
                ligne4_2.setPrixUnitaire(5.5);
                ligne4_2.setSousTotal(5.5);

                commande4.setLignes(List.of(ligne4_1, ligne4_2));

                // Commande 5
                Commande commande5 = new Commande();
                commande5.setNumeroCommande("CMD-Q7R8S9T0");
                commande5.setDateCommande(LocalDateTime.now().minusHours(3));
                commande5.setClientNom("Luc Bernard");
                commande5.setClientEmail("luc.bernard@email.com");
                commande5.setClientTelephone("0634567890");
                commande5.setAdresseLivraison("56 Place du Capitole, 31000 Toulouse");
                commande5.setStatut(Commande.StatutCommande.EN_ATTENTE);
                commande5.setCommentaire("Livraison urgente si possible");
                commande5.setMontantTotal(35.9);

                LigneCommande ligne5_1 = new LigneCommande();
                ligne5_1.setCommande(commande5);
                ligne5_1.setProduitId(3L);
                ligne5_1.setProduitNom("Amoxicilline 1g");
                ligne5_1.setQuantite(2);
                ligne5_1.setPrixUnitaire(12.5);
                ligne5_1.setSousTotal(25.0);

                LigneCommande ligne5_2 = new LigneCommande();
                ligne5_2.setCommande(commande5);
                ligne5_2.setProduitId(4L);
                ligne5_2.setProduitNom("Doliprane 1000mg");
                ligne5_2.setQuantite(1);
                ligne5_2.setPrixUnitaire(6.8);
                ligne5_2.setSousTotal(6.8);

                LigneCommande ligne5_3 = new LigneCommande();
                ligne5_3.setCommande(commande5);
                ligne5_3.setProduitId(5L);
                ligne5_3.setProduitNom("Aspirine 100mg");
                ligne5_3.setQuantite(1);
                ligne5_3.setPrixUnitaire(4.5);
                ligne5_3.setSousTotal(4.5);

                commande5.setLignes(List.of(ligne5_1, ligne5_2, ligne5_3));

                commandeRepository.saveAll(List.of(commande1, commande2, commande3, commande4, commande5));
                System.out.println("✓ 5 commandes de test créées avec succès");
            }
        };
    }
}
