import { Injectable } from "@angular/core";
import { HttpClient } from "@angular/common/http";
import { Observable } from "rxjs";
import { environment } from "../../environments/environment";

@Injectable({ providedIn: "root" })
export class LivraisonService {
  private livreurApiUrl = `${environment.apiBase}/livraisons-livreur`;
  private itineraireApiUrl = `${environment.apiBase}/itineraires`;

  constructor(private http: HttpClient) {}

  /**
   * Récupérer toutes les livraisons d'un livreur
   */
  getMesLivraisons(livreurNom: string): Observable<any[]> {
    return this.http.get<any[]>(
      `${this.livreurApiUrl}/mes-livraisons`,
      { params: { livreur: livreurNom } }
    );
  }

  /**
   * Récupérer les livraisons en cours
   */
  getLivraisonsEnCours(livreurNom: string): Observable<any[]> {
    return this.http.get<any[]>(
      `${this.livreurApiUrl}/en-cours`,
      { params: { livreur: livreurNom } }
    );
  }

  /**
   * Démarrer une livraison
   */
  demarrerLivraison(id: number): Observable<any> {
    return this.http.put<any>(
      `${this.livreurApiUrl}/${id}/demarrer`,
      {}
    );
  }

  /**
   * Terminer une livraison
   */
  terminerLivraison(id: number, commentaire?: string): Observable<any> {
    return this.http.put<any>(
      `${this.livreurApiUrl}/${id}/terminer`,
      {},
      { params: commentaire ? { commentaire } : {} }
    );
  }

  /**
   * Marquer une livraison comme échouée
   */
  marquerEchec(id: number, raison: string): Observable<any> {
    return this.http.put<any>(
      `${this.livreurApiUrl}/${id}/echec`,
      {},
      { params: { raison } }
    );
  }

  /**
   * Récupérer l'itinéraire pour une livraison
   */
  obtenirItineraire(
    livraisonId: number,
    livreurNom: string,
    livreurLat?: number,
    livreurLon?: number
  ): Observable<any> {
    let params: any = { livreurNom };
    if (livreurLat !== undefined) params.livreurLat = livreurLat;
    if (livreurLon !== undefined) params.livreurLon = livreurLon;

    return this.http.get<any>(
      `${this.itineraireApiUrl}/${livraisonId}`,
      { params }
    );
  }
}

