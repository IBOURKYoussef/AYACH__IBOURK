# 🚀 Guide Rapide - Test Sécurité avec Postman

**Date:** 15 Décembre 2024  
**Collection:** Pharmacy_Auth_Testing.postman_collection.json

---

## 📥 Installation

### 1. Importer la Collection dans Postman

```
1. Ouvrir Postman (https://www.postman.com/downloads/)
2. File → Import
3. Sélectionner: D:\Downoalds\online-pharmacy\Pharmacy_Auth_Testing.postman_collection.json
4. Cliquer "Import"
```

### 2. Vérifier les Variables

La collection contient 4 variables pour les tokens:

```
token_user       = ""  (sera rempli après login USER)
token_livreur    = ""  (sera rempli après login LIVREUR)
token_pharmacist = ""  (sera rempli après login PHARMACIST)
token_admin      = ""  (sera rempli après login ADMIN)
```

Pour les voir/éditer:
```
1. Cliquer sur "Pharmacy_Auth_Testing" (nom collection)
2. Onglet "Variables"
3. Voir et modifier les valeurs
```

---

## ⚙️ Configuration des Services

Avant de tester, démarrer les 3 services en parallèle:

```bash
# Terminal 1 - Eureka (Service Registry)
cd D:\Downoalds\online-pharmacy\eureka-server
mvn spring-boot:run
# URL: http://localhost:8761

# Terminal 2 - User Service (Authentication)
cd D:\Downoalds\online-pharmacy\user-service
mvn spring-boot:run
# URL: http://localhost:8084

# Terminal 3 - Commande Service (Orders)
cd D:\Downoalds\online-pharmacy\commande-service
mvn spring-boot:run
# URL: http://localhost:8081

# Terminal 4 - Livraison Service (Delivery)
cd D:\Downoalds\online-pharmacy\livraison-service
mvn spring-boot:run
# URL: http://localhost:8083
```

---

## 🔐 Flux d'Authentification Complet

### Étape 1: Créer les Comptes (UNE FOIS)

Exécuter dans cet ordre dans Postman:

#### 1.1 Register - ADMIN (CRITIQUE - Faire EN PREMIER)

```
Folder: 1. AUTHENTIFICATION (PUBLIC)
Request: Register - ADMIN
```

**Body:**
```json
{
  "prenom": "Admin",
  "nom": "System",
  "email": "admin@example.com",
  "password": "Admin@1234",
  "telephone": "0601000001",
  "role": "ADMIN"
}
```

**Response:** 201 Created
```json
{
  "id": 1,
  "email": "admin@example.com",
  "role": "ADMIN"
}
```

---

#### 1.2 Register - USER

```
Folder: 1. AUTHENTIFICATION (PUBLIC)
Request: Register - USER (Client)
```

**Body:**
```json
{
  "prenom": "Jean",
  "nom": "Dupont",
  "email": "jean.dupont@example.com",
  "password": "Test@1234",
  "telephone": "0600000001"
}
```

**Response:** 201 Created

---

#### 1.3 Register - PHARMACIST

```
Folder: 1. AUTHENTIFICATION (PUBLIC)
Request: Register - PHARMACIST (créer manuellement)
```

**Body:**
```json
{
  "prenom": "Marie",
  "nom": "Pharmacien",
  "email": "pharmacist@example.com",
  "password": "Test@1234",
  "telephone": "0602000001",
  "role": "PHARMACIST"
}
```

---

#### 1.4 Register - LIVREUR

```
Folder: 1. AUTHENTIFICATION (PUBLIC)
Request: Register - LIVREUR
```

**Body:**
```json
{
  "prenom": "Pierre",
  "nom": "Courier",
  "email": "livreur@example.com",
  "password": "Test@1234",
  "telephone": "0603000001"
}
```

---

### Étape 2: Login et Récupérer les Tokens

Pour CHAQUE utilisateur, faire login et copier le token dans les variables.

#### 2.1 Login ADMIN

```
POST http://localhost:8084/api/auth/login
```

**Body:**
```json
{
  "email": "admin@example.com",
  "password": "Admin@1234"
}
```

**Response:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJhZG1pbkBleGFtcGxlLmNvbSIsInJvbGUiOiJBRE1JTiIsImlhdCI6MTczNDI5NzM2MCwiZXhwIjoxNzM0MzgzNzYwfQ.abcd1234...",
  "type": "Bearer",
  "id": 1,
  "email": "admin@example.com",
  "role": "ADMIN"
}
```

**ACTION:** Copier le token dans collection variables: `token_admin`

---

#### 2.2 Login USER

```
POST http://localhost:8084/api/auth/login
```

**Body:**
```json
{
  "email": "jean.dupont@example.com",
  "password": "Test@1234"
}
```

**ACTION:** Copier token dans `token_user`

---

#### 2.3 Login PHARMACIST

**Body:**
```json
{
  "email": "pharmacist@example.com",
  "password": "Test@1234"
}
```

**ACTION:** Copier token dans `token_pharmacist`

---

#### 2.4 Login LIVREUR

**Body:**
```json
{
  "email": "livreur@example.com",
  "password": "Test@1234"
}
```

**ACTION:** Copier token dans `token_livreur`

---

## ✅ Tests d'Autorisation

Une fois les tokens en place, tester chaque endpoint:

### Test 1: USER accède ses endpoints

#### 1.1 USER crée une commande ✓

```
POST http://localhost:8081/api/commandes
Header: Authorization: Bearer {{token_user}}
```

**Résultat:** ✅ 200 OK

---

#### 1.2 USER essaie voir TOUTES les commandes ✗

```
GET http://localhost:8081/api/commandes
Header: Authorization: Bearer {{token_user}}
```

**Résultat:** ❌ 403 Forbidden  
**Raison:** USER n'a pas role PHARMACIST/ADMIN

---

#### 1.3 USER suit sa livraison ✓

```
GET http://localhost:8083/api/livraisons/commande/1
Header: Authorization: Bearer {{token_user}}
```

**Résultat:** ✅ 200 OK

---

### Test 2: LIVREUR accède ses endpoints

#### 2.1 LIVREUR voit ses livraisons ✓

```
GET http://localhost:8083/api/livraisons/1
Header: Authorization: Bearer {{token_livreur}}
```

**Résultat:** ✅ 200 OK

---

#### 2.2 LIVREUR essaie voir TOUTES les livraisons ✗

```
GET http://localhost:8083/api/livraisons
Header: Authorization: Bearer {{token_livreur}}
```

**Résultat:** ❌ 403 Forbidden  
**Raison:** LIVREUR n'a pas role PHARMACIST/ADMIN

---

#### 2.3 LIVREUR accède itinéraire ✓

```
GET http://localhost:8083/api/itineraires/1?livreurLat=33.57&livreurLon=-7.59
Header: Authorization: Bearer {{token_livreur}}
```

**Résultat:** ✅ 200 OK

---

### Test 3: PHARMACIST accède ses endpoints

#### 3.1 PHARMACIST voit TOUTES les commandes ✓

```
GET http://localhost:8081/api/commandes
Header: Authorization: Bearer {{token_pharmacist}}
```

**Résultat:** ✅ 200 OK

---

#### 3.2 PHARMACIST assigne un livreur ✓

```
PUT http://localhost:8083/api/livraisons/1/livreur
Header: Authorization: Bearer {{token_pharmacist}}
```

**Résultat:** ✅ 200 OK

---

### Test 4: ADMIN accède tout

#### 4.1 ADMIN voit tout ✓

```
GET http://localhost:8083/api/livraisons
Header: Authorization: Bearer {{token_admin}}
```

**Résultat:** ✅ 200 OK

---

### Test 5: Endpoints Publics (SANS TOKEN)

#### 5.1 Position pharmacie (PUBLIC) ✓

```
GET http://localhost:8083/api/itineraires/pharmacie
(PAS de Authorization header)
```

**Résultat:** ✅ 200 OK

---

### Test 6: Erreurs Communs

#### 6.1 Pas de token ✗

```
GET http://localhost:8084/api/livreurs/available
(Pas d'Authorization header)
```

**Résultat:** ❌ 401 Unauthorized

---

#### 6.2 Token invalide ✗

```
GET http://localhost:8084/api/livreurs/available
Header: Authorization: Bearer invalid_token_xyz
```

**Résultat:** ❌ 401 Unauthorized

---

#### 6.3 Token expiré (24h+) ✗

```
Attendre 24h avec le même token
```

**Résultat:** ❌ 401 Unauthorized  
**Solution:** Refaire login

---

## 🔍 Decoder le JWT pour Vérifier le Role

Pour vérifier que le token contient le bon role:

1. Aller sur: https://jwt.io/
2. Coller le token dans "Encoded"
3. Voir les claims:

```json
{
  "sub": "admin@example.com",
  "role": "ADMIN",  // ← Le role est ici!
  "iat": 1734297360,
  "exp": 1734383760
}
```

---

## 📊 Résumé des Autorisations

```
Endpoint                          USER  LIVREUR  PHARMACIST  ADMIN
────────────────────────────────────────────────────────────────
POST /api/commandes               ✓     ✗        ✓           ✓
GET /api/commandes                ✗     ✗        ✓           ✓
GET /api/livraisons               ✗     ✗        ✓           ✓
GET /api/livraisons/{id}          ✗     ✓        ✓           ✓
GET /api/livraisons/commande/{id} ✓     ✓        ✓           ✓
PUT /api/livraisons/statut        ✗     ✗        ✓           ✓
GET /api/itineraires/{id}         ✗     ✓        ✓           ✓
GET /api/itineraires/pharmacie    ✓     ✓        ✓           ✓  (public)
```

---

## 🐛 Troubleshooting

### Erreur: "Email ou mot de passe incorrect"

**Cause:** L'utilisateur n'existe pas en base de données

**Solutions:**
1. Vérifier que Register a été exécuté AVANT login
2. Vérifier les emails sont EXACTEMENT les mêmes
3. Vérifier les passwords sont EXACTEMENT les mêmes
4. Vérifier la base de données H2: `data/userdb.mv.db` existe

---

### Erreur: "Invalid signature"

**Cause:** jwt.secret différent entre services

**Solutions:**
1. Vérifier user-service/src/main/resources/application.properties:
   ```
   jwt.secret=PharmacySecretKey2024VeryLongSecretKeyForJWTTokenGenerationMustBeAtLeast256Bits
   ```
2. Vérifier commande-service et livraison-service ont LA MÊME clé
3. Redémarrer les services

---

### Erreur: "401 Unauthorized" partout

**Cause:** Token pas inclus ou mal formaté

**Vérifier:**
1. Header format: `Authorization: Bearer {token}`
2. `Bearer ` avec espace (pas `BearerToken`)
3. Token pas vide
4. Token pas expiré (checker sur jwt.io)

---

### Erreur: "403 Forbidden" sur un endpoint autorisé

**Cause:** Role insuffisant

**Vérifier:**
1. Decoder le token sur jwt.io
2. Voir le "role" claim
3. Vérifier qu'il match la liste @PreAuthorize

Exemple:
```
Endpoint: @PreAuthorize("hasAnyRole('PHARMACIST', 'ADMIN')")
Token role: "USER"
Résultat: 403 Forbidden
Solution: Utiliser token_pharmacist ou token_admin
```

---

## 📞 Support

Pour plus de détails, voir:
- `VERIFICATION_SECURITE_COMPLETE.md` - Documentation complète
- `LIVRAISON_SECURITE.md` - Sécurité service livraison
- `POSTMAN_QUICK_START.md` - Guide complet Postman

---

**Bon testing! 🎉**
