export interface LigneCommande {
  id?: number;
  produitId: number;
  produitNom: string;
  quantite: number;
  prixUnitaire: number;
  sousTotal: number;
}

export interface Commande {
  id?: number;
  numeroCommande?: string;
  dateCommande?: string;
  clientNom: string;
  clientEmail?: string;
  clientTelephone?: string;
  adresseLivraison?: string;
  lignes: LigneCommande[];
  montantTotal: number;
  statut?: string;
  commentaire?: string;
}
