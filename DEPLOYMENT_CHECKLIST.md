# ✅ Checklist de Déploiement - Système de Livraison

## 📋 Avant le Déploiement

### Vérifications Backend

- [ ] **user-service** (port 8084)
  - [ ] Démarre sans erreurs
  - [ ] Endpoints /api/auth/* fonctionnent
  - [ ] JWT génère correctement
  - [ ] Rôles incluent LIVREUR

- [ ] **livraison-service** (port 8083)
  - [ ] Démarre sans erreurs
  - [ ] BD H2 initialise
  - [ ] Nominatim WebClient configuré
  - [ ] Endpoints /api/livraisons/* accessibles
  - [ ] Endpoints /api/itineraires/* accessibles

- [ ] **api-gateway** (port 8080)
  - [ ] Démarre sans erreurs
  - [ ] Route /api/* vers services
  - [ ] CORS configuré pour localhost:4200
  - [ ] JWT validation fonctionne

- [ ] **eureka-server** (port 8761)
  - [ ] Démarre
  - [ ] Tous les services enregistrés
  - [ ] Dashboard accessible

### Vérifications Frontend

- [ ] **Dependencies Angular**
  ```bash
  cd frontend
  npm install
  npm list leaflet @angular/common
  ```

- [ ] **Build Angular**
  ```bash
  ng build --configuration=production
  # Vérifier pas d'erreurs
  ```

- [ ] **Dev Server**
  ```bash
  ng serve
  # Vérifier http://localhost:4200 accessible
  ```

- [ ] **Composants**
  - [ ] LivreurDashboard composant
  - [ ] LivreurMap composant
  - [ ] Imports des services
  - [ ] Modèles TypeScript

### Vérifications Configuration

- [ ] **angular.json**
  ```json
  "styles": ["src/styles.css", "node_modules/leaflet/dist/leaflet.css"],
  "scripts": ["node_modules/leaflet/dist/leaflet.js"]
  ```

- [ ] **environment.ts**
  ```typescript
  apiBase: "http://localhost:8080/api"
  ```

- [ ] **environment.prod.ts**
  ```typescript
  apiBase: "http://your-domain/api"  // À modifier
  ```

- [ ] **application.yml** (livraison-service)
  ```yaml
  spring:
    datasource:
      url: jdbc:h2:file:./data/livraisondb
  ```

- [ ] **WebClient Nominatim**
  ```java
  @Bean(name = "geocodingWebClient")
  public WebClient geocodingWebClient() {
      return WebClient.create("https://nominatim.openstreetmap.org");
  }
  ```

## 🚀 Déploiement

### Étape 1: Services Backend

```bash
# Terminal 1 - Eureka
cd eureka-server
./mvnw clean install
./mvnw spring-boot:run

# Terminal 2 - User Service
cd user-service
./mvnw clean install
./mvnw spring-boot:run

# Terminal 3 - Livraison Service
cd livraison-service
./mvnw clean install
./mvnw spring-boot:run

# Terminal 4 - API Gateway
cd api-gateway
./mvnw clean install
./mvnw spring-boot:run

# Vérifier les logs pour démarrage réussi
```

- [ ] Tous les services ont des logs "started"
- [ ] Eureka affiche tous les services enregistrés
- [ ] Pas d'erreurs de port occupé

### Étape 2: Frontend

```bash
# Terminal 5 - Frontend
cd frontend
npm install --legacy-peer-deps  # Si besoin
ng serve
```

- [ ] Frontend démarre sans erreurs
- [ ] http://localhost:4200 accessible
- [ ] Console browser pas d'erreurs

### Étape 3: Tests Manuels

```bash
# Test 1: Authentication
POST http://localhost:8080/api/auth/register
{
  "email": "test@test.com",
  "password": "Test123!",
  "nom": "Test User",
  "role": "LIVREUR"
}
# Vérifier: token reçu

# Test 2: Créer Livraison
POST http://localhost:8080/api/livraisons
Headers: Authorization: Bearer {TOKEN}
{
  "commandeId": 1,
  "adresse": "123 Rue Test, Casablanca",
  "nomClient": "Test Client"
}
# Vérifier: livraison créée avec ID

# Test 3: Itinéraire
GET http://localhost:8080/api/itineraires/{ID}
Headers: Authorization: Bearer {TOKEN}
# Vérifier: distance, durée, coordonnées

# Test 4: Carte
GET http://localhost:8080/api/itineraires/{ID}/map
Headers: Authorization: Bearer {TOKEN}
# Vérifier: données minimales

# Test 5: Pharmacie
GET http://localhost:8080/api/itineraires/pharmacie
# Vérifier: 33.5731, -7.5898
```

- [ ] Tous les appels API réussissent
- [ ] Pas de 401/403 errors
- [ ] Distances calculées correctement
- [ ] Pas d'erreurs CORS

### Étape 4: Tests Frontend

```bash
# Navigation
1. http://localhost:4200/livreur/dashboard
   - [ ] Liste des livraisons affichée
   - [ ] Filtres fonctionnent
   - [ ] GPS position affichée

2. http://localhost:4200/livreur/map/1
   - [ ] Carte Leaflet charge
   - [ ] 3 marqueurs visibles
   - [ ] Distance affichée
   - [ ] Boutons zoom fonctionnent
   - [ ] GPS update observable (30s)
```

- [ ] Dashboard charge sans erreurs
- [ ] Carte Leaflet affiche OpenStreetMap
- [ ] Pas d'erreurs console

## 📊 Vérification Post-Déploiement

### Logs Backend
```bash
# Euleur
docker logs eureka-server
# Vérifier: services enregistrés

# Livraison Service
docker logs livraison-service
# Vérifier: pas d'erreurs Nominatim, H2 DB OK

# API Gateway
docker logs api-gateway
# Vérifier: routes configurées, pas de 404
```

- [ ] Pas d'erreurs dans les logs
- [ ] Services sains
- [ ] Pas d'avertissements critique

### Network Connectivity
```bash
# Test connectivité
curl http://localhost:8080/api/itineraires/pharmacie
# Doit retourner JSON

ping nominatim.openstreetmap.org
# Vérifie connexion internet
```

- [ ] API Gateway répond
- [ ] Internet connecté
- [ ] Pas de timeouts

### Database
```bash
# Vérifier H2 (file-based)
ls -la livraison-service/data/livraisondb*
# Fichiers DB existent

# Vérifier contenu
java -cp ~/.m2/repository/com/h2database/h2/*/h2-*.jar org.h2.tools.Shell
```

- [ ] BD fichier existe
- [ ] Tables créées
- [ ] Données persistent

### Performance
```bash
# Test charge basique
curl -w "@curl-format.txt" http://localhost:8080/api/livraisons
# Vérifier: < 500ms
```

- [ ] Réponses < 1s
- [ ] CPU normal
- [ ] Mémoire stable

## 🔒 Vérification Sécurité

### JWT Validation
```bash
# Sans token
curl http://localhost:8080/api/livraisons
# Doit retourner 401

# Avec token expiré
curl -H "Authorization: Bearer old-token" http://localhost:8080/api/livraisons
# Doit retourner 401

# Avec bon token
curl -H "Authorization: Bearer $TOKEN" http://localhost:8080/api/livraisons
# Doit retourner 200
```

- [ ] Endpoints sans token → 401
- [ ] Token invalide → 401
- [ ] Token valide → 200

### Role Validation
```bash
# Endpoint LIVREUR only
curl -H "Authorization: Bearer $USER_TOKEN" http://localhost:8080/api/livraisons
# USER token doit échouer ou retourner liste vide

curl -H "Authorization: Bearer $LIVREUR_TOKEN" http://localhost:8080/api/livraisons
# LIVREUR token doit réussir
```

- [ ] Rôles validés correctement
- [ ] Pas d'accès non autorisé

### CORS
```bash
# Test CORS
curl -H "Origin: http://localhost:4200" http://localhost:8080/api/livraisons
# Doit avoir Access-Control-Allow-Origin

curl -H "Origin: http://attacker.com" http://localhost:8080/api/livraisons
# Doit refuser
```

- [ ] CORS configuré correctement
- [ ] Pas d'accès de domaines invalides

## 📈 Métriques Post-Déploiement

### Frontend
```
- [ ] Page load: < 3s
- [ ] Dashboard render: < 1s
- [ ] Carte load: < 2s
- [ ] API call: < 500ms
- [ ] GPS update: toutes les 30s
```

### Backend
```
- [ ] API response: < 100ms
- [ ] BD query: < 50ms
- [ ] Nominatim: < 1s
- [ ] Distance calc: < 10ms
- [ ] Memory usage: < 500MB
```

### Network
```
- [ ] API Gateway latency: < 10ms
- [ ] Service to service: < 50ms
- [ ] External API: < 1s
```

## 🆘 Troubleshooting

### Port Déjà Utilisé
```bash
# Windows
netstat -ano | findstr :8080
taskkill /PID <PID> /F

# Mac/Linux
lsof -ti:8080 | xargs kill -9
```

- [ ] Ports libérés

### BD Corrupted
```bash
# Supprimer et recréer
rm -rf livraison-service/data/
./mvnw spring-boot:run
```

- [ ] BD réinitialisée

### Nominatim Timeout
```bash
# Vérifier réseau
curl -v https://nominatim.openstreetmap.org/search?q=Casablanca&format=json

# Ou utiliser reverse geocoding
# https://nominatim.openstreetmap.org/reverse?lat=33.5&lon=-7.6&format=json
```

- [ ] Nominatim accessible

### Leaflet Map Blanc
```javascript
// Console browser
L.map('map').setView([33.5731, -7.5898], 13);
L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png').addTo(map);
// Doit afficher carte
```

- [ ] Leaflet CSS/JS chargé

## 🎯 Checklist Finale

### Frontend
- [ ] Tous les composants compilent
- [ ] Pas d'avertissements dans console
- [ ] Toutes les routes fonctionnent
- [ ] Responsive design OK
- [ ] Offline mode testé (optionnel)

### Backend
- [ ] Tous les services démarrent
- [ ] Tous les endpoints répondent
- [ ] Sécurité validée
- [ ] BD fonctionne
- [ ] Logs propres

### Integration
- [ ] Frontend ↔ Backend communication OK
- [ ] JWT flow complet
- [ ] Données persistées
- [ ] Statuts updates en temps réel
- [ ] GPS tracking fonctionne

### Production Ready
- [ ] Environment variables configurées
- [ ] Secrets gérés (JWT_SECRET)
- [ ] CORS configuration finalisée
- [ ] HTTPS ready (certifikat ?)
- [ ] Logs configurés
- [ ] Monitoring en place
- [ ] Backup strategy établie
- [ ] Documentation accessible

---

## 📞 Contacts de Support

En cas de problème:
1. Vérifier les logs: `docker logs <service>`
2. Vérifier la connectivité réseau
3. Vérifier les ports: `netstat -an`
4. Vérifier les variables d'environnement
5. Redémarrer les services complets

---

## ✅ Sign-Off

- [ ] Tous les tests passés
- [ ] Aucun bug bloquant
- [ ] Documentation à jour
- [ ] Team notifiée
- [ ] Monitoring en place
- [ ] Rollback plan prêt

**Date de Déploiement**: _______________
**Déployé par**: _______________
**Status**: ✅ PRÊT / ❌ PAS PRÊT

---

**Last Updated**: 2024
**Version**: 1.0 Production Ready
