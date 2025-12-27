import { Component, OnInit, OnDestroy } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { LivraisonService } from '../../services/livraison.service';
import { Livraison } from '../../models/livraison.model';
import { Subject } from 'rxjs';
import { takeUntil } from 'rxjs/operators';

declare let L: any; // Leaflet

@Component({
  selector: 'app-livreur-map',
  templateUrl: './livreur-map.component.html',
  styleUrls: ['./livreur-map.component.css']
})
export class LivreurMapComponent implements OnInit, OnDestroy {
  livraison: Livraison | null = null;
  map: any;
  markers: { [key: string]: any } = {};
  polyline: any = null;
  loading = true;
  error: string | null = null;
  livraisonId: number | null = null;

  // Position du livreur
  livreurLat = 33.5731;
  livreurLon = -7.5898;

  // Positions fixes (à remplacer par les données réelles)
  pharmacieLat = 33.5731;
  pharmacieLon = -7.5898;
  clientLat = 33.5865;
  clientLon = -7.6012;

  distanceKm = 0;
  dureeMinutes = 0;

  private destroy$ = new Subject<void>();
  private gpsUpdateInterval: any;

  constructor(
    private route: ActivatedRoute,
    private livraisonService: LivraisonService
  ) {}

  ngOnInit(): void {
    this.route.params.pipe(takeUntil(this.destroy$)).subscribe((params) => {
      this.livraisonId = params['id'];
      if (this.livraisonId) {
        this.loadLivraison();
        this.initializeMap();
        this.startGpsTracking();
      }
    });
  }

  loadLivraison(): void {
    if (!this.livraisonId) return;

    this.livraisonService
      .getById(this.livraisonId)
      .pipe(takeUntil(this.destroy$))
      .subscribe({
        next: (data) => {
          this.livraison = data;
          // Mettre à jour les positions depuis la livraison
          if (data.latitude && data.longitude) {
            // Récupérer les coordonnées depuis les données
            this.clientLat = data.latitude;
            this.clientLon = data.longitude;
          }
          // Support pour les anciens noms de propriétés (rétro-compatibilité)
          if (data.latitudeLivraison && data.longitudeLivraison) {
            this.clientLat = data.latitudeLivraison;
            this.clientLon = data.longitudeLivraison;
          }
          this.loading = false;
          // Ajouter les marqueurs et trajet une fois la map initialisée
          if (this.map) {
            this.addMarkers();
            this.drawRoute();
          }
        },
        error: (err) => {
          this.error = 'Erreur lors du chargement de la livraison';
          this.loading = false;
          console.error('Erreur livraison:', err);
        }
      });
  }

  initializeMap(): void {
    // Attendre que le DOM soit prêt
    setTimeout(() => {
      const mapElement = document.getElementById('map');
      if (!mapElement) {
        console.error('Élément map non trouvé');
        return;
      }

      // Créer la map Leaflet
      this.map = L.map('map').setView(
        [this.pharmacieLat, this.pharmacieLon],
        13
      );

      // Ajouter les tuiles OpenStreetMap
      L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        attribution:
          '© OpenStreetMap contributors',
        maxZoom: 19,
        minZoom: 2
      }).addTo(this.map);

      this.addMarkers();
      this.drawRoute();
    }, 100);
  }

  addMarkers(): void {
    if (!this.map) return;

    // Supprimer les anciens marqueurs
    Object.values(this.markers).forEach((marker) => {
      if (marker) this.map.removeLayer(marker);
    });
    this.markers = {};

    // Marqueur pharmacie (vert)
    this.markers.pharmacie = L.marker([this.pharmacieLat, this.pharmacieLon], {
      icon: L.icon({
        iconUrl:
          'https://raw.githubusercontent.com/pointhi/leaflet-color-markers/master/img/marker-icon-2x-green.png',
        shadowUrl:
          'https://cdnjs.cloudflare.com/ajax/libs/leaflet/0.7.7/images/marker-shadow.png',
        iconSize: [25, 41],
        iconAnchor: [12, 41],
        popupAnchor: [1, -34],
        shadowSize: [41, 41]
      })
    })
      .bindPopup(`<b>Pharmacie</b><br>${this.pharmacieLat.toFixed(4)}, ${this.pharmacieLon.toFixed(4)}`)
      .addTo(this.map);

    // Marqueur client (rouge)
    this.markers.client = L.marker([this.clientLat, this.clientLon], {
      icon: L.icon({
        iconUrl:
          'https://raw.githubusercontent.com/pointhi/leaflet-color-markers/master/img/marker-icon-2x-red.png',
        shadowUrl:
          'https://cdnjs.cloudflare.com/ajax/libs/leaflet/0.7.7/images/marker-shadow.png',
        iconSize: [25, 41],
        iconAnchor: [12, 41],
        popupAnchor: [1, -34],
        shadowSize: [41, 41]
      })
    })
      .bindPopup(`<b>Client</b><br>${this.clientLat.toFixed(4)}, ${this.clientLon.toFixed(4)}`)
      .addTo(this.map);

    // Marqueur livreur (bleu)
    this.markers.livreur = L.marker([this.livreurLat, this.livreurLon], {
      icon: L.icon({
        iconUrl:
          'https://raw.githubusercontent.com/pointhi/leaflet-color-markers/master/img/marker-icon-2x-blue.png',
        shadowUrl:
          'https://cdnjs.cloudflare.com/ajax/libs/leaflet/0.7.7/images/marker-shadow.png',
        iconSize: [25, 41],
        iconAnchor: [12, 41],
        popupAnchor: [1, -34],
        shadowSize: [41, 41]
      })
    })
      .bindPopup(`<b>Vous</b><br>${this.livreurLat.toFixed(4)}, ${this.livreurLon.toFixed(4)}`)
      .addTo(this.map);

    // Centrer sur la pharmacie
    this.map.fitBounds([
      [this.pharmacieLat, this.pharmacieLon],
      [this.clientLat, this.clientLon],
      [this.livreurLat, this.livreurLon]
    ]);
  }

  drawRoute(): void {
    if (!this.map) return;

    // Supprimer l'ancien trajet
    if (this.polyline) {
      this.map.removeLayer(this.polyline);
    }

    // Trajet simple entre pharmacie et client (ligne pointillée)
    this.polyline = L.polyline(
      [
        [this.pharmacieLat, this.pharmacieLon],
        [this.clientLat, this.clientLon]
      ],
      {
        color: '#FF6B6B',
        weight: 3,
        opacity: 0.7,
        dashArray: '5, 10'
      }
    ).addTo(this.map);

    // Calculer distance approximative (formule Haversine)
    this.distanceKm = this.calculateDistance(
      this.pharmacieLat,
      this.pharmacieLon,
      this.clientLat,
      this.clientLon
    );

    // Estimer la durée (approx 30 km/h)
    this.dureeMinutes = Math.round((this.distanceKm / 30) * 60);
  }

  calculateDistance(lat1: number, lon1: number, lat2: number, lon2: number): number {
    const R = 6371; // Rayon terrestre en km
    const dLat = ((lat2 - lat1) * Math.PI) / 180;
    const dLon = ((lon2 - lon1) * Math.PI) / 180;
    const a =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos((lat1 * Math.PI) / 180) *
        Math.cos((lat2 * Math.PI) / 180) *
        Math.sin(dLon / 2) *
        Math.sin(dLon / 2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
  }

  startGpsTracking(): void {
    // Obtenir la position actuelle
    if (navigator.geolocation) {
      navigator.geolocation.getCurrentPosition(
        (position) => {
          this.livreurLat = position.coords.latitude;
          this.livreurLon = position.coords.longitude;
          if (this.map && this.markers.livreur) {
            this.addMarkers();
          }
        },
        (error) => {
          console.log('Erreur géolocalisation:', error.message);
          // Utiliser la position par défaut
        }
      );

      // Mettre à jour la position toutes les 30 secondes
      this.gpsUpdateInterval = setInterval(() => {
        navigator.geolocation.getCurrentPosition(
          (position) => {
            const newLat = position.coords.latitude;
            const newLon = position.coords.longitude;

            // Vérifier si la position a changé significativement
            const diff = this.calculateDistance(
              this.livreurLat,
              this.livreurLon,
              newLat,
              newLon
            );

            if (diff > 0.01) {
              // Plus de 10 mètres
              this.livreurLat = newLat;
              this.livreurLon = newLon;

              // Mettre à jour le marqueur
              if (this.markers.livreur) {
                this.markers.livreur.setLatLng([newLat, newLon]);
              }

              // Envoyer au serveur (optionnel)
              // this.updatePositionServer(newLat, newLon);
            }
          },
          (error) => {
            console.log('Erreur géolocalisation:', error.message);
          }
        );
      }, 30000); // 30 secondes
    }
  }

  zoomToClient(): void {
    if (this.map) {
      this.map.setView([this.clientLat, this.clientLon], 15);
    }
  }

  zoomToDeliverer(): void {
    if (this.map) {
      this.map.setView([this.livreurLat, this.livreurLon], 15);
    }
  }

  zoomToPharmacy(): void {
    if (this.map) {
      this.map.setView([this.pharmacieLat, this.pharmacieLon], 15);
    }
  }

  zoomFitAll(): void {
    if (this.map) {
      this.map.fitBounds([
        [this.pharmacieLat, this.pharmacieLon],
        [this.clientLat, this.clientLon],
        [this.livreurLat, this.livreurLon]
      ]);
    }
  }

  ngOnDestroy(): void {
    this.destroy$.next();
    this.destroy$.complete();
    if (this.gpsUpdateInterval) {
      clearInterval(this.gpsUpdateInterval);
    }
  }
}
