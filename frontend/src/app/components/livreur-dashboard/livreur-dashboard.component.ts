import { Component, OnInit, OnDestroy } from '@angular/core';
import { Router } from '@angular/router';
import { LivraisonService } from '../../services/livraison.service';
import { Livraison } from '../../models/livraison.model';
import { Subject } from 'rxjs';
import { takeUntil } from 'rxjs/operators';
import { AuthService } from '../../services/auth.service';
import { LivraisonService as LivreurLivraisonService } from '../../services/livraison-livreur.service';

@Component({
  selector: 'app-livreur-dashboard',
  templateUrl: './livreur-dashboard.component.html',
  styleUrls: ['./livreur-dashboard.component.css']
})
export class LivreurDashboardComponent implements OnInit, OnDestroy {
  livraisons: Livraison[] = [];
  filteredLivraisons: Livraison[] = [];
  loading = false;
  error: string | null = null;
  statusFilter = 'TOUS';
  selectedLivraison: Livraison | null = null;

  livreurStatus = 'DISPONIBLE'; // DISPONIBLE, OCCUPE
  currentPosition = { lat: 33.5731, lon: -7.5898 };

  private destroy$ = new Subject<void>();
  private refreshInterval: any;

  // Use backend-aligned status values
  statusOptions = ['TOUS', 'EN_ATTENTE', 'EN_TRANSIT', 'LIVREE', 'ECHEC'];

  constructor(
    private livraisonService: LivraisonService,
    private livreurService: LivreurLivraisonService,
    private authService: AuthService,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.loadLivraisons();
    this.startAutoRefresh();
    this.startGpsTracking();
  }

  loadLivraisons(): void {
    this.loading = true;
    this.error = null;

    // Prefer livreur-specific endpoint so the livreur sees only relevant deliveries
    const currentUser = this.authService.getCurrentUser();
    const livreurIdentifier = currentUser?.email || `${currentUser?.prenom} ${currentUser?.nom}` || '';

    this.livreurService
      .getMesLivraisons(livreurIdentifier)
      .pipe(takeUntil(this.destroy$))
      .subscribe({
        next: (data) => {
          this.livraisons = data || [];
          this.applyFilters();
          this.loading = false;
        },
        error: (err) => {
          this.error = 'Erreur lors du chargement des livraisons';
          this.loading = false;
          console.error('Erreur:', err);
        }
      });
  }

  applyFilters(): void {
    if (this.statusFilter === 'TOUS') {
      this.filteredLivraisons = this.livraisons;
    } else {
      this.filteredLivraisons = this.livraisons.filter(
        (l) => l.statut === this.statusFilter
      );
    }
  }

  onStatusFilterChange(status: string): void {
    this.statusFilter = status;
    this.applyFilters();
  }

  selectLivraison(livraison: Livraison): void {
    this.selectedLivraison = livraison;
  }

  viewOnMap(livraison: Livraison): void {
    this.router.navigate(['/livreur/map', livraison.id]);
  }

  startDelivery(livraison: Livraison): void {
    if (!livraison.id) return;

    this.livraisonService
      .updateStatut(livraison.id, 'EN_TRANSIT')
      .pipe(takeUntil(this.destroy$))
      .subscribe({
        next: () => {
          livraison.statut = 'EN_TRANSIT';
          this.livreurStatus = 'OCCUPE';
          this.showSuccess('Livraison commencée');
        },
        error: (err) => {
          this.error = 'Erreur lors du démarrage de la livraison';
          console.error('Erreur:', err);
        }
      });
  }

  completeDelivery(livraison: Livraison): void {
    if (!livraison.id) return;

    this.livraisonService
      .updateStatut(livraison.id, 'LIVREE')
      .pipe(takeUntil(this.destroy$))
      .subscribe({
        next: () => {
          livraison.statut = 'LIVREE';
          this.selectedLivraison = null;
          this.applyFilters();
          this.showSuccess('Livraison marquée comme complétée');
        },
        error: (err) => {
          this.error = 'Erreur lors de la finalisation de la livraison';
          console.error('Erreur:', err);
        }
      });
  }

  failDelivery(livraison: Livraison): void {
    if (!livraison.id) return;

    this.livraisonService
      .updateStatut(livraison.id, 'ECHEC')
      .pipe(takeUntil(this.destroy$))
      .subscribe({
        next: () => {
          livraison.statut = 'ECHEC';
          this.selectedLivraison = null;
          this.applyFilters();
          this.showError('Livraison marquée comme échouée');
        },
        error: (err) => {
          this.error = 'Erreur lors du marquage de la livraison comme échouée';
          console.error('Erreur:', err);
        }
      });
  }

  startAutoRefresh(): void {
    // Rafraîchir toutes les 30 secondes
    this.refreshInterval = setInterval(() => {
      this.loadLivraisons();
    }, 30000);
  }

  startGpsTracking(): void {
    if (navigator.geolocation) {
      navigator.geolocation.getCurrentPosition(
        (position) => {
          this.currentPosition = {
            lat: position.coords.latitude,
            lon: position.coords.longitude
          };
        },
        (error) => {
          console.log('Erreur géolocalisation:', error.message);
        }
      );

      // Mettre à jour toutes les 30 secondes
      setInterval(() => {
        navigator.geolocation.getCurrentPosition(
          (position) => {
            this.currentPosition = {
              lat: position.coords.latitude,
              lon: position.coords.longitude
            };
          },
          (error) => {
            console.log('Erreur géolocalisation:', error.message);
          }
        );
      }, 30000);
    }
  }

  changeDelivererStatus(status: string): void {
    this.livreurStatus = status;
    // Ici on pourrait envoyer le statut au serveur
  }

  refreshNow(): void {
    this.loadLivraisons();
  }

  closeDetails(): void {
    this.selectedLivraison = null;
  }

  private showSuccess(message: string): void {
    // Afficher un message de succès (peut être remplacé par un toast service)
    console.log('Succès:', message);
    setTimeout(() => {
      this.error = null;
    }, 5000);
  }

  private showError(message: string): void {
    this.error = message;
  }

  getStatutColor(statut: string): string {
    switch (statut) {
      case 'EN_ATTENTE':
        return '#ffc107';
      case 'EN_TRANSIT':
        return '#17a2b8';
      case 'LIVREE':
        return '#28a745';
      case 'ECHEC':
        return '#dc3545';
      default:
        return '#6c757d';
    }
  }

  ngOnDestroy(): void {
    this.destroy$.next();
    this.destroy$.complete();
    if (this.refreshInterval) {
      clearInterval(this.refreshInterval);
    }
  }
}
