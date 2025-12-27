export interface Livraison {
  id: number;
  numeroSuivi: string;
  commandeId: number;
  numeroCommande: string;
  adresse: string;
  ville?: string;
  codePostal?: string;
  pays?: string;
  latitude?: number;
  longitude?: number;
  dateCreation: string;
  dateExpedition?: string;
  dateLivraisonPrevue?: string;
  dateLivraisonReelle?: string;
  // Accepted status values (including aliases used in components)
  statut: 'EN_ATTENTE' | 'CONFIRMEE' | 'EN_PREPARATION' | 'PRETE_POUR_EXPEDITION' | 'EXPEDIEE' | 'EN_COURS_DE_LIVRAISON' | 'LIVREE' | 'ANNULEE' | 'ECHEC' | 'RETOURNEE' | 'PREPAREE' | 'EN_TRANSIT' | 'EN_COURS' | 'ECHOUEE';
  commentaire?: string;
  fraisLivraison: number;
  livreur?: string;
  telephoneLivreur?: string;

  // Additional aliases used by frontend components (map / dashboard)
  adresseLivraison?: string;  // alias for adresse
  latitudeLivraison?: number; // alias for latitude
  longitudeLivraison?: number; // alias for longitude
  nomClient?: string;  // used in dashboard detail panel
}

export interface Itineraire {
  livraison: Livraison;
  pharmacieLatitude: number;
  pharmacieLongitude: number;
  pharmacieAdresse: string;
  clientLatitude: number;
  clientLongitude: number;
  clientAdresse: string;
  distance: number;
  dureeEstimee?: number;
  livreurNom?: string;
  livreurLatitude?: number;
  livreurLongitude?: number;
}
