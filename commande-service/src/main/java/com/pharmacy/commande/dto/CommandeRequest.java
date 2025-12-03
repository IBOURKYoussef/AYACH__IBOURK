package com.pharmacy.commande.dto;

import lombok.Data;
import java.util.List;

@Data
public class CommandeRequest {
    private String clientNom;
    private String clientEmail;
    private String clientTelephone;
    private String adresseLivraison;
    private String commentaire;
    private List<LigneCommandeRequest> lignes;
}
