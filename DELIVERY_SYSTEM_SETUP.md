# Système de Livraison - Configuration et Intégration Complète

## 📋 Vue d'ensemble

Le système de livraison a été complètement implémenté avec:
- **Frontend**: Composants livreur avec carte Leaflet, GPS en temps réel
- **Backend**: Services d'itinéraire avec calcul de distance et géolocalisation
- **API Gratuite**: OpenStreetMap (Leaflet), Nominatim (géocodage)

---

## 🎯 Architecture

### Frontend (Angular)

#### 1. Composant `livreur-map`
**Fichier**: `frontend/src/app/components/livreur-map/`

**Fonctionnalités**:
- Affichage d'une carte Leaflet avec OpenStreetMap
- 3 marqueurs: Pharmacie (vert 🏥), Client (rouge 📦), Livreur (bleu 📍)
- Trajet pointillé entre pharmacie et client
- Calcul de distance (formule Haversine)
- Estimation de durée (basée sur vitesse moyenne 30 km/h)
- GPS en temps réel (mise à jour toutes les 30 secondes)
- Boutons de zoom pour chaque localisation

**Modèle de données**: `Livraison`
```typescript
interface Livraison {
  id: number;
  commandeId: number;
  nomClient: string;
  adresseLivraison: string;
  statut: string; // EN_ATTENTE, EN_COURS, LIVREE, ECHOUEE
  latitudeLivraison: number;
  longitudeLivraison: number;
  dateCreation: Date;
}
```

**Dépendances**:
- Leaflet (déjà configuré dans `angular.json`)
- RxJS pour gestion asynchrone
- LivraisonService pour API

#### 2. Composant `livreur-dashboard`
**Fichier**: `frontend/src/app/components/livreur-dashboard/`

**Fonctionnalités**:
- Liste des livraisons avec filtrage par statut
- Détails de chaque livraison
- Actions: Commencer, Compléter, Échouer
- Sélecteur de statut livreur (DISPONIBLE/OCCUPE)
- Affichage GPS en temps réel
- Rafraîchissement automatique (30 secondes)
- Navigation vers la vue carte

**Layout**:
```
┌─────────────────────────────────────────┐
│  En-tête: Statut Livreur, Rafraîchir   │
├──────────────────────┬──────────────────┤
│  Filtres + Liste     │  Détails + Actions│
│  Livraisons          │  Voir sur la carte │
├──────────────────────┴──────────────────┤
│  Position GPS: XX.XXXX, YY.YYYY         │
└─────────────────────────────────────────┘
```

### Backend (Spring Boot)

#### 1. Service `ItineraireService`
**Fichier**: `livraison-service/src/main/java/.../ItineraireService.java`

**Méthodes**:
```java
// Construire itinéraire complet
public ItineraireResponseDTO construireItineraire(
    Livraison livraison,
    String livreurNom,
    Double livreurLatitude,
    Double livreurLongitude)

// Obtenir données minimales pour la carte
public ItineraireResponseDTO obtenirDonneesMap(Livraison livraison)
```

**Utilise**:
- `GeolocationService.calculerDistance()` - Formule Haversine
- Coordonnées pharmacie: 33.5731, -7.5898 (Casablanca)

#### 2. Service `GeolocationService`
**Fichier**: `livraison-service/src/main/java/.../GeolocationService.java`

**Méthodes**:
```java
// Géolocaliser une adresse (Nominatim - gratuit, pas de clé)
public GeolocationDTO getCoordinates(String adresse)

// Calculer distance entre 2 points (Haversine)
public Double calculerDistance(Double lat1, Double lon1, Double lat2, Double lon2)

// Calculer frais de livraison
public Double calculerFraisLivraison(Double distance)
```

#### 3. Contrôleur `ItineraireController`
**Endpoint**: `/api/itineraires`

```
GET /api/itineraires/{livraisonId}?livreurNom={nom}&livreurLat={lat}&livreurLon={lon}
├─ @PreAuthorize("hasAnyRole('LIVREUR', 'PHARMACIST', 'ADMIN')")
├─ Retourne: ItineraireResponseDTO complet
└─ Includes: pharmacie, client, distance, durée, position livreur

GET /api/itineraires/map/{livraisonId}
├─ @PreAuthorize("hasAnyRole('LIVREUR', 'PHARMACIST', 'ADMIN')")
├─ Retourne: ItineraireResponseDTO minimales
└─ Includes: coordonnées uniquement

GET /api/itineraires/pharmacie
├─ PUBLIC (pas de sécurité)
├─ Retourne: Coordonnées de la pharmacie
└─ Format: {latitude, longitude, adresse, nom}
```

---

## 🚀 Configuration du Système

### Leaflet - Configuration Angular

**Déjà configuré dans** `frontend/angular.json`:
```json
{
  "styles": ["src/styles.css", "node_modules/leaflet/dist/leaflet.css"],
  "scripts": ["node_modules/leaflet/dist/leaflet.js"]
}
```

**Installation (si nécessaire)**:
```bash
cd frontend
npm install leaflet
npm install --save-dev @types/leaflet
```

### OpenStreetMap - Tiles

**Fournisseur gratuit**: OSM (OpenStreetMap) Mapnik
```typescript
L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
  attribution: '© OpenStreetMap contributors',
  maxZoom: 19,
  minZoom: 2
}).addTo(map);
```

### Nominatim - Géocodage Inverse

**API gratuite, sans clé requise**:
- Endpoint: `https://nominatim.openstreetmap.org/search?q={adresse}&format=json`
- Limite: 1 requête/seconde
- Utilisé dans: `GeolocationService.getCoordinates()`

**WebClient configuration** (déjà implémentée):
```java
@Bean(name = "geocodingWebClient")
public WebClient geocodingWebClient() {
    return WebClient.create("https://nominatim.openstreetmap.org");
}
```

### OSRM (Optionnel) - Routing

**API gratuite pour itinéraires réels**:
- Endpoint: `https://router.project-osrm.org/route/v1/driving/{lon1},{lat1};{lon2},{lat2}`
- Retourne: itinéraire géométrique exact
- **Non implémenté** - utilise simple ligne droite pour l'instant

**À implémenter plus tard** (bonus):
```java
public RouteData obtenirRouteOSRM(Double lat1, Double lon1, Double lat2, Double lon2) {
    // Appel OSRM pour obtenir trajet exact
    // Retourne: liste de coordonnées, distance réelle, durée réelle
}
```

---

## 📱 Intégration Frontend

### Service Angular `LivraisonService`

**Fichier**: `frontend/src/app/services/livraison.service.ts`

**Méthodes existantes**:
```typescript
getAll(): Observable<Livraison[]>
getById(id: number): Observable<Livraison>
getByCommandeId(commandeId: number): Observable<Livraison>
create(livraison: Livraison): Observable<Livraison>
updateStatut(id: number, statut: string): Observable<any>
```

**À ajouter** (optionnel):
```typescript
// GPS tracking
updatePosition(id: number, lat: number, lon: number): Observable<any>

// Itinerary data
getItinerary(livraisonId: number): Observable<ItineraireResponseDTO>

// WebSocket pour temps réel (bonus)
trackDelivery(id: number): Observable<DeliveryUpdate>
```

### Routing Angular

**Fichier**: `frontend/src/app/app-routing.module.ts`

**Ajouter ces routes**:
```typescript
{
  path: 'livreur',
  canActivate: [RoleGuard],
  data: { roles: ['LIVREUR'] },
  children: [
    {
      path: 'dashboard',
      component: LivreurDashboardComponent
    },
    {
      path: 'map/:id',
      component: LivreurMapComponent
    }
  ]
}
```

**Navigation depuis dashboard**:
```typescript
// Dans LivreurDashboardComponent
viewOnMap(livraison: Livraison): void {
  this.router.navigate(['/livreur/map', livraison.id]);
}
```

---

## 🔐 Sécurité JWT

**Implémentation existante**:
- Token JWT 24h
- Rôles: USER, LIVREUR, PHARMACIST, ADMIN
- @PreAuthorize sur chaque endpoint
- @CrossOrigin pour localhost:4200, 8080

**Endpoints livreur sécurisés**:
```
✅ GET /api/itineraires/{id} - LIVREUR, PHARMACIST, ADMIN
✅ GET /api/itineraires/map/{id} - LIVREUR, PHARMACIST, ADMIN
✅ GET /api/livraisons - Tous (filtré par JWT)
✅ PUT /api/livraisons/{id}/statut - LIVREUR, PHARMACIST, ADMIN
```

---

## 🧪 Tests Manuels

### 1. Démarrer les services

```bash
# Terminal 1 - Eureka
cd eureka-server
./mvnw spring-boot:run

# Terminal 2 - User Service
cd user-service
./mvnw spring-boot:run

# Terminal 3 - Livraison Service
cd livraison-service
./mvnw spring-boot:run

# Terminal 4 - API Gateway
cd api-gateway
./mvnw spring-boot:run

# Terminal 5 - Frontend
cd frontend
npm install
ng serve
```

### 2. Authentication

```bash
# 1. Enregistrer un livreur
POST http://localhost:8081/api/auth/register
Content-Type: application/json
{
  "email": "livreur@test.com",
  "password": "Test123!",
  "nom": "Jean Dupont",
  "role": "LIVREUR"
}

# Réponse:
{
  "token": "eyJhbGc...",
  "role": "LIVREUR",
  "userId": 1
}
```

### 3. Créer une livraison

```bash
POST http://localhost:8081/api/livraisons
Authorization: Bearer {token}
Content-Type: application/json
{
  "commandeId": 1,
  "adresse": "123 Rue de la Paix, Casablanca",
  "nomClient": "Ahmed Ben Ahmed"
}

# Réponse:
{
  "id": 1,
  "commandeId": 1,
  "adresseLivraison": "123 Rue de la Paix, Casablanca",
  "statut": "EN_ATTENTE",
  "latitudeLivraison": 33.5790,
  "longitudeLivraison": -7.5900,
  "distance": 1.2
}
```

### 4. Accéder au dashboard

```
http://localhost:4200/livreur/dashboard
```

**Vérifications**:
- ✅ Liste des livraisons s'affiche
- ✅ Filtre par statut fonctionne
- ✅ Position GPS affichée
- ✅ Rafraîchissement automatique toutes les 30s

### 5. Afficher la carte

```
http://localhost:4200/livreur/map/1
```

**Vérifications**:
- ✅ Carte Leaflet charge avec OpenStreetMap
- ✅ 3 marqueurs affichés (pharmacie, client, livreur)
- ✅ Distance et durée calculées
- ✅ Boutons de zoom fonctionnent
- ✅ GPS se met à jour toutes les 30s

### 6. Changer le statut

```bash
# Dans le dashboard, cliquer sur "Commencer la livraison"
PUT http://localhost:8081/api/livraisons/{id}/statut?statut=EN_COURS
Authorization: Bearer {token}

# Vérifier que le statut change en temps réel
```

---

## 📊 Flux de Données

```
┌──────────────────────────────────────────────────────────────────┐
│                    SYSTÈME DE LIVRAISON                          │
├──────────────────────────────────────────────────────────────────┤
│                                                                  │
│  FRONTEND (Angular)                  BACKEND (Spring Boot)      │
│  ┌──────────────────────┐            ┌──────────────────────┐  │
│  │ LivreurDashboard     │            │ LivraisonController  │  │
│  │ - Liste livraisons   │◄──────────►│ GET /api/livraisons  │  │
│  │ - Filtres            │            │ PUT /api/.../statut  │  │
│  │ - Actions            │            └──────────────────────┘  │
│  └──────────────────────┘                                       │
│           │                                                     │
│           ▼                                                     │
│  ┌──────────────────────┐            ┌──────────────────────┐  │
│  │ LivreurMap           │            │ ItineraireController │  │
│  │ - Carte Leaflet      │◄──────────►│ GET /api/itineraires │  │
│  │ - Marqueurs 3D       │            │ GET /api/.../map     │  │
│  │ - Trajet             │            └──────────────────────┘  │
│  │ - GPS tracking       │                     │                │
│  └──────────────────────┘                     ▼                │
│           │                          ┌──────────────────────┐  │
│           └─────────────────────────►│ ItineraireService    │  │
│                                      │ + GeolocationService │  │
│                                      └──────────────────────┘  │
│                                               │                │
│                                               ▼                │
│                                      ┌──────────────────────┐  │
│                                      │   APIs Externes      │  │
│                                      │ - OpenStreetMap      │  │
│                                      │ - Nominatim          │  │
│                                      │ - OSRM (optionnel)   │  │
│                                      └──────────────────────┘  │
│                                                                  │
└──────────────────────────────────────────────────────────────────┘
```

---

## 🎯 Points Clés du Système

### Calcul de Distance
- **Formule**: Haversine (formule sphérique)
- **Précision**: ±0.5% pour distances < 1000km
- **Implémentation**: `GeolocationService.calculerDistance()`

### Estimation de Durée
- **Vitesse moyenne**: 40 km/h (configurable)
- **Formule**: `(distance / vitesse) * 60` (en minutes)
- **Frontend**: 30 km/h pour affichage

### GPS Tracking
- **Intervalle**: 30 secondes
- **Technologie**: `navigator.geolocation.getCurrentPosition()`
- **Précision**: Dépend du device

### Statuts de Livraison
```
EN_ATTENTE  ➜  EN_COURS  ➜  LIVREE
                           ➜  ECHOUEE
```

---

## 🔧 Déploiement

### Préparation

1. **Backend**: Tous les services Spring Boot compilent ✅
2. **Frontend**: Angular construit sans erreur
3. **Sécurité**: JWT et CORS configurés

### Docker (Optionnel)

```dockerfile
# livraison-service
FROM openjdk:17-jdk-slim
COPY target/livraison-service-0.0.1-SNAPSHOT.jar app.jar
ENTRYPOINT ["java", "-jar", "app.jar"]
```

### Environment Variables

```bash
# livraison-service
NOMINATIM_API_URL=https://nominatim.openstreetmap.org
JWT_SECRET=your-secret-key
SERVER_PORT=8083
```

---

## 📝 TODO / Futures Améliorations

- [ ] Intégrer OSRM pour itinéraires réels
- [ ] WebSocket pour GPS temps réel
- [ ] Notifications push (livreur a livré)
- [ ] Photos de livraison
- [ ] Signature électronique client
- [ ] Historique des livraisons
- [ ] Statistiques par livreur
- [ ] Planification d'itinéraires optimisés
- [ ] Support hors ligne
- [ ] Mode sombre dans dashboard

---

## 📞 Support

**Problèmes courants**:

1. **Carte n'affiche pas**
   - Vérifier Leaflet CSS/JS dans `angular.json`
   - Console: vérifier erreur réseau OpenStreetMap

2. **GPS ne fonctionne pas**
   - Vérifier permission du navigateur
   - Tester sur `https://` (géolocalisation sécurisée)

3. **Distance incorrecte**
   - Vérifier coordonnées dans base de données
   - Vérifier appel Nominatim

4. **Authentification échoue**
   - Vérifier token JWT valide
   - Vérifier rôle LIVREUR assigné
   - Vérifier token non expiré (24h)

---

**Dernière mise à jour**: 2024
**Statut**: Déploiement prêt ✅
