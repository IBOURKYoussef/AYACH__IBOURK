import { Component } from '@angular/core';
import { Router } from '@angular/router';
import { AuthService, LoginRequest, RegisterRequest } from '../../services/auth.service';

@Component({
  selector: 'app-auth',
  templateUrl: './auth.component.html',
  styleUrls: ['./auth.component.css']
})
export class AuthComponent {
  isLoginMode = true;
  
  // Form fields
  email = '';
  password = '';
  confirmPassword = '';
  nom = '';
  prenom = '';
  telephone = '';
  
  loading = false;
  errorMessage = '';
  successMessage = '';

  constructor(
    private router: Router,
    private authService: AuthService
  ) {}

  toggleMode() {
    this.isLoginMode = !this.isLoginMode;
    this.errorMessage = '';
    this.successMessage = '';
  }

  onSubmit() {
    this.errorMessage = '';
    this.successMessage = '';
    
    if (!this.email || !this.password) {
      this.errorMessage = 'Veuillez remplir tous les champs obligatoires';
      return;
    }

    if (!this.isLoginMode) {
      if (this.password !== this.confirmPassword) {
        this.errorMessage = 'Les mots de passe ne correspondent pas';
        return;
      }
      if (!this.nom || !this.prenom) {
        this.errorMessage = 'Veuillez remplir votre nom et prénom';
        return;
      }
      this.register();
    } else {
      this.login();
    }
  }

  private login() {
    this.loading = true;
    const request: LoginRequest = {
      email: this.email,
      password: this.password
    };

    this.authService.login(request).subscribe({
      next: (response) => {
        this.loading = false;
        if (response.token) {
          this.successMessage = 'Connexion réussie! Redirection...';
          setTimeout(() => {
            this.router.navigate(['/']);
          }, 1500);
        } else {
          this.errorMessage = response.message || 'Erreur de connexion';
        }
      },
      error: (err) => {
        this.loading = false;
        this.errorMessage = err.error?.message || 'Email ou mot de passe incorrect';
      }
    });
  }

  private register() {
    this.loading = true;
    const request: RegisterRequest = {
      prenom: this.prenom,
      nom: this.nom,
      email: this.email,
      password: this.password,
      telephone: this.telephone || undefined
    };

    this.authService.register(request).subscribe({
      next: (response) => {
        this.loading = false;
        if (response.token) {
          this.successMessage = 'Compte créé avec succès! Redirection...';
          setTimeout(() => {
            this.router.navigate(['/']);
          }, 1500);
        } else {
          this.errorMessage = response.message || 'Erreur lors de l\'inscription';
        }
      },
      error: (err) => {
        this.loading = false;
        this.errorMessage = err.error?.message || 'Erreur lors de l\'inscription';
      }
    });
  }
}
