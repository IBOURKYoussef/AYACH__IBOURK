# 🚚 GUIDE COMPLET - AUTHENTIFICATION & FONCTIONNALITÉS LIVREUR

**Date**: 15 décembre 2025  
**Objectif**: Vérifier l'authentification et toutes les fonctionnalités du livreur  
**Temps estimé**: 30 minutes

---

## 🎯 OBJECTIFS DE CE GUIDE

✅ Comprendre comment s'authentifier en tant que livreur  
✅ Créer un livreur dans le système  
✅ Obtenir un token JWT  
✅ Accéder au dashboard livreur  
✅ Vérifier la carte avec les itinéraires  
✅ Tester tous les status de livraison  
✅ Vérifier le GPS tracking  

---

## 📋 PRÉREQUIS

Avant de commencer, vérifiez que:
- [ ] Les 6 services sont lancés (voir: FICHE_RAPIDE_LANCEMENT.md)
- [ ] Eureka Dashboard affiche 6 services: http://localhost:8761
- [ ] Gateway répond: http://localhost:8080/api/produits
- [ ] Frontend charge: http://localhost:4200

---

## 🔑 PARTIE 1: AUTHENTIFICATION LIVREUR

### 1.1 Comprendre les rôles

```
Rôles disponibles:
├─ ADMIN          → Accès complet, administration
├─ PHARMACIST     → Gère les produits et les commandes
├─ CUSTOMER       → Client lambda (commande des produits)
└─ LIVREUR        → Livraison des commandes ← C'EST NOUS!
```

### 1.2 Créer un livreur (Via API)

**Endpoint**: `POST /api/auth/register`

**PowerShell**:
```powershell
$registerBody = @{
    username = "livreur1"
    password = "password123"
    role = "LIVREUR"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:8080/api/auth/register" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"} `
  -Body $registerBody `
  -SkipHttpErrorCheck

Write-Host "Register Response:" -ForegroundColor Green
$response | ConvertTo-Json | Write-Host
```

**Réponse attendue**:
```json
{
  "id": 1,
  "username": "livreur1",
  "role": "LIVREUR",
  "message": "Utilisateur créé avec succès"
}
```

---

### 1.3 Se connecter (Login)

**Endpoint**: `POST /api/auth/login`

**PowerShell**:
```powershell
$loginBody = @{
    username = "livreur1"
    password = "password123"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:8080/api/auth/login" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"} `
  -Body $loginBody `
  -SkipHttpErrorCheck

Write-Host "Login Response:" -ForegroundColor Green
$token = $response.token
Write-Host "Token reçu: $token" -ForegroundColor Cyan
Write-Host "Type: $($response.type)" -ForegroundColor Cyan
Write-Host "Username: $($response.username)" -ForegroundColor Cyan
```

**Réponse attendue**:
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "type": "Bearer",
  "username": "livreur1",
  "role": "LIVREUR"
}
```

⚠️ **Important**: Gardez le token, il sera utilisé pour les requêtes suivantes!

---

### 1.4 Vérifier le token JWT

Le token reçu est un JWT (JSON Web Token). Il contient:
```
Format: eyJhbGciOi...[HEADER].[PAYLOAD].[SIGNATURE]
Durée: 24 heures
Contient: username, role, userId
```

**Vous pouvez décoder le token sur**: https://jwt.io (copier-coller le token)

---

## 🚚 PARTIE 2: FONCTIONNALITÉS LIVREUR

### 2.1 Structure des données

```
Livraison
├─ ID
├─ Commande (référence)
├─ Statut
│  ├─ EN_ATTENTE    (nouveau)
│  ├─ EN_COURS      (livreur a accepté)
│  ├─ LIVREE        (livraison complétée)
│  └─ ECHOUEE       (livraison échouée)
├─ Adresse de livraison
├─ Latitude/Longitude
├─ Livreur assigné
└─ Timestamp
```

---

### 2.2 Récupérer les livraisons du livreur

**Endpoint**: `GET /api/livraisons`

**PowerShell** (remplacer TOKEN par votre token):
```powershell
$token = "VOTRE_TOKEN_ICI"

$response = Invoke-RestMethod -Uri "http://localhost:8080/api/livraisons" `
  -Method GET `
  -Headers @{
    "Content-Type" = "application/json"
    "Authorization" = "Bearer $token"
  } `
  -SkipHttpErrorCheck

Write-Host "Livraisons disponibles:" -ForegroundColor Green
$response | ConvertTo-Json | Write-Host
```

**Réponse attendue**:
```json
[
  {
    "id": 1,
    "statut": "EN_ATTENTE",
    "adresse": "123 Rue de la Paix, Casablanca",
    "latitude": 33.5731,
    "longitude": -7.5898,
    "dateCreation": "2025-12-15T10:00:00"
  }
]
```

---

### 2.3 Récupérer une livraison spécifique

**Endpoint**: `GET /api/livraisons/{id}`

**PowerShell**:
```powershell
$token = "VOTRE_TOKEN_ICI"
$livraisonId = 1

$response = Invoke-RestMethod -Uri "http://localhost:8080/api/livraisons/$livraisonId" `
  -Method GET `
  -Headers @{
    "Content-Type" = "application/json"
    "Authorization" = "Bearer $token"
  } `
  -SkipHttpErrorCheck

Write-Host "Livraison $livraisonId:" -ForegroundColor Green
$response | ConvertTo-Json | Write-Host
```

---

### 2.4 Accepter une livraison (Passer à EN_COURS)

**Endpoint**: `PUT /api/livraisons/{id}/statut`

**PowerShell**:
```powershell
$token = "VOTRE_TOKEN_ICI"
$livraisonId = 1

$statusBody = @{
    statut = "EN_COURS"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:8080/api/livraisons/$livraisonId/statut" `
  -Method PUT `
  -Headers @{
    "Content-Type" = "application/json"
    "Authorization" = "Bearer $token"
  } `
  -Body $statusBody `
  -SkipHttpErrorCheck

Write-Host "Livraison mise à jour:" -ForegroundColor Green
$response | ConvertTo-Json | Write-Host
```

---

### 2.5 Compléter une livraison (LIVREE)

**Endpoint**: `PUT /api/livraisons/{id}/statut`

**PowerShell**:
```powershell
$token = "VOTRE_TOKEN_ICI"
$livraisonId = 1

$statusBody = @{
    statut = "LIVREE"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:8080/api/livraisons/$livraisonId/statut" `
  -Method PUT `
  -Headers @{
    "Content-Type" = "application/json"
    "Authorization" = "Bearer $token"
  } `
  -Body $statusBody `
  -SkipHttpErrorCheck

Write-Host "Livraison complétée:" -ForegroundColor Green
$response | ConvertTo-Json | Write-Host
```

---

### 2.6 Échouer une livraison (ECHOUEE)

**Endpoint**: `PUT /api/livraisons/{id}/statut`

**PowerShell**:
```powershell
$token = "VOTRE_TOKEN_ICI"
$livraisonId = 1

$statusBody = @{
    statut = "ECHOUEE"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:8080/api/livraisons/$livraisonId/statut" `
  -Method PUT `
  -Headers @{
    "Content-Type" = "application/json"
    "Authorization" = "Bearer $token"
  } `
  -Body $statusBody `
  -SkipHttpErrorCheck

Write-Host "Livraison échouée:" -ForegroundColor Green
$response | ConvertTo-Json | Write-Host
```

---

## 🗺️ PARTIE 3: FONCTIONNALITÉS CARTE & ITINÉRAIRE

### 3.1 Récupérer les données de la carte

**Endpoint**: `GET /api/itineraires/{livraisonId}`

**PowerShell**:
```powershell
$token = "VOTRE_TOKEN_ICI"
$livraisonId = 1

# Optionnellement, envoyer la position du livreur
$response = Invoke-RestMethod -Uri "http://localhost:8080/api/itineraires/$livraisonId?livreurLat=33.5731&livreurLon=-7.5898&livreurNom=livreur1" `
  -Method GET `
  -Headers @{
    "Content-Type" = "application/json"
    "Authorization" = "Bearer $token"
  } `
  -SkipHttpErrorCheck

Write-Host "Itinéraire:" -ForegroundColor Green
$response | ConvertTo-Json | Write-Host
```

**Réponse attendue**:
```json
{
  "pharmacieLatitude": 33.5731,
  "pharmacieLongitude": -7.5898,
  "pharmacieAdresse": "Pharmacie Centrale, Casablanca",
  "clientLatitude": 33.5745,
  "clientLongitude": -7.5890,
  "clientAdresse": "123 Rue de la Paix, Casablanca",
  "distance": 1.5,
  "dureeEstimee": 2.25,
  "livreurNom": "livreur1",
  "livreurLatitude": 33.5731,
  "livreurLongitude": -7.5898
}
```

---

### 3.2 Récupérer la pharmacie

**Endpoint**: `GET /api/itineraires/pharmacie` (public, pas besoin de token)

**PowerShell**:
```powershell
$response = Invoke-RestMethod -Uri "http://localhost:8080/api/itineraires/pharmacie" `
  -Method GET `
  -SkipHttpErrorCheck

Write-Host "Informations pharmacie:" -ForegroundColor Green
$response | ConvertTo-Json | Write-Host
```

---

## 🖥️ PARTIE 4: DASHBOARD LIVREUR (FRONTEND)

### 4.1 Accéder au dashboard

**URL**: `http://localhost:4200/livreur/dashboard`

**Étapes**:
1. Ouvrir le navigateur
2. Aller à http://localhost:4200
3. Se connecter avec:
   - Username: `livreur1`
   - Password: `password123`
4. Cliquer sur "Livreur Dashboard"
5. Vous devriez voir:
   - Liste des livraisons
   - Filtres par statut
   - Détails de la livraison sélectionnée
   - Boutons: Commencer, Compléter, Échouer

---

### 4.2 Voir une livraison sur la carte

**URL**: `http://localhost:4200/livreur/map/{livraisonId}`

Exemple: `http://localhost:4200/livreur/map/1`

**Vous devriez voir**:
- Carte Leaflet avec OpenStreetMap
- Marqueur vert: Pharmacie
- Marqueur rouge: Client
- Marqueur bleu: Position livreur (GPS)
- Ligne entre pharmacie et client (itinéraire)
- Distance en km
- Durée estimée
- Info panel à droite

---

## 📊 PARTIE 5: SCÉNARIO COMPLET DE TEST

### Scénario: "Une journée de livreur"

**Durée totale**: ~30 minutes

---

#### **Étape 1: Préparation** (5 min)

**1.1 Créer un livreur**
```powershell
$registerBody = @{
    username = "livreur_test_001"
    password = "test123456"
    role = "LIVREUR"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:8080/api/auth/register" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"} `
  -Body $registerBody `
  -SkipHttpErrorCheck

Write-Host "Livreur créé:" -ForegroundColor Green
Write-Host "Username: livreur_test_001"
Write-Host "Password: test123456"
```

**1.2 Se connecter**
```powershell
$loginBody = @{
    username = "livreur_test_001"
    password = "test123456"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:8080/api/auth/login" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"} `
  -Body $loginBody

$token = $response.token
Write-Host "Token reçu:" -ForegroundColor Green
Write-Host $token
Write-Host "Gardez ce token pour les prochaines requêtes!"
```

---

#### **Étape 2: Vérifier les livraisons** (5 min)

**2.1 Lister les livraisons**
```powershell
# Remplacer $token par votre token
$response = Invoke-RestMethod -Uri "http://localhost:8080/api/livraisons" `
  -Method GET `
  -Headers @{
    "Authorization" = "Bearer $token"
    "Content-Type" = "application/json"
  }

Write-Host "Livraisons disponibles:" -ForegroundColor Green
$response | ForEach-Object {
    Write-Host "ID: $($_.id) | Statut: $($_.statut) | Adresse: $($_.adresse)"
}
```

**2.2 Noter l'ID d'une livraison** (ex: 1)

---

#### **Étape 3: Accepter une livraison** (5 min)

**3.1 Mettre à jour le statut à EN_COURS**
```powershell
$livraisonId = 1  # Remplacer par l'ID réel
$statusBody = @{ statut = "EN_COURS" } | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:8080/api/livraisons/$livraisonId/statut" `
  -Method PUT `
  -Headers @{
    "Authorization" = "Bearer $token"
    "Content-Type" = "application/json"
  } `
  -Body $statusBody

Write-Host "Livraison EN_COURS:" -ForegroundColor Green
Write-Host "Statut: $($response.statut)"
```

**3.2 Vérifier sur le dashboard**
- Ouvrir: http://localhost:4200/livreur/dashboard
- Se connecter avec livreur_test_001
- Voir la livraison avec statut EN_COURS

---

#### **Étape 4: Consulter la carte** (5 min)

**4.1 Voir l'itinéraire**
```powershell
$response = Invoke-RestMethod -Uri "http://localhost:8080/api/itineraires/$livraisonId?livreurLat=33.5731&livreurLon=-7.5898" `
  -Method GET `
  -Headers @{
    "Authorization" = "Bearer $token"
    "Content-Type" = "application/json"
  }

Write-Host "Itinéraire:" -ForegroundColor Green
Write-Host "Distance: $($response.distance) km"
Write-Host "Durée estimée: $($response.dureeEstimee) min"
Write-Host "Pharmacie: ($($response.pharmacieLatitude), $($response.pharmacieLongitude))"
Write-Host "Client: ($($response.clientLatitude), $($response.clientLongitude))"
```

**4.2 Ouvrir la carte frontend**
- URL: http://localhost:4200/livreur/map/1
- Vous devriez voir:
  - Marqueur vert (Pharmacie)
  - Marqueur rouge (Client)
  - Marqueur bleu (Votre position)
  - Route entre pharmacie et client
  - Distance et durée

---

#### **Étape 5: Compléter la livraison** (5 min)

**5.1 Mettre le statut à LIVREE**
```powershell
$statusBody = @{ statut = "LIVREE" } | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:8080/api/livraisons/$livraisonId/statut" `
  -Method PUT `
  -Headers @{
    "Authorization" = "Bearer $token"
    "Content-Type" = "application/json"
  } `
  -Body $statusBody

Write-Host "Livraison LIVREE:" -ForegroundColor Green
Write-Host "Statut: $($response.statut)"
```

**5.2 Vérifier sur le dashboard**
- Actualiser: http://localhost:4200/livreur/dashboard
- Voir la livraison avec statut LIVREE (couleur verte)

---

#### **Étape 6: Tester l'échec** (5 min)

**6.1 Créer une nouvelle livraison en EN_ATTENTE**
(Voir étape 2.1, prendre une autre livraison)

**6.2 Accepter**
```powershell
$livraisonId = 2  # Nouvelle livraison
$statusBody = @{ statut = "EN_COURS" } | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8080/api/livraisons/$livraisonId/statut" `
  -Method PUT `
  -Headers @{
    "Authorization" = "Bearer $token"
    "Content-Type" = "application/json"
  } `
  -Body $statusBody
```

**6.3 Marquer comme échouée**
```powershell
$statusBody = @{ statut = "ECHOUEE" } | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:8080/api/livraisons/$livraisonId/statut" `
  -Method PUT `
  -Headers @{
    "Authorization" = "Bearer $token"
    "Content-Type" = "application/json"
  } `
  -Body $statusBody

Write-Host "Livraison ECHOUEE:" -ForegroundColor Green
Write-Host "Statut: $($response.statut)"
```

**6.4 Vérifier sur le dashboard**
- Voir la livraison avec statut ECHOUEE (couleur rouge)

---

## ✅ CHECKLIST DE VÉRIFICATION

### Authentification
- [ ] Créer un livreur → Succès
- [ ] Login → Token reçu
- [ ] Token valide pour 24h
- [ ] Impossible d'accéder sans token

### Fonctionnalités API
- [ ] Récupérer les livraisons → Liste visible
- [ ] Voir une livraison → Détails affichés
- [ ] Changer statut EN_ATTENTE → EN_COURS ✅
- [ ] Changer statut EN_COURS → LIVREE ✅
- [ ] Changer statut EN_COURS → ECHOUEE ✅
- [ ] Impossible de revenir à EN_ATTENTE (contrôle)

### Frontend Dashboard
- [ ] Accès à http://localhost:4200/livreur/dashboard
- [ ] Login avec credentials livreur
- [ ] Voir la liste des livraisons
- [ ] Filtrer par statut (TOUS, EN_ATTENTE, EN_COURS, LIVREE, ECHOUEE)
- [ ] Cliquer sur une livraison → Voir détails
- [ ] Bouton "Commencer" → Change statut à EN_COURS
- [ ] Bouton "Compléter" → Change statut à LIVREE
- [ ] Bouton "Échouer" → Change statut à ECHOUEE
- [ ] Auto-refresh toutes les 30 secondes

### Frontend Carte
- [ ] Accès à http://localhost:4200/livreur/map/1
- [ ] Carte Leaflet charge
- [ ] Marqueur vert (Pharmacie) visible
- [ ] Marqueur rouge (Client) visible
- [ ] Marqueur bleu (Livreur) visible
- [ ] Ligne entre pharmacie et client
- [ ] Distance affichée en km
- [ ] Durée estimée affichée
- [ ] GPS update toutes les 30 secondes
- [ ] Zoom buttons fonctionnent

### Security
- [ ] Impossible d'accéder sans token
- [ ] Token invalide = erreur 401
- [ ] Rôle LIVREUR limitée aux endpoints livreur
- [ ] Rôle ADMIN peut accéder à tous les endpoints

---

## 🧪 TESTS SUPPLÉMENTAIRES

### Test d'erreur: Authentification invalide
```powershell
$loginBody = @{
    username = "livreur_test_001"
    password = "wrong_password"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:8080/api/auth/login" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"} `
  -Body $loginBody `
  -SkipHttpErrorCheck

Write-Host "Réponse:" -ForegroundColor Red
Write-Host $response.StatusCode  # Devrait être 401 ou 400
```

### Test d'erreur: Token invalide
```powershell
$response = Invoke-RestMethod -Uri "http://localhost:8080/api/livraisons" `
  -Method GET `
  -Headers @{
    "Authorization" = "Bearer INVALID_TOKEN"
    "Content-Type" = "application/json"
  } `
  -SkipHttpErrorCheck

Write-Host "Code réponse:" -ForegroundColor Red
Write-Host $response.StatusCode  # Devrait être 401
```

### Test d'erreur: Pas de token
```powershell
$response = Invoke-RestMethod -Uri "http://localhost:8080/api/livraisons" `
  -Method GET `
  -Headers @{"Content-Type"="application/json"} `
  -SkipHttpErrorCheck

Write-Host "Code réponse:" -ForegroundColor Red
Write-Host $response.StatusCode  # Devrait être 401
```

---

## 🎯 RÉSUMÉ

### Flux complet livreur:

```
1. Créer un compte livreur
   ↓
2. Se connecter → Obtenir token
   ↓
3. Récupérer les livraisons EN_ATTENTE
   ↓
4. Accepter une livraison → EN_COURS
   ↓
5. Consulter la carte et l'itinéraire
   ↓
6. Compléter la livraison → LIVREE (ou ECHOUEE)
   ↓
7. Aller à l'étape 3 pour la prochaine livraison
```

### Points clés:

✅ Authentication: JWT Bearer Token  
✅ Durée: 24 heures  
✅ Rôle: LIVREUR uniquement  
✅ Endpoints: /api/livraisons, /api/itineraires  
✅ Frontend: Dashboard + Carte Leaflet  
✅ GPS: Update toutes les 30 secondes  
✅ Status: EN_ATTENTE → EN_COURS → LIVREE/ECHOUEE  

---

**Besoin d'aide?** Consultez:
- [COMMANDES_PRET_COPIER_COLLER.md](COMMANDES_PRET_COPIER_COLLER.md)
- [SYNTHESE_VERIFICATION_COMPLETE.md](SYNTHESE_VERIFICATION_COMPLETE.md)

**Généré**: 15 décembre 2025 | Status: ✅ GUIDE COMPLET
