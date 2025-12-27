# Guide d'intégration - Fonctionnalité Livreur

## 📋 Résumé des changements apportés

### 1. **Backend - Corrections des bugs (Déjà faites)**

#### user-service
- ✅ Ajout du rôle `LIVREUR` dans l'énumération `Role.java`
- ✅ Création de l'entité `Livreur.java` pour stocker les infos spécifiques aux livreurs
- ✅ Création du repository `LivreurRepository.java`
- ✅ Création du service `LivreurService.java` pour la gestion des livreurs
- ✅ Création du contrôleur `LivreurController.java` avec les endpoints:
  - `POST /api/livreurs/register` - Enregistrer un livreur (ADMIN)
  - `GET /api/livreurs/user/{userId}` - Récupérer le profil livreur
  - `PUT /api/livreurs/{id}/position` - Mettre à jour la position GPS
  - `PUT /api/livreurs/{id}/statut` - Changer le statut
  - `GET /api/livreurs/check/{userId}` - Vérifier si l'utilisateur est livreur

#### livraison-service
- ✅ Correction du `GeolocationService.java` avec logging SLF4J et validation null-safe
- ✅ Correction du `LivraisonService.java` avec gestion des erreurs robuste
- ✅ Ajout de méthodes dans `LivraisonRepository.java`:
  - `findByLivreur(String livreur)` - Trouver les livraisons par livreur
  - `findByLivreurAndStatut()` - Filtrer par livreur et statut

- ✅ Création du `LivreurLivraisonController.java` avec les endpoints:
  - `GET /api/livraisons-livreur/mes-livraisons` - Toutes les livraisons du livreur
  - `GET /api/livraisons-livreur/en-cours` - Livraisons en cours
  - `GET /api/livraisons-livreur/{id}` - Détails d'une livraison
  - `PUT /api/livraisons-livreur/{id}/statut` - Changer le statut
  - `PUT /api/livraisons-livreur/{id}/demarrer` - Démarrer une livraison
  - `PUT /api/livraisons-livreur/{id}/terminer` - Terminer une livraison
  - `PUT /api/livraisons-livreur/{id}/echec` - Marquer comme échouée

- ✅ Création du `ItineraireService.java` pour construire les itinéraires
- ✅ Création du `ItineraireController.java` avec les endpoints:
  - `GET /api/itineraires/{id}` - Obtenir l'itinéraire complet
  - `GET /api/itineraires/map/{id}` - Données pour afficher la carte
  - `GET /api/itineraires/pharmacie` - Coordonnées de la pharmacie

- ✅ Création du DTO `ItineraireResponseDTO.java` pour la réponse d'itinéraire

### 2. **Frontend - Composants et services (Déjà faits)**

#### Services Angular
- ✅ `livreur.service.ts` - Service pour la gestion des livreurs
- ✅ `livraison-livreur.service.ts` - Service pour les livraisons du livreur

#### Modèles TypeScript
- ✅ `livraison.model.ts` - Interfaces Livraison et Itineraire

#### Composants
- ✅ `livreur-dashboard` - Tableau de bord du livreur avec:
  - Liste des livraisons en cours
  - Liste de toutes les livraisons assignées
  - Gestion du statut du livreur
  - Actions (démarrer, terminer, marquer échec, voir sur carte)
  - Suivi GPS automatique (mise à jour toutes les 30s)

- ✅ `livreur-map` - Composant de carte avec:
  - Affichage OpenStreetMap (gratuit, pas de clé API requise)
  - Marqueurs pour: pharmacie, client, livreur
  - Trajet entre pharmacie et client
  - Distance et durée estimée
  - Détails de la livraison

---

## 🔧 Étapes d'intégration restantes

### 1. **Ajouter Leaflet au frontend**

```bash
cd frontend
npm install leaflet
npm install --save-dev @types/leaflet
```

### 2. **Mettre à jour les fichiers de configuration Angular**

#### `frontend/angular.json`
Ajouter les CSS et JS de Leaflet dans `assets`:

```json
"styles": [
  "src/styles.css",
  "node_modules/leaflet/dist/leaflet.css"
],
"scripts": [
  "node_modules/leaflet/dist/leaflet.js"
]
```

### 3. **Mettre à jour le module principal Angular**

#### `frontend/src/app/app.module.ts`
```typescript
import { FormsModule } from '@angular/forms';
import { CommonModule } from '@angular/common';
import { HttpClientModule } from '@angular/common/http';

// Importer les nouveaux composants
import { LivreurDashboardComponent } from './components/livreur-dashboard/livreur-dashboard.component';
import { LivreurMapComponent } from './components/livreur-map/livreur-map.component';

@NgModule({
  declarations: [
    // ... autres composants
    LivreurDashboardComponent,
    LivreurMapComponent
  ],
  imports: [
    CommonModule,
    FormsModule,
    HttpClientModule,
    // ...
  ]
})
export class AppModule { }
```

### 4. **Ajouter les routes Angular**

#### `frontend/src/app/app-routing.module.ts`
```typescript
const routes: Routes = [
  // ... autres routes
  {
    path: 'livreur',
    component: LivreurDashboardComponent,
    canActivate: [AuthGuard] // À adapter selon ton système d'auth
  },
  {
    path: 'livreur/map/:id',
    component: LivreurMapComponent,
    canActivate: [AuthGuard]
  },
  // ...
];
```

### 5. **Ajouter un lien dans la navigation**

#### `frontend/src/app/components/navbar/navbar.component.html`
```html
<!-- Dans le menu, après les autres options -->
<ng-container *ngIf="userRole === 'LIVREUR'">
  <a routerLink="/livreur" routerLinkActive="active">
    🚚 Mes Livraisons
  </a>
</ng-container>
```

### 6. **Mettre à jour le service d'authentification**

#### `frontend/src/app/services/auth.service.ts`
Assurer que `getCurrentUser()` retourne l'ID et le rôle de l'utilisateur:

```typescript
getCurrentUser(): any {
  const token = localStorage.getItem('token');
  if (token) {
    // Décoder le JWT ou utiliser les données stockées
    return JSON.parse(localStorage.getItem('user') || '{}');
  }
  return null;
}
```

### 7. **Configurer l'API Gateway**

Vérifier que l'API Gateway route correctement vers le service utilisateur (port 8084):

#### `api-gateway/src/main/resources/application.yml`
```yaml
routes:
  - id: user-service
    uri: lb://USER-SERVICE
    predicates:
      - Path=/api/auth/**,/api/livreurs/**
```

Vérifier aussi la route pour livraison:
```yaml
  - id: livraison-service
    uri: lb://LIVRAISON-SERVICE
    predicates:
      - Path=/api/livraisons/**,/api/itineraires/**
```

### 8. **Configurer les noms de services**

Vérifier que le `USER-SERVICE` est bien en majuscules:

#### `user-service/src/main/resources/application.properties`
```properties
spring.application.name=USER-SERVICE
```

---

## 🚀 Test des fonctionnalités

### 1. **Enregistrer un livreur (via Postman ou cURL)**

```bash
curl -X POST http://localhost:8080/api/livreurs/register \
  -H "Content-Type: application/json" \
  -d '{
    "prenom": "Jean",
    "nom": "Martin",
    "email": "jean.martin@delivery.fr",
    "password": "password123",
    "telephone": "0612345678",
    "vehicule": "Moto",
    "numeroImmatriculation": "AB-123-CD"
  }'
```

### 2. **Se connecter avec le compte livreur**

L'authentification reste identique:
```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "jean.martin@delivery.fr",
    "password": "password123"
  }'
```

Copier le token retourné.

### 3. **Accéder au tableau de bord du livreur**

- URL: `http://localhost:4200/livreur`
- Le composant charge automatiquement les livraisons assignées

### 4. **Cliquer sur "Voir sur la carte"**

- Affiche la carte OpenStreetMap avec:
  - 📍 Marqueur vert pour la pharmacie
  - 📍 Marqueur rouge pour le client
  - 📍 Marqueur bleu pour la position du livreur
  - Trajet pointillé entre pharmacie et client

### 5. **Mettre à jour le statut**

- Utiliser le sélecteur "Statut" dans le tableau de bord
- Les changements sont sauvegardés en temps réel

---

## 📱 API Gratuite pour les cartes

### OpenStreetMap (Leaflet)
- **URL**: https://tile.openstreetmap.org/
- **Pas de clé API requise**
- **Attribution requise**: © OpenStreetMap contributors
- **Limitations**: Aucune (acceptable pour usage personnel et commercial modéré)

### Nominatim (Géolocalisation)
- **URL**: https://nominatim.openstreetmap.org/
- **Déjà utilisée dans `GeolocationService.java`**
- **Pas de clé API requise**
- **Politique**: 1 requête par seconde maximum

### OSRM (Routage optionnel futur)
- **URL**: https://router.project-osrm.org/
- **Pas de clé API requise**
- **Utilité**: Obtenir le meilleur trajet routier (à implémenter)

---

## 🔐 Points de sécurité

### Authentification
- ✅ JWT basé sur email/password
- ✅ Rôle LIVREUR inclus dans le user
- ⚠️ À faire: Ajouter le rôle aux claims JWT pour une meilleure vérification côté client

### Autorisation
- ⚠️ À faire: Ajouter `@PreAuthorize("hasRole('LIVREUR')")` sur les endpoints livreur-only
- ⚠️ À faire: Ajouter `@PreAuthorize("hasRole('ADMIN')")` sur l'enregistrement de livreur

### Données GPS
- ✅ Les positions ne sont stockées en base que si nécessaire
- ⚠️ À faire: Implémenter un historique des positions pour l'audit

---

## 📝 Notes importantes

1. **Position GPS**: Activée via `navigator.geolocation` avec permission utilisateur
2. **Carte**: Utilise OpenStreetMap (gratuit, aucune clé API requise)
3. **Mise à jour position**: Toutes les 30 secondes (configurable)
4. **Support hors ligne**: La map Leaflet fonctionne offline si les tuiles sont en cache

---

## ✅ Checklist d'intégration

- [ ] Installer Leaflet (`npm install leaflet @types/leaflet`)
- [ ] Ajouter les CSS/JS Leaflet dans `angular.json`
- [ ] Importer les nouveaux composants dans `app.module.ts`
- [ ] Ajouter les routes dans `app-routing.module.ts`
- [ ] Mettre à jour la navbar avec le lien livreur
- [ ] Vérifier que `USER-SERVICE` est en majuscules
- [ ] Vérifier la configuration API Gateway
- [ ] Tester l'enregistrement d'un livreur
- [ ] Tester le tableau de bord
- [ ] Tester la carte avec Leaflet
- [ ] Vérifier le suivi GPS
- [ ] Tester le changement de statut de livraison

---

## 🐛 Troubleshooting

### Erreur: "Cannot read property 'getLatitude' of undefined"
**Cause**: La géolocalisation a échoué
**Solution**: Vérifier les logs de `GeolocationService`, la coordonnée par défaut sera utilisée

### Carte non affichée
**Cause**: Leaflet non chargé ou élément #map absent
**Solution**: Vérifier que `angular.json` inclut les CSS/JS Leaflet

### GPS non fonctionne
**Cause**: Permission utilisateur manquante ou HTTPS requis
**Solution**: Accepter la permission de géolocalisation dans le navigateur (nécessite HTTPS en production)

### Erreur 404 sur les endpoints livreur
**Cause**: Services non démarrés ou routes gateway mal configurées
**Solution**: Vérifier que USER-SERVICE et LIVRAISON-SERVICE sont enregistrés dans Eureka

---

**Auteur**: Assistant IA
**Date**: 2025-12-14
**Version**: 1.0

