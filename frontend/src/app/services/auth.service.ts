import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable, BehaviorSubject } from 'rxjs';
import { tap } from 'rxjs/operators';
import { environment } from '../../environments/environment';

export interface LoginRequest {
  email: string;
  password: string;
}

export interface RegisterRequest {
  prenom: string;
  nom: string;
  email: string;
  password: string;
  telephone?: string;
}

export interface AuthResponse {
  token: string;
  type: string;
  id: number;
  email: string;
  prenom: string;
  nom: string;
  role: string;
  message: string;
}

export interface User {
  id: number;
  email: string;
  prenom: string;
  nom: string;
  role: string;
}

@Injectable({
  providedIn: 'root'
})
export class AuthService {
  private apiUrl = `${environment.apiBase}/auth`;
  private currentUserSubject = new BehaviorSubject<User | null>(null);
  public currentUser$ = this.currentUserSubject.asObservable();

  constructor(private http: HttpClient) {
    this.loadStoredUser();
  }

  get currentUserValue(): User | null {
    return this.currentUserSubject.value;
  }

  private loadStoredUser() {
    const storedUser = localStorage.getItem('currentUser');
    if (storedUser) {
      this.currentUserSubject.next(JSON.parse(storedUser));
    }
  }

  register(request: RegisterRequest): Observable<AuthResponse> {
    return this.http.post<AuthResponse>(`${this.apiUrl}/register`, request)
      .pipe(
        tap(response => {
          if (response.token) {
            // Vider le panier avant de stocker le nouvel utilisateur
            this.clearCartOnLogin();
            this.storeAuthData(response);
          }
        })
      );
  }

  login(request: LoginRequest): Observable<AuthResponse> {
    // Vérifier si c'est un utilisateur différent
    const previousUser = this.getCurrentUser();
    
    return this.http.post<AuthResponse>(`${this.apiUrl}/login`, request)
      .pipe(
        tap(response => {
          if (response.token) {
            // Si c'est un utilisateur différent, vider le panier
            if (!previousUser || previousUser.email !== response.email) {
              this.clearCartOnLogin();
            }
            this.storeAuthData(response);
          }
        })
      );
  }

  // Nouvelle méthode : inscription en tant que livreur (utilise /register-livreur)
  registerLivreur(request: RegisterRequest): Observable<AuthResponse> {
    return this.http.post<AuthResponse>(`${this.apiUrl}/register-livreur`, request)
      .pipe(
        tap(response => {
          if (response.token) {
            // Vider le panier avant de stocker le nouvel utilisateur
            this.clearCartOnLogin();
            this.storeAuthData(response);
          }
        })
      );
  }

  private clearCartOnLogin() {
    localStorage.removeItem('cart');
  }

  private storeAuthData(response: AuthResponse) {
    localStorage.setItem('token', response.token);
    const user: User = {
      id: response.id,
      email: response.email,
      prenom: response.prenom,
      nom: response.nom,
      role: response.role
    };
    localStorage.setItem('currentUser', JSON.stringify(user));
    this.currentUserSubject.next(user);
  }

  logout() {
    localStorage.removeItem('token');
    localStorage.removeItem('currentUser');
    // Vider le panier lors de la déconnexion
    localStorage.removeItem('cart');
    this.currentUserSubject.next(null);
  }

  getToken(): string | null {
    return localStorage.getItem('token');
  }

  isLoggedIn(): boolean {
    return !!this.getToken();
  }

  getCurrentUser(): User | null {
    return this.currentUserSubject.value;
  }
}
