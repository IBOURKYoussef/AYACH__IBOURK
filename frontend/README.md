# ONLINE PHARMACY - FRONTEND ANGULAR

Interface web Angular pour le système de pharmacie en ligne basé sur une architecture microservices.

---

## 📋 TABLE DES MATIÈRES

1. [Prérequis](#prérequis)
2. [Installation](#installation)
3. [Démarrage](#démarrage)
4. [Architecture](#architecture)
5. [Configuration](#configuration)
6. [Intégration Backend](#intégration-backend)
7. [Fonctionnalités](#fonctionnalités)
8. [Développement](#développement)

---

## 🔧 PRÉREQUIS

### Frontend

- **Node.js** 16+ (recommandé: 18+)
- **npm** 8+ ou **yarn** 1.22+
- **Angular CLI** 15+ (optionnel mais recommandé)

### Backend (doit être démarré avant le frontend)

- **Java** 17+
- **Maven** 3.8+
- Tous les microservices en cours d'exécution (voir section Démarrage du Backend)

---

## 📦 INSTALLATION

### 1. Installer les dépendances

```bash
cd frontend
npm install
```

### 2. Installation globale d'Angular CLI (optionnel)

```bash
npm install -g @angular/cli@15
```

---

## 🚀 DÉMARRAGE

### Démarrage du Backend

**⚠️ ORDRE DE DÉMARRAGE IMPORTANT :**

1. **Eureka Server** (port 8761)

   ```bash
   cd eureka-server
   ./mvnw spring-boot:run
   ```

2. **Produit Service** (port 8081)

   ```bash
   cd produit-service
   ./mvnw spring-boot:run
   ```

3. **Commande Service** (port 8082)

   ```bash
   cd commande-service
   ./mvnw spring-boot:run
   ```

4. **Livraison Service** (port 8083)

   ```bash
   cd livraison-service
   ./mvnw spring-boot:run
   ```

5. **API Gateway** (port 8080)
   ```bash
   cd api-gateway
   ./mvnw spring-boot:run
   ```

**Vérification :**

- Eureka Dashboard : http://localhost:8761
- Tous les services doivent être enregistrés avant de démarrer le frontend

### Démarrage du Frontend

```bash
cd frontend
npm start
```

L'application s'ouvre automatiquement dans le navigateur à : **http://localhost:4200**

---

## 🏗️ ARCHITECTURE

### Structure du Projet

```
frontend/
├── src/
│   ├── app/
│   │   ├── components/          # Composants UI
│   │   │   ├── produit-list/
│   │   │   ├── commande-list/
│   │   │   └── livraison-list/
│   │   ├── models/              # Modèles TypeScript
│   │   │   ├── produit.model.ts
│   │   │   ├── commande.model.ts
│   │   │   └── livraison.model.ts
│   │   ├── services/            # Services HTTP
│   │   │   ├── api.service.ts
│   │   │   ├── produit.service.ts
│   │   │   ├── commande.service.ts
│   │   │   └── livraison.service.ts
│   │   ├── app.module.ts
│   │   ├── app-routing.module.ts
│   │   └── app.component.*
│   ├── environments/
│   │   └── environment.ts       # Configuration environnement
│   ├── index.html
│   ├── main.ts
│   ├── polyfills.ts
│   └── styles.css
├── proxy.conf.json              # Configuration proxy dev
├── angular.json
├── package.json
└── tsconfig.json
```

### Architecture Backend (Microservices)

```
┌─────────────────┐
│   Frontend      │  Port 4200
│   (Angular)     │
└────────┬────────┘
         │ /api/*
         ↓
┌─────────────────┐
│  API Gateway    │  Port 8080
└────────┬────────┘
         │
    ┌────┴────┬──────────┬───────────┐
    ↓         ↓          ↓           ↓
┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐
│Produit │ │Commande│ │Livraison│ │ Eureka │
│ :8081  │ │ :8082  │ │ :8083  │ │ :8761  │
└────────┘ └────────┘ └────────┘ └────────┘
```

---

## ⚙️ CONFIGURATION

### Proxy de Développement

Le fichier `proxy.conf.json` redirige les appels `/api/*` vers l'API Gateway :

```json
{
  "/api": {
    "target": "http://localhost:8080",
    "secure": false,
    "changeOrigin": true,
    "logLevel": "info"
  }
}
```

**Modifier le proxy si votre gateway est sur un autre hôte :**

```json
{
  "/api": {
    "target": "http://votre-serveur:8080",
    ...
  }
}
```

### Configuration de l'Environnement

Fichier : `src/environments/environment.ts`

```typescript
export const environment = {
  production: false,
  apiBase: "/api", // Préfixe pour tous les appels API
};
```

---

## 🔗 INTÉGRATION BACKEND

### Endpoints Disponibles

Le frontend consomme les routes suivantes via l'API Gateway :

#### 1. **Produit Service**

| Méthode | Route                                                 | Description             |
| ------- | ----------------------------------------------------- | ----------------------- |
| GET     | `/api/produits`                                       | Liste tous les produits |
| GET     | `/api/produits/{id}`                                  | Détails d'un produit    |
| GET     | `/api/produits/search/disponibles`                    | Produits disponibles    |
| GET     | `/api/produits/search/search?nom=xxx`                 | Recherche par nom       |
| GET     | `/api/produits/search/by-categorie?categorie=xxx`     | Filtre par catégorie    |
| GET     | `/api/custom/produits/{id}/verifier-stock?quantite=x` | Vérifier stock          |
| POST    | `/api/produits`                                       | Créer un produit        |
| PUT     | `/api/produits/{id}`                                  | Modifier un produit     |
| DELETE  | `/api/produits/{id}`                                  | Supprimer un produit    |

#### 2. **Commande Service**

| Méthode | Route                                   | Description                |
| ------- | --------------------------------------- | -------------------------- |
| GET     | `/api/commandes`                        | Liste toutes les commandes |
| GET     | `/api/commandes/{id}`                   | Détails d'une commande     |
| GET     | `/api/commandes/numero/{numero}`        | Recherche par numéro       |
| GET     | `/api/commandes/client/{email}`         | Commandes d'un client      |
| POST    | `/api/commandes`                        | Créer une commande         |
| PUT     | `/api/commandes/{id}/statut?statut=xxx` | Changer le statut          |

**Statuts de commande :**

- `EN_ATTENTE`
- `CONFIRMEE`
- `EN_PREPARATION`
- `EXPEDIEE`
- `LIVREE`
- `ANNULEE`

#### 3. **Livraison Service**

| Méthode | Route                                      | Description                 |
| ------- | ------------------------------------------ | --------------------------- |
| GET     | `/api/livraisons`                          | Liste toutes les livraisons |
| GET     | `/api/livraisons/{id}`                     | Détails d'une livraison     |
| GET     | `/api/livraisons/suivi/{numero}`           | Suivi par numéro            |
| GET     | `/api/livraisons/commande/{id}`            | Livraison d'une commande    |
| POST    | `/api/livraisons`                          | Créer une livraison         |
| PUT     | `/api/livraisons/{id}/statut?statut=xxx`   | Changer le statut           |
| PUT     | `/api/livraisons/{id}/livreur?livreur=xxx` | Assigner un livreur         |

**Statuts de livraison :**

- `EN_ATTENTE`
- `PREPAREE`
- `EN_TRANSIT`
- `EN_COURS_DE_LIVRAISON`
- `LIVREE`
- `ECHEC`
- `RETOURNEE`

### Exemple de Payload : Créer une Commande

```json
{
  "clientNom": "Mohammed Alami",
  "clientEmail": "m.alami@email.com",
  "clientTelephone": "+212-6-12-34-56-78",
  "adresseLivraison": "123 Rue Hassan II, Casablanca",
  "commentaire": "Livraison entre 14h-18h",
  "lignes": [
    {
      "produitId": 1,
      "quantite": 2
    },
    {
      "produitId": 2,
      "quantite": 1
    }
  ]
}
```

### Exemple de Payload : Créer une Livraison

```json
{
  "commandeId": 1,
  "numeroCommande": "CMD-A3B4C5D6",
  "adresse": "123 Rue Hassan II, Casablanca, Morocco",
  "commentaire": "Appeler avant livraison"
}
```

---

## ✨ FONCTIONNALITÉS

### Actuellement Implémentées

- ✅ **Gestion des Produits**
  - Affichage de la liste des produits
  - Détails produit (nom, description, prix, quantité)
- ✅ **Gestion des Commandes**
  - Liste des commandes
  - Affichage client, statut, montant total
- ✅ **Gestion des Livraisons**

  - Liste des livraisons
  - Affichage adresse, statut, commande liée

- ✅ **Navigation & Routing**

  - Menu de navigation
  - Routes modulaires

- ✅ **Services HTTP**
  - Service API centralisé
  - Services dédiés par entité
  - Gestion des erreurs HTTP

### À Venir (V2)

- 🔲 **Formulaires de Création/Édition**

  - Créer des produits
  - Passer des commandes
  - Créer des livraisons
  - Validation des formulaires (Reactive Forms)

- 🔲 **Pages de Détail**

  - Détail produit avec stock
  - Détail commande avec lignes
  - Suivi de livraison avec géolocalisation

- 🔲 **Recherche & Filtres**

  - Recherche de produits par nom/catégorie
  - Filtrage des commandes par statut/client
  - Filtrage des livraisons par statut

- 🔲 **UI/UX Améliorée**

  - Intégration Angular Material
  - Design responsive
  - Loading states & spinners
  - Toast notifications

- 🔲 **Authentification**

  - Login/Logout
  - JWT tokens
  - Guards pour routes protégées

- 🔲 **Dashboard**
  - Statistiques temps réel
  - Graphiques (commandes, livraisons)
  - KPIs

---

## 👨‍💻 DÉVELOPPEMENT

### Commandes Utiles

```bash
# Démarrer le serveur de développement
npm start

# Build de production
npm run build

# Lancer les tests
npm test

# Linter
npm run lint
```

### Scripts Disponibles

Dans `package.json` :

```json
{
  "scripts": {
    "ng": "ng",
    "start": "ng serve --open --proxy-config proxy.conf.json",
    "build": "ng build --prod",
    "test": "ng test"
  }
}
```

### Ajouter de Nouveaux Composants

```bash
ng generate component components/mon-composant
ng generate service services/mon-service
ng generate model models/mon-model
```

### Tests avec le Backend

1. **Vérifier que tous les services backend sont démarrés**

   - Eureka : http://localhost:8761
   - Gateway : http://localhost:8080

2. **Tester un endpoint manuellement**

   ```bash
   curl http://localhost:8080/api/produits
   ```

3. **Consulter les bases H2**
   - Produits : http://localhost:8081/h2-console (jdbc:h2:mem:produitdb)
   - Commandes : http://localhost:8082/h2-console (jdbc:h2:mem:commandedb)
   - Livraisons : http://localhost:8083/h2-console (jdbc:h2:mem:livraisondb)
   - Username: `sa`, Password: _(vide)_

---

## 🔍 WORKFLOW COMPLET

### Scénario : Commander et Livrer des Médicaments

#### 1. Consulter les Produits Disponibles

- Frontend : Aller sur `/produits`
- API : `GET /api/produits/search/disponibles`

#### 2. Vérifier le Stock

- API : `GET /api/custom/produits/1/verifier-stock?quantite=2`

#### 3. Créer une Commande

- Frontend : Formulaire de commande (à implémenter)
- API : `POST /api/commandes`
- Réponse : `{ "numeroCommande": "CMD-XXX", ... }`

#### 4. Confirmer la Commande

- API : `PUT /api/commandes/1/statut?statut=CONFIRMEE`

#### 5. Créer la Livraison

- API : `POST /api/livraisons`
- Le service calcule automatiquement :
  - Géolocalisation (latitude/longitude)
  - Frais de livraison
  - Date de livraison prévue

#### 6. Assigner un Livreur

- API : `PUT /api/livraisons/1/livreur?livreur=Ahmed`

#### 7. Suivre la Livraison

- Frontend : Page de suivi
- API : `GET /api/livraisons/suivi/LIV-XXX`

---

## 🛠️ DÉPANNAGE

### Le Frontend ne se Lance Pas

```bash
# Nettoyer et réinstaller
rm -rf node_modules package-lock.json
npm install
npm start
```

### Erreur CORS

- ✅ Le proxy dev résout le problème en développement
- ⚠️ En production, configurer CORS dans l'API Gateway

### Les Données ne s'Affichent Pas

1. Vérifier que l'API Gateway est accessible :

   ```bash
   curl http://localhost:8080/api/produits
   ```

2. Ouvrir la console développeur (F12) et vérifier les erreurs réseau

3. Vérifier que les services sont enregistrés dans Eureka :
   http://localhost:8761

### Proxy ne Fonctionne Pas

- Redémarrer le serveur Angular après modification de `proxy.conf.json`
- Vérifier les logs dans le terminal

---

## 📚 RESSOURCES

### Documentation

- [Angular](https://angular.io/docs)
- [TypeScript](https://www.typescriptlang.org/docs/)
- [RxJS](https://rxjs.dev/)

### Backend

- [Spring Boot](https://spring.io/projects/spring-boot)
- [Spring Cloud Netflix](https://spring.io/projects/spring-cloud-netflix)
- [Spring Data REST](https://spring.io/projects/spring-data-rest)

---

## 📝 NOTES

### Technologies Utilisées

**Frontend :**

- Angular 15
- TypeScript 4.8
- RxJS 7.5
- Angular Router
- HttpClient

**Backend :**

- Spring Boot 3.x
- Spring Cloud (Eureka, Gateway)
- Spring Data REST
- OpenFeign
- WebClient
- H2 Database

### Améliorations Futures (V2)

- **Sécurité** : JWT, Spring Security, OAuth2
- **Base de données** : PostgreSQL/MySQL, Flyway
- **Monitoring** : Actuator, Prometheus, Grafana
- **Resilience** : Circuit Breaker (Resilience4j)
- **Documentation** : Swagger/OpenAPI
- **Tests** : Tests unitaires, tests d'intégration, tests E2E

---

## 👥 CONTRIBUTION

Pour contribuer au projet :

1. Créer une branche : `git checkout -b feature/ma-fonctionnalite`
2. Commiter les changements : `git commit -m "Ajout fonctionnalité X"`
3. Pousser la branche : `git push origin feature/ma-fonctionnalite`
4. Créer une Pull Request

---

**Version :** 1.0  
**Date :** Novembre 2025  
**Auteur :** EMSI - Architecture des Composants d'Entreprise
