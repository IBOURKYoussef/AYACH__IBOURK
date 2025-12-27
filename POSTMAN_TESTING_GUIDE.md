# Guide Complet - Test avec Postman

## 📥 Installation et Import

### Etape 1: Installer Postman
1. Telecharger depuis [postman.com](https://www.postman.com/downloads/)
2. Installer l'application
3. Creer un compte (optionnel)

### Etape 2: Importer la Collection

1. Ouvrir Postman
2. Cliquer sur **File** > **Import** (ou Ctrl+O)
3. Aller au dossier: `d:\Downoalds\online-pharmacy\`
4. Selectionner le fichier: **Pharmacy_Auth_Testing.postman_collection.json**
5. Cliquer sur **Import**

Vous devez voir la collection "Online Pharmacy - Test Authentification par Role" apparaître dans le panneau de gauche.

---

## 🔑 Configuration des Variables Postman

La collection utilise des variables pour stocker les tokens d'authentification:
- `{{token_user}}` - Token pour rôle USER
- `{{token_livreur}}` - Token pour rôle LIVREUR
- `{{token_pharmacist}}` - Token pour rôle PHARMACIST
- `{{token_admin}}` - Token pour rôle ADMIN

### Comment configurer les variables:

1. Cliquer sur l'onglet **Variables** dans la collection
2. Pour chaque token, suivez les etapes ci-dessous pour le recuperer

---

## 🚀 Guide Etape par Etape - Test Complet

### ETAPE 1: Creer les utilisateurs de test

#### 1.1 Creer un USER (Client)

1. Ouvrir le dossier **1. AUTHENTIFICATION (PUBLIC)**
2. Cliquer sur la requete **Register - USER (Client)**
3. Verifier les donnees dans le **Body** (json)
4. Cliquer sur **Send**
5. Vous recevrez une reponse avec un **token** ressemblant a:
   ```json
   {
     "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
     "type": "Bearer",
     "id": 1,
     "email": "jean.dupont@example.com",
     "prenom": "Jean",
     "nom": "Dupont",
     "role": "USER",
     "message": "Inscription reussie"
   }
   ```

6. **Copier le token** (la longue chaine de caracteres apres "token": ")
7. Aller sur l'onglet **Variables** de la collection
8. Coller la valeur dans **token_user** (colonne **Current Value**)

#### 1.2 Creer un LIVREUR

1. Cliquer sur la requete **Register - LIVREUR**
2. Cliquer sur **Send**
3. Copier le token recu
4. Coller dans la variable **token_livreur**

#### 1.3 Login (Alternative pour recuperer un token)

Si vous avez deja un utilisateur:

1. Ouvrir **Login - USER**
2. Modifier l'email/password si necessaire
3. Cliquer **Send**
4. Copier le token recu
5. Mettre a jour la variable **token_user**

---

### ETAPE 2: Tester les endpoints par role

#### 2.1 Tester les LIVREURS (endpoints proteges)

**SUCCES esperus:**

1. **GET /api/livreurs/available** (PHARMACIST + ADMIN)
   - Cliquer sur la requete dans le dossier **2. LIVREURS**
   - Verifier que le header **Authorization** contient le token LIVREUR ou PHARMACIST
   - Cliquer **Send**
   - Status attendu: **200 OK**

2. **PUT /api/livreurs/{id}/position** (LIVREUR + ADMIN)
   - Ouvrir la requete
   - Remplacer `1` par l'ID du livreur (recupere lors de l'enregistrement)
   - Adapter les coordonnees GPS si necessaire
   - Cliquer **Send**
   - Status attendu: **200 OK**

3. **PUT /api/livreurs/{id}/statut** (LIVREUR + ADMIN)
   - Ouvrir la requete
   - Verifier que le statut est correct: `DISPONIBLE` ou `OCCUPE`
   - Cliquer **Send**
   - Status attendu: **200 OK**

**ERREURS attendues:**

1. Ouvrir **6. TEST ERREURS**
2. Cliquer sur **TEST: USER essaie GET /api/livreurs/available**
3. Cliquer **Send**
4. Status attendu: **403 Forbidden** (Acces Refuse)

#### 2.2 Tester les COMMANDES (endpoints proteges)

1. **POST /api/commandes** (USER + PHARMACIST + ADMIN)
   - Ouvrir dans le dossier **3. COMMANDES**
   - Adapter les donnees si necessaire
   - S'assurer que le header Authorization a le bon token
   - Cliquer **Send**
   - Status attendu: **201 Created**
   - Sauvegarder l'ID retourne pour les tests suivants

2. **GET /api/commandes** (PHARMACIST + ADMIN)
   - USER ne doit pas pouvoir acceder
   - Cliquer **Send** avec token USER
   - Status attendu: **403 Forbidden**
   - Changer le token par PHARMACIST
   - Cliquer **Send**
   - Status attendu: **200 OK**

#### 2.3 Tester les LIVRAISONS

1. **GET /api/livraisons/{id}** (LIVREUR + PHARMACIST + ADMIN)
   - Ouvrir la requete
   - Adapter l'ID si necessaire
   - Cliquer **Send**
   - Status attendu: **200 OK**

2. **GET /api/livraisons/commande/{commandeId}** (USER + LIVREUR + PHARMACIST + ADMIN)
   - Ouvrir la requete
   - Adapter l'ID de commande (utiliser celui cree plus tot)
   - Cliquer **Send**
   - Status attendu: **200 OK**

#### 2.4 Tester les ITINERAIRES

1. **GET /api/itineraires/{livraisonId}** (LIVREUR + PHARMACIST + ADMIN)
   - Ouvrir la requete
   - Adapter l'ID et les coordonnees si necessaire
   - Cliquer **Send**
   - Status attendu: **200 OK**

2. **GET /api/itineraires/pharmacie** (PUBLIC - pas d'authentification)
   - Ouvrir la requete
   - Remarquer qu'il n'y a pas de header Authorization
   - Cliquer **Send**
   - Status attendu: **200 OK**

---

## 📋 Tableau Recapitulatif - Resultats Attendus

| Endpoint | USER | LIVREUR | PHARMACIST | ADMIN | Notes |
|----------|------|---------|------------|-------|-------|
| POST /api/auth/register | ✓ | ✓ | ✓ | ✓ | Public |
| POST /api/auth/login | ✓ | ✓ | ✓ | ✓ | Public |
| GET /api/livreurs/available | ✗ (403) | ✗ (403) | ✓ (200) | ✓ (200) | Pharmacist/Admin only |
| POST /api/livreurs/register | ✗ (403) | ✗ (403) | ✗ (403) | ✓ (200) | Admin only |
| PUT /api/livreurs/{id}/position | ✗ (403) | ✓ (200) | ✗ (403) | ✓ (200) | Livreur/Admin |
| PUT /api/livreurs/{id}/statut | ✗ (403) | ✓ (200) | ✗ (403) | ✓ (200) | Livreur/Admin |
| POST /api/commandes | ✓ (200) | ✗ (403) | ✓ (200) | ✓ (200) | User/Pharmacist/Admin |
| GET /api/commandes | ✗ (403) | ✗ (403) | ✓ (200) | ✓ (200) | Pharmacist/Admin |
| PUT /api/commandes/{id}/statut | ✗ (403) | ✗ (403) | ✓ (200) | ✓ (200) | Pharmacist/Admin |
| GET /api/livraisons | ✗ (403) | ✗ (403) | ✓ (200) | ✓ (200) | Pharmacist/Admin |
| GET /api/livraisons/{id} | ✗ (403) | ✓ (200) | ✓ (200) | ✓ (200) | Livreur/Pharmacist/Admin |
| GET /api/livraisons/commande/{id} | ✓ (200) | ✓ (200) | ✓ (200) | ✓ (200) | User/Livreur/Pharmacist/Admin |
| GET /api/itineraires/{id} | ✗ (403) | ✓ (200) | ✓ (200) | ✓ (200) | Livreur/Pharmacist/Admin |
| GET /api/itineraires/pharmacie | ✓ (200) | ✓ (200) | ✓ (200) | ✓ (200) | Public |

**Legend:**
- ✓ = Acces autorise
- ✗ = Acces refuse

---

## 🔧 Astuces Postman

### 1. Utiliser les Scripts (Pre-request & Tests)

Vous pouvez ajouter des scripts pour automatiser l'extraction du token:

**Pre-request Script** pour Login:
```javascript
// Rien a faire pour l'authentification basique
```

**Tests (onglet Tests)** apres une requete Login:
```javascript
// Extraire le token de la reponse
var jsonData = pm.response.json();
// Sauvegarder dans la variable
pm.collectionVariables.set("token_user", jsonData.token);
```

### 2. Environnements Postman

Vous pouvez creer des environnements pour differents services:
- **Local** (localhost:8084, 8081, 8082...)
- **Development** (dev.pharmacy.com)
- **Production** (api.pharmacy.com)

### 3. Exporter les resultats

Pour documenter les tests:
1. Cliquer sur les 3 points (...) en haut a droite
2. Cliquer sur **Run collection**
3. Selectionner les requetes a tester
4. Cliquer **Run**
5. Les resultats s'affichent dans une nouvelle fenetre

---

## ⚠️ Troubleshooting

### Erreur 401 Unauthorized
**Cause:** Token manquant ou expire
**Solution:** 
- Verifier que le header Authorization est present
- Re-generer un token en creant un nouvel utilisateur

### Erreur 403 Forbidden
**Cause:** Rôle insuffisant pour acceder a la ressource
**Solution:**
- Verifier que le role de l'utilisateur autorise l'acces
- Utiliser un token d'un role superieur (ex: ADMIN)

### Erreur 404 Not Found
**Cause:** Ressource inexistante ou serveur arrête
**Solution:**
- Verifier que les services sont demarres (port 8081, 8082, 8084)
- Verifier l'ID dans l'URL

### Erreur 500 Internal Server Error
**Cause:** Erreur serveur
**Solution:**
- Verifier les logs du serveur
- S'assurer que toutes les donnees sont valides

---

## 📝 Exemple Complet - Scenario USER

### 1. Inscription
```
POST http://localhost:8084/api/auth/register
Body: {"prenom": "Jean", "nom": "Dupont", "email": "jean@example.com", "password": "Test@1234", "telephone": "0600000001"}
Response: 201 Created
Token: xxx...xxx
```

### 2. Creer une commande
```
POST http://localhost:8081/api/commandes
Header: Authorization: Bearer xxx...xxx
Body: {...commande...}
Response: 201 Created
CommandeId: 48
```

### 3. Consulter la livraison
```
GET http://localhost:8082/api/livraisons/commande/48
Header: Authorization: Bearer xxx...xxx
Response: 200 OK
```

### 4. Suivre l'itineraire
```
GET http://localhost:8082/api/itineraires/map/1
Header: Authorization: Bearer xxx...xxx
Response: 200 OK
```

---

## ✅ Checklist Finale

- [ ] Postman installe
- [ ] Collection importee
- [ ] Utilisateurs USER et LIVREUR crees
- [ ] Tokens recuperes et configures dans les variables
- [ ] Test d'acces reussi pour chaque role
- [ ] Test d'erreur 403 obtenu pour acces refuse
- [ ] Tous les endpoints testes avec les bons resultats

Vous etes maintenant pret a tester l'authentification par role !
