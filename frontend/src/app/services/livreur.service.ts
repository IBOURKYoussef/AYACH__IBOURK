import { Injectable } from "@angular/core";
import { HttpClient } from "@angular/common/http";
import { Observable } from "rxjs";
import { environment } from "../../environments/environment";

@Injectable({ providedIn: "root" })
export class LivreurService {
  private apiUrl = `${environment.apiBase}/livreurs`;

  constructor(private http: HttpClient) {}

  /**
   * Enregistrer un nouveau livreur (ADMIN)
   */
  enregistrerLivreur(data: any): Observable<any> {
    return this.http.post<any>(`${this.apiUrl}/register`, data);
  }

  /**
   * Récupérer les informations du livreur
   */
  getLivreurByUserId(userId: number): Observable<any> {
    return this.http.get<any>(`${this.apiUrl}/user/${userId}`);
  }

  /**
   * Vérifier si un utilisateur est livreur
   */
  isLivreur(userId: number): Observable<boolean> {
    return this.http.get<boolean>(`${this.apiUrl}/check/${userId}`);
  }

  /**
   * Mettre à jour la position GPS du livreur
   */
  updatePositionGPS(livreurId: number, latitude: number, longitude: number): Observable<any> {
    return this.http.put<any>(
      `${this.apiUrl}/${livreurId}/position`,
      {},
      { params: { latitude: String(latitude), longitude: String(longitude) } }
    );
  }

  /**
   * Mettre à jour le statut du livreur
   */
  updateStatut(livreurId: number, statut: string): Observable<any> {
    return this.http.put<any>(
      `${this.apiUrl}/${livreurId}/statut`,
      {},
      { params: { statut } }
    );
  }
}

