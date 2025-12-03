# ONLINE PHARMACY - STRUCTURE DU PROJET

## 📁 Vue d'Ensemble

```
online-pharmacy/
│
├── 📚 Documentation
│   ├── GETTING_STARTED.md          # Guide de démarrage complet
│   ├── PROJECT_STRUCTURE.md        # Ce fichier
│   └── HELP.md                     # Documentation Maven
│
├── 🔍 Service Discovery
│   └── eureka-server/              # Port 8761
│       ├── src/
│       ├── pom.xml
│       └── application.properties
│
├── 🚪 API Gateway
│   └── api-gateway/                # Port 8080
│       ├── src/
│       │   ├── main/
│       │   │   ├── java/.../gateway/
│       │   │   │   ├── ApiGatewayApplication.java
│       │   │   │   └── config/
│       │   │   └── resources/
│       │   │       └── application.yml
│       │   └── test/
│       ├── pom.xml
│       └── target/
│
├── 🛍️ Microservices
│   ├── produit-service/           # Port 8081
│   │   ├── src/
│   │   │   ├── main/
│   │   │   │   ├── java/.../produit/
│   │   │   │   │   ├── config/
│   │   │   │   │   ├── controller/
│   │   │   │   │   ├── entity/
│   │   │   │   │   └── repository/
│   │   │   │   └── resources/
│   │   │   │       └── application.properties
│   │   │   └── test/
│   │   └── pom.xml
│   │
│   ├── commande-service/          # Port 8082
│   │   ├── src/
│   │   │   ├── main/
│   │   │   │   ├── java/.../commande/
│   │   │   │   │   ├── client/          # FeignClient
│   │   │   │   │   ├── controller/
│   │   │   │   │   ├── dto/
│   │   │   │   │   ├── entity/
│   │   │   │   │   ├── repository/
│   │   │   │   │   └── service/
│   │   │   │   └── resources/
│   │   │   │       └── application.properties
│   │   │   └── test/
│   │   └── pom.xml
│   │
│   └── livraison-service/         # Port 8083
│       ├── src/
│       │   ├── main/
│       │   │   ├── java/.../livraison/
│       │   │   │   ├── config/          # WebClient
│       │   │   │   ├── controller/
│       │   │   │   ├── dto/
│       │   │   │   ├── entity/
│       │   │   │   ├── repository/
│       │   │   │   └── service/
│       │   │   └── resources/
│       │   │       └── application.properties
│       │   └── test/
│       └── pom.xml
│
└── 🎨 Frontend
    └── frontend/                   # Port 4200
        ├── 📄 Configuration
        │   ├── package.json
        │   ├── angular.json
        │   ├── tsconfig.json
        │   ├── tsconfig.app.json
        │   ├── proxy.conf.json
        │   └── README.md
        │
        └── src/
            ├── index.html
            ├── main.ts
            ├── polyfills.ts
            ├── styles.css
            │
            ├── environments/
            │   └── environment.ts
            │
            └── app/
                ├── 🏠 Core
                │   ├── app.module.ts
                │   ├── app-routing.module.ts
                │   ├── app.component.ts
                │   └── app.component.html
                │
                ├── 📦 Models
                │   ├── produit.model.ts
                │   ├── commande.model.ts
                │   └── livraison.model.ts
                │
                ├── 🔧 Services
                │   ├── api.service.ts
                │   ├── produit.service.ts
                │   ├── commande.service.ts
                │   └── livraison.service.ts
                │
                └── 🖼️ Components
                    ├── produit-list/
                    │   ├── produit-list.component.ts
                    │   └── produit-list.component.html
                    ├── commande-list/
                    │   ├── commande-list.component.ts
                    │   └── commande-list.component.html
                    └── livraison-list/
                        ├── livraison-list.component.ts
                        └── livraison-list.component.html
```

---

## 🔄 Flux de Communication

```
┌───────────────────────────────────────────────────────────┐
│                      UTILISATEUR                          │
└──────────────────────────┬────────────────────────────────┘
                           │ http://localhost:4200
                           ↓
┌───────────────────────────────────────────────────────────┐
│              FRONTEND (Angular - Port 4200)               │
│  ┌─────────────────────────────────────────────────────┐  │
│  │  Components → Services → HttpClient                 │  │
│  └─────────────────────────────────────────────────────┘  │
└──────────────────────────┬────────────────────────────────┘
                           │ Proxy /api/* → localhost:8080
                           ↓
┌───────────────────────────────────────────────────────────┐
│           API GATEWAY (Spring Cloud - Port 8080)          │
│  ┌─────────────────────────────────────────────────────┐  │
│  │  Routing + Load Balancing + CORS                    │  │
│  └─────────────────────────────────────────────────────┘  │
└─────┬──────────────────┬────────────────┬─────────────────┘
      │                  │                │
      │ Eureka Discovery │                │
      ↓                  ↓                ↓
┌──────────┐      ┌──────────┐    ┌──────────┐
│ Produit  │      │ Commande │    │Livraison │
│ Service  │◄─────┤ Service  │◄───┤ Service  │
│  :8081   │Feign │  :8082   │Web │  :8083   │
└────┬─────┘Client└────┬─────┘Clnt└────┬─────┘
     │                 │                │
     ↓                 ↓                ↓
┌─────────┐      ┌──────────┐    ┌──────────┐
│H2 :prod │      │H2:commnd │    │H2:livrsn │
└─────────┘      └──────────┘    └──────────┘
```

---

## 🎯 Points d'Entrée

### Frontend
- **URL principale** : http://localhost:4200
- **Routes** :
  - `/produits` → Liste des produits
  - `/commandes` → Liste des commandes
  - `/livraisons` → Liste des livraisons

### Backend
- **Eureka Dashboard** : http://localhost:8761
- **API Gateway** : http://localhost:8080/api/*
- **H2 Consoles** :
  - Produits : http://localhost:8081/h2-console
  - Commandes : http://localhost:8082/h2-console
  - Livraisons : http://localhost:8083/h2-console

---

## 📊 Fichiers Clés

### Backend (Spring Boot)

| Fichier | Localisation | Rôle |
|---------|-------------|------|
| `pom.xml` | Chaque service | Dépendances Maven |
| `application.properties` / `.yml` | `src/main/resources/` | Configuration Spring |
| `*Application.java` | `src/main/java/` | Point d'entrée Spring Boot |
| `*Repository.java` | `.../repository/` | Accès données (JPA/REST) |
| `*Service.java` | `.../service/` | Logique métier |
| `*Controller.java` | `.../controller/` | Endpoints REST |
| `*Entity.java` | `.../entity/` | Modèles de données |

### Frontend (Angular)

| Fichier | Localisation | Rôle |
|---------|-------------|------|
| `package.json` | `frontend/` | Dépendances npm |
| `angular.json` | `frontend/` | Configuration Angular CLI |
| `tsconfig.json` | `frontend/` | Configuration TypeScript |
| `proxy.conf.json` | `frontend/` | Proxy dev vers API Gateway |
| `app.module.ts` | `src/app/` | Module principal |
| `app-routing.module.ts` | `src/app/` | Configuration des routes |
| `*.service.ts` | `src/app/services/` | Services HTTP |
| `*.model.ts` | `src/app/models/` | Interfaces TypeScript |
| `*.component.ts/.html` | `src/app/components/` | Composants UI |

---

## 🗄️ Bases de Données (H2 en mémoire)

| Service | Database Name | Tables Principales |
|---------|--------------|-------------------|
| **Produit** | `produitdb` | `produit` |
| **Commande** | `commandedb` | `commande`, `ligne_commande` |
| **Livraison** | `livraisondb` | `livraison` |

**Connexion** :
- JDBC URL : `jdbc:h2:mem:{nom_db}`
- Username : `sa`
- Password : *(vide)*

---

## 🔧 Technologies Utilisées

### Backend
- **Framework** : Spring Boot 3.x
- **Service Discovery** : Eureka Server
- **API Gateway** : Spring Cloud Gateway
- **Communication** :
  - FeignClient (Commande → Produit)
  - WebClient (Livraison → API externe)
- **Data** : Spring Data REST, Spring Data JPA
- **Database** : H2 (en mémoire)

### Frontend
- **Framework** : Angular 15
- **Language** : TypeScript 4.8
- **HTTP** : HttpClient
- **Routing** : Angular Router
- **Reactive** : RxJS 7.5

---

## 📝 Commandes Rapides

### Démarrer tout le projet
```bash
# Backend (dans l'ordre)
cd eureka-server && ./mvnw spring-boot:run &
cd ../produit-service && ./mvnw spring-boot:run &
cd ../commande-service && ./mvnw spring-boot:run &
cd ../livraison-service && ./mvnw spring-boot:run &
cd ../api-gateway && ./mvnw spring-boot:run &

# Frontend
cd ../frontend && npm start
```

### Vérifier les services
```bash
curl http://localhost:8080/api/produits
curl http://localhost:8080/api/commandes
curl http://localhost:8080/api/livraisons
```

---

## 📚 Documentation Complète

- **Guide de démarrage** : `GETTING_STARTED.md`
- **Frontend détaillé** : `frontend/README.md`
- **Documentation backend** : Voir le guide original "GUIDE DE DÉMARRAGE V1"

---

**Version** : 1.0  
**Date** : Novembre 2025  
**Projet** : EMSI - Architecture des Composants d'Entreprise
