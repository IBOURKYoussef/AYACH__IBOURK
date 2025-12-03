# ONLINE PHARMACY - GUIDE DE DÉMARRAGE COMPLET

Guide complet pour démarrer l'application de pharmacie en ligne (Backend + Frontend).

---

## 📋 ARCHITECTURE GLOBALE

```
┌─────────────────────────────────────────────────────────────┐
│                     FRONTEND (Angular)                      │
│                    http://localhost:4200                    │
└──────────────────────────┬──────────────────────────────────┘
                           │ Proxy /api/*
                           ↓
┌─────────────────────────────────────────────────────────────┐
│                   API GATEWAY (Spring)                      │
│                    http://localhost:8080                    │
└──────────────────────────┬──────────────────────────────────┘
                           │
        ┌──────────────────┼──────────────────┬────────────────┐
        ↓                  ↓                  ↓                ↓
┌───────────────┐  ┌───────────────┐  ┌───────────────┐  ┌──────────┐
│    Produit    │  │   Commande    │  │   Livraison   │  │  Eureka  │
│    Service    │  │    Service    │  │    Service    │  │  Server  │
│   :8081       │  │    :8082      │  │    :8083      │  │  :8761   │
└───────────────┘  └───────────────┘  └───────────────┘  └──────────┘
```

---

## 🔧 PRÉREQUIS

### Backend
- Java 17+
- Maven 3.8+

### Frontend
- Node.js 16+ (recommandé: 18+)
- npm 8+

### IDE (recommandé)
- IntelliJ IDEA / Eclipse / VS Code

---

## 🚀 DÉMARRAGE RAPIDE

### Option 1 : Démarrage Manuel (Recommandé pour développement)

#### Étape 1 : Démarrer le Backend

**⚠️ RESPECTER CET ORDRE :**

```bash
# 1. Eureka Server (Service Discovery)
cd eureka-server
./mvnw spring-boot:run

# Attendre que Eureka soit prêt (http://localhost:8761)

# 2. Produit Service
cd ../produit-service
./mvnw spring-boot:run

# 3. Commande Service
cd ../commande-service
./mvnw spring-boot:run

# 4. Livraison Service
cd ../livraison-service
./mvnw spring-boot:run

# 5. API Gateway (doit être démarré EN DERNIER)
cd ../api-gateway
./mvnw spring-boot:run
```

#### Étape 2 : Vérifier le Backend

- **Eureka Dashboard** : http://localhost:8761
  - Tous les services doivent apparaître comme `UP`
  
- **Test API Gateway** :
  ```bash
  curl http://localhost:8080/api/produits
  ```

#### Étape 3 : Démarrer le Frontend

```bash
cd frontend
npm install  # Première fois seulement
npm start
```

Le navigateur s'ouvre automatiquement sur **http://localhost:4200**

---

### Option 2 : Script de Démarrage Automatique

```bash
# Créer un script (à la racine du projet)
cat > start-all.sh << 'EOF'
#!/bin/bash

echo "🚀 Démarrage des microservices..."

# Démarrer Eureka
cd eureka-server
./mvnw spring-boot:run &
EUREKA_PID=$!
sleep 10

# Démarrer les services
cd ../produit-service
./mvnw spring-boot:run &
cd ../commande-service
./mvnw spring-boot:run &
cd ../livraison-service
./mvnw spring-boot:run &
sleep 5

# Démarrer API Gateway
cd ../api-gateway
./mvnw spring-boot:run &
sleep 5

# Démarrer Frontend
cd ../frontend
npm start

wait
EOF

chmod +x start-all.sh
./start-all.sh
```

---

## 🔍 VÉRIFICATION DES SERVICES

### 1. Eureka Server
- URL : http://localhost:8761
- Vérifier que tous les services sont enregistrés

### 2. Bases de Données H2

| Service | URL Console | JDBC URL | Username | Password |
|---------|-------------|----------|----------|----------|
| Produit | http://localhost:8081/h2-console | `jdbc:h2:mem:produitdb` | `sa` | *(vide)* |
| Commande | http://localhost:8082/h2-console | `jdbc:h2:mem:commandedb` | `sa` | *(vide)* |
| Livraison | http://localhost:8083/h2-console | `jdbc:h2:mem:livraisondb` | `sa` | *(vide)* |

### 3. API Gateway
```bash
# Liste des produits
curl http://localhost:8080/api/produits

# Liste des commandes
curl http://localhost:8080/api/commandes

# Liste des livraisons
curl http://localhost:8080/api/livraisons
```

### 4. Frontend Angular
- URL : http://localhost:4200
- Navigation :
  - `/produits` : Liste des produits
  - `/commandes` : Liste des commandes
  - `/livraisons` : Liste des livraisons

---

## 📊 TESTS DE L'APPLICATION

### Workflow Complet : Créer une Commande

#### 1. Vérifier les Produits Disponibles
```bash
curl http://localhost:8080/api/produits/search/disponibles
```

#### 2. Créer une Commande
```bash
curl -X POST http://localhost:8080/api/commandes \
  -H "Content-Type: application/json" \
  -d '{
    "clientNom": "Mohammed Alami",
    "clientEmail": "m.alami@email.com",
    "clientTelephone": "+212-6-12-34-56-78",
    "adresseLivraison": "123 Rue Hassan II, Casablanca",
    "commentaire": "Livraison entre 14h-18h",
    "lignes": [
      {
        "produitId": 1,
        "quantite": 2
      }
    ]
  }'
```

#### 3. Confirmer la Commande
```bash
curl -X PUT "http://localhost:8080/api/commandes/1/statut?statut=CONFIRMEE"
```

#### 4. Créer la Livraison
```bash
curl -X POST http://localhost:8080/api/livraisons \
  -H "Content-Type: application/json" \
  -d '{
    "commandeId": 1,
    "numeroCommande": "CMD-XXX",
    "adresse": "123 Rue Hassan II, Casablanca, Morocco",
    "commentaire": "Appeler avant livraison"
  }'
```

#### 5. Assigner un Livreur
```bash
curl -X PUT "http://localhost:8080/api/livraisons/1/livreur?livreur=Ahmed"
```

#### 6. Suivre la Livraison
```bash
curl http://localhost:8080/api/livraisons/suivi/LIV-XXX
```

---

## 🛠️ DÉPANNAGE

### Backend

#### Service ne Démarre Pas
```bash
# Vérifier que le port n'est pas utilisé
lsof -i :8080  # API Gateway
lsof -i :8761  # Eureka
lsof -i :8081  # Produit Service
lsof -i :8082  # Commande Service
lsof -i :8083  # Livraison Service

# Tuer le processus si nécessaire
kill -9 <PID>
```

#### Services non Enregistrés dans Eureka
- Attendre 30 secondes après le démarrage
- Vérifier les logs pour les erreurs
- Redémarrer Eureka en premier

#### Erreur FeignClient
- S'assurer que les services sont enregistrés dans Eureka
- Vérifier la configuration des noms de services

### Frontend

#### npm install Échoue
```bash
# Nettoyer le cache
rm -rf node_modules package-lock.json
npm cache clean --force
npm install
```

#### Erreur CORS
- Le proxy dev (`proxy.conf.json`) résout les problèmes CORS en développement
- Vérifier que l'API Gateway est accessible

#### Les Données ne s'Affichent Pas
1. Ouvrir la console développeur (F12)
2. Vérifier les erreurs réseau
3. Tester l'endpoint directement :
   ```bash
   curl http://localhost:8080/api/produits
   ```

---

## 📁 STRUCTURE DU PROJET

```
online-pharmacy/
├── eureka-server/           # Service Discovery (port 8761)
├── api-gateway/             # API Gateway (port 8080)
├── produit-service/         # Gestion des produits (port 8081)
├── commande-service/        # Gestion des commandes (port 8082)
├── livraison-service/       # Gestion des livraisons (port 8083)
├── frontend/                # Application Angular (port 4200)
├── GETTING_STARTED.md       # Ce fichier
└── README.md                # Documentation principale
```

---

## 📚 DOCUMENTATION DÉTAILLÉE

- **Backend** : Voir le document original "GUIDE DE DÉMARRAGE V1"
- **Frontend** : `frontend/README.md`
- **API Reference** : Consulter les endpoints dans `frontend/README.md`

---

## 🎯 PROCHAINES ÉTAPES

### Fonctionnalités à Ajouter (V2)

#### Frontend
- [ ] Formulaires de création/édition (Reactive Forms)
- [ ] Pages de détail pour chaque entité
- [ ] Recherche et filtres avancés
- [ ] Intégration Angular Material
- [ ] Authentification JWT
- [ ] Dashboard avec statistiques

#### Backend
- [ ] Sécurité (Spring Security + JWT)
- [ ] Base de données persistante (PostgreSQL/MySQL)
- [ ] Monitoring (Actuator, Prometheus, Grafana)
- [ ] Circuit Breaker (Resilience4j)
- [ ] Documentation API (Swagger/OpenAPI)
- [ ] Tests unitaires et d'intégration

---

## 👥 ÉQUIPE

**Projet :** Online Pharmacy  
**Formation :** EMSI - Architecture des Composants d'Entreprise  
**Semestre :** 9  
**Date :** Novembre 2025

---

## 📞 SUPPORT

Pour toute question ou problème :
1. Consulter les sections de dépannage ci-dessus
2. Vérifier les logs des services
3. Consulter la documentation Spring Boot et Angular

---

**Bon développement ! 🚀**
