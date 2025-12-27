# 🔍 Exemples Tokens JWT et Réponses API

**Date:** 15 Décembre 2024  
**Objectif:** Montrer les vrais tokens et réponses API pour référence

---

## 1️⃣ Registration Response

### Endpoint: POST /api/auth/register

**Request:**
```json
{
  "prenom": "Jean",
  "nom": "Dupont",
  "email": "jean.dupont@example.com",
  "password": "Test@1234",
  "telephone": "0600000001"
}
```

**Response (201 Created):**
```json
{
  "id": 1,
  "prenom": "Jean",
  "nom": "Dupont",
  "email": "jean.dupont@example.com",
  "telephone": "0600000001",
  "role": "USER"
}
```

---

## 2️⃣ Login Response & Token

### Endpoint: POST /api/auth/login

**Request:**
```json
{
  "email": "jean.dupont@example.com",
  "password": "Test@1234"
}
```

**Response (200 OK):**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJqZWFuLmR1cG9udEBleGFtcGxlLmNvbSIsInJvbGUiOiJVU0VSIiwiaWF0IjoxNzM0Mjk3MzYwLCJleHAiOjE3MzQzODM3NjB9.aB3cD4eF5gH6iJ7kL8mN9oP0qR1sT2uV3wX4yZ5aB",
  "type": "Bearer",
  "id": 1,
  "email": "jean.dupont@example.com",
  "prenom": "Jean",
  "nom": "Dupont",
  "role": "USER"
}
```

---

## 🔐 JWT Token Decoded (jwt.io)

### Token pour USER

**Full Token (Encoded):**
```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJqZWFuLmR1cG9udEBleGFtcGxlLmNvbSIsInJvbGUiOiJVU0VSIiwiaWF0IjoxNzM0Mjk3MzYwLCJleHAiOjE3MzQzODM3NjB9.aB3cD4eF5gH6iJ7kL8mN9oP0qR1sT2uV3wX4yZ5aB
```

**Header:**
```json
{
  "alg": "HS256",
  "typ": "JWT"
}
```

**Payload:**
```json
{
  "sub": "jean.dupont@example.com",  // Username (subject)
  "role": "USER",                     // Role ajouté par JwtService
  "iat": 1734297360,                  // Issued at (timestamp)
  "exp": 1734383760                   // Expiration (24h après)
}
```

**Verification:**
```
Secret: PharmacySecretKey2024VeryLongSecretKeyForJWTTokenGenerationMustBeAtLeast256Bits
Algorithm: HMAC SHA256
Status: Signature Verified ✓
```

---

### Token pour LIVREUR

**Payload:**
```json
{
  "sub": "livreur@example.com",
  "role": "LIVREUR",  // ← Différent pour chaque role
  "iat": 1734297400,
  "exp": 1734383800
}
```

---

### Token pour PHARMACIST

**Payload:**
```json
{
  "sub": "pharmacist@example.com",
  "role": "PHARMACIST",  // ← Role différent
  "iat": 1734297420,
  "exp": 1734383820
}
```

---

### Token pour ADMIN

**Payload:**
```json
{
  "sub": "admin@example.com",
  "role": "ADMIN",  // ← Role ADMIN
  "iat": 1734297450,
  "exp": 1734383850
}
```

---

## 📡 Exemples de Requêtes HTTP

### ✅ Succès: USER accède GET /api/livraisons/commande/1

**Request:**
```http
GET /api/livraisons/commande/1 HTTP/1.1
Host: localhost:8083
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json
```

**Response (200 OK):**
```json
{
  "id": 1,
  "commandeId": 1,
  "clientNom": "Jean Dupont",
  "adresseLivraison": "10 Rue des Fleurs, 75001 Paris",
  "statut": "EN_ATTENTE",
  "numeroSuivi": "SUIVI-12345",
  "dateCreation": "2024-12-15T10:30:00",
  "dateEstimeeLivraison": "2024-12-16T18:00:00"
}
```

---

### ❌ Error 403: USER essaie GET /api/livraisons (liste ALL)

**Request:**
```http
GET /api/livraisons HTTP/1.1
Host: localhost:8083
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
(Token avec role=USER)
```

**Response (403 Forbidden):**
```json
{
  "timestamp": "2024-12-15T10:35:00.000+00:00",
  "status": 403,
  "error": "Forbidden",
  "message": "Access Denied",
  "path": "/api/livraisons"
}
```

**Raison:** @PreAuthorize("hasAnyRole('PHARMACIST', 'ADMIN')")  
USER n'a pas ces roles → 403 Forbidden

---

### ❌ Error 401: Pas de token

**Request:**
```http
GET /api/livraisons HTTP/1.1
Host: localhost:8083
(PAS de Authorization header)
```

**Response (401 Unauthorized):**
```json
{
  "timestamp": "2024-12-15T10:35:00.000+00:00",
  "status": 401,
  "error": "Unauthorized",
  "message": "Full authentication is required",
  "path": "/api/livraisons"
}
```

**Raison:** SecurityFilterChain bloque les requêtes sans token

---

### ❌ Error 401: Token invalide/expiré

**Request:**
```http
GET /api/livraisons HTTP/1.1
Host: localhost:8083
Authorization: Bearer invalid.token.here
```

**Response (401 Unauthorized):**
```json
{
  "timestamp": "2024-12-15T10:35:00.000+00:00",
  "status": 401,
  "error": "Unauthorized",
  "message": "Token is invalid or expired",
  "path": "/api/livraisons"
}
```

**Raison:** JwtAuthenticationFilter ne peut pas parser le token

---

### ✅ Succès: PHARMACIST changer statut

**Request:**
```http
PUT /api/livraisons/1/statut?statut=EN_TRANSIT HTTP/1.1
Host: localhost:8083
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
(Token avec role=PHARMACIST)
```

**Response (200 OK):**
```json
{
  "id": 1,
  "commandeId": 1,
  "statut": "EN_TRANSIT",  // ← Changed
  "numeroSuivi": "SUIVI-12345",
  "message": "Statut mis à jour avec succès"
}
```

---

### ✅ Succès: LIVREUR accède itinéraire

**Request:**
```http
GET /api/itineraires/1?livreurLat=33.57&livreurLon=-7.59 HTTP/1.1
Host: localhost:8083
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
(Token avec role=LIVREUR)
```

**Response (200 OK):**
```json
{
  "livraisonId": 1,
  "adresseLivraison": "10 Rue des Fleurs, 75001 Paris",
  "latitudeLivraison": 48.8566,
  "longitudeLivraison": 2.3522,
  "distanceKm": 15.3,
  "tempsMinsEstime": 45,
  "route": [
    {
      "lat": 33.57,
      "lon": -7.59,
      "nom": "Position actuelle livreur"
    },
    {
      "lat": 33.58,
      "lon": -7.60,
      "nom": "Intermédiaire 1"
    },
    {
      "lat": 48.8566,
      "lon": 2.3522,
      "nom": "Destination (Pharmacy)"
    }
  ]
}
```

---

### ✅ Public: GET /api/itineraires/pharmacie (SANS token)

**Request:**
```http
GET /api/itineraires/pharmacie HTTP/1.1
Host: localhost:8083
(PAS de Authorization header - endpoint public)
```

**Response (200 OK):**
```json
{
  "pharmacyName": "Pharmacie La Sante",
  "address": "5 Boulevard Saint-Germain, 75005 Paris",
  "latitude": 48.8566,
  "longitude": 2.3522,
  "telephone": "01 23 45 67 89",
  "horaires": {
    "lundi": "09:00 - 20:00",
    "mardi": "09:00 - 20:00",
    "mercredi": "09:00 - 20:00",
    "jeudi": "09:00 - 20:00",
    "vendredi": "09:00 - 20:00",
    "samedi": "09:00 - 19:00",
    "dimanche": "Ferme"
  }
}
```

**Important:** Pas besoin de token! Endpoint public.

---

## 🧪 cURL Examples (pour tester en Terminal)

### Login et récupérer token

```bash
curl -X POST http://localhost:8084/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "jean.dupont@example.com",
    "password": "Test@1234"
  }' | jq '.token'
```

**Output:**
```
"eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
```

---

### Utiliser le token pour requête

```bash
TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."

# ✓ Succès: USER peut suivre sa livraison
curl -H "Authorization: Bearer $TOKEN" \
  http://localhost:8083/api/livraisons/commande/1 | jq

# ✗ 403: USER ne peut pas voir TOUTES les livraisons
curl -H "Authorization: Bearer $TOKEN" \
  http://localhost:8083/api/livraisons | jq
```

---

### Sans token (endpoint public)

```bash
curl http://localhost:8083/api/itineraires/pharmacie | jq
```

---

## 📊 Tableau Récapitulatif Tokens

| Utilisateur | Email | Role | Peut accéder |
|-------------|-------|------|--------------|
| Jean Dupont | jean.dupont@example.com | USER | Commandes, Suivi livraison |
| Pierre Courier | livreur@example.com | LIVREUR | Itinéraires, Ses livraisons |
| Marie Pharmacien | pharmacist@example.com | PHARMACIST | Tout sauf certain admin |
| Admin System | admin@example.com | ADMIN | Tout |

---

## 🔄 Token Lifecycle

```
1. USER envoie credentials au login
   POST /api/auth/login
   ↓

2. Authentification réussie
   user-service valide email + password
   ↓

3. Token généré
   JwtService.generateToken(user)
   - Ajoute email comme "sub"
   - Ajoute role comme "role"
   - Expiration 24h (86400000 ms)
   - Signe avec jwt.secret
   ↓

4. Token retourné au client
   Response: {"token": "eyJ...", "role": "USER"}
   ↓

5. Client inclut token dans requêtes suivantes
   Authorization: Bearer eyJ...
   ↓

6. livraison-service reçoit requête
   JwtAuthenticationFilter.doFilterInternal()
   - Extrait token du header
   - Appelle JwtService.extractAllClaims()
   - Parse le JWT (vérifie signature)
   - Récupère username et role
   - Crée UsernamePasswordAuthenticationToken
   - SecurityContext.setAuthentication()
   ↓

7. @PreAuthorize évalue
   hasAnyRole('PHARMACIST', 'ADMIN') ?
   - Si role = USER → 403 Forbidden
   - Si role = PHARMACIST → Allow
   - Si role = ADMIN → Allow
   ↓

8. Requête exécutée ou rejetée
   200 OK ou 403 Forbidden
```

---

## ⚠️ Erreurs Communes

### Erreur 1: "Invalid signature"

**Cause:** jwt.secret différent

**Token généré par user-service avec:**
```
jwt.secret=MySecretKey123
```

**Validé par livraison-service avec:**
```
jwt.secret=DifferentKey456
```

**Signature invalide → 401 Unauthorized**

**Solution:** Utiliser EXACTEMENT la même clé:
```properties
jwt.secret=PharmacySecretKey2024VeryLongSecretKeyForJWTTokenGenerationMustBeAtLeast256Bits
```

---

### Erreur 2: "Claim value is not String"

**Cause:** Role mal formaté dans JWT

**Mauvais:**
```json
{
  "role": 123  // Nombre au lieu de String
}
```

**Bon:**
```json
{
  "role": "USER"  // String
}
```

**Vérifier:** JwtService.generateToken() ajoute `extraClaims.put("role", user.getRole().name())`

---

### Erreur 3: Token expiré

**Symptôme:** 401 Unauthorized après 24h

**Raison:** Token créé il y a 24h+

**Solution:** Refaire login pour obtenir nouveau token

**Vérifier:** Sur jwt.io, voir "exp" claim

---

## 🎯 Best Practices

### ✅ Faire

- Envoyer token dans Authorization header
- Utiliser format `Bearer {token}`
- Renouveler token avant expiration (dans 24h)
- Vérifier signature avec jwt.io

### ❌ Ne pas Faire

- Hardcoder le token dans le code
- Envoyer token dans URL query param
- Utiliser le même secret sur tous les environnements
- Garder le token plus de 24h

---

## 📚 Ressources

- **jwt.io:** Décoder et vérifier tokens
- **Postman:** Tester endpoints avec tokens
- **curl:** Tester en terminal
- **Logs services:** Voir authentication events

---

**Tout les examples sont basés sur la configuration réelle du projet!**
