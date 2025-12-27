# 🚀 Guide Rapide - Test avec Postman

## ⚡ TL;DR (5 minutes)

### 1️⃣ Importer la Collection
- Ouvrir Postman
- **File** → **Import**
- Selectionner: `Pharmacy_Auth_Testing.postman_collection.json`

### 2️⃣ Creer les Utilisateurs
1. Aller dans **1. AUTHENTIFICATION (PUBLIC)**
2. Envoyer **Register - USER (Client)** → Copier le token → Coller dans `token_user`
3. Envoyer **Register - ADMIN** → Copier le token → Coller dans `token_admin`
4. Envoyer **Register - PHARMACIST** → Copier le token → Coller dans `token_pharmacist`
5. Envoyer **Register - LIVREUR** → Copier le token → Coller dans `token_livreur`

### 3️⃣ Tester les Endpoints
- **Reussi (200):** GET `/api/livreurs/available` avec token **ADMIN** ou **PHARMACIST**
- **Refuse (403):** GET `/api/livreurs/available` avec token **USER**
- **Pas auth (401):** Envoyer sans token

---

## 📥 Installation (Detaille)

### Etape 1: Telecharger Postman
👉 [https://www.postman.com/downloads/](https://www.postman.com/downloads/)

### Etape 2: Importer la Collection
```
1. Ouvrir Postman
2. Ctrl + O (ou File > Import)
3. Selectionner: Pharmacy_Auth_Testing.postman_collection.json
4. Attendre le chargement
```

### Etape 3: Voir les dossiers de la collection
```
1. AUTHENTIFICATION (PUBLIC)
   - Register - USER (Client)
   - Register - ADMIN         <-- A CREER EN PREMIER
   - Register - PHARMACIST    <-- Peut acceder aux livreurs
   - Register - LIVREUR
   - Login endpoints
2. LIVREURS - Endpoints Proteges
3. COMMANDES - Endpoints Proteges
4. LIVRAISONS - Endpoints Proteges
5. ITINERAIRES - Endpoints Proteges
6. TEST ERREURS - Acces Refuse (403)
```

---

## 🔑 Configuration des Variables (Important!)

**Les endpoints utiliseront les variables {{token_user}}, {{token_livreur}}, etc.**

### Comment faire:
1. Dans la collection, cliquer sur onglet **Variables**
2. Pour `token_user`:
   - Aller dans dossier **1. AUTHENTIFICATION**
   - Envoyer **Register - USER (Client)**
   - Copier le token de la reponse
   - Coller dans `token_user` (Current Value)
3. Repetez pour LIVREUR

### Exemple reponse Register:
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "email": "jean.dupont@example.com",
  "role": "USER"
}
```
👉 Copier toute la valeur apres `"token": "` et avant le `"`

---

## ✅ Test Rapide (3 requetes)

### Test 1: LOGIN et recuperer token
```
1. Cliquer: 1. AUTHENTIFICATION > Login - USER
2. Envoyer (Send)
3. Copier le token recu
4. Coller dans Collection Variables > token_user
```

### Test 2: ACCES AUTORISE
```
1. Cliquer: 4. LIVRAISONS > GET /api/livraisons/commande/{commandeId}
2. Token USER dans le header ✓
3. Envoyer
4. Resultat: 200 OK ✓
```

### Test 3: ACCES REFUSE
```
1. Cliquer: 6. TEST ERREURS > TEST: USER essaie GET /api/livreurs/available
2. Token USER dans le header
3. Envoyer
4. Resultat: 403 Forbidden ✓ (C'est normal, USER n'a pas les droits)
```

---

## 🗂️ Organisation de la Collection

```
Online Pharmacy - Test Authentification
├── 1. AUTHENTIFICATION (PUBLIC)
│   ├── Register - USER (Client)
│   ├── Register - LIVREUR
│   ├── Login - USER
│   └── Login - LIVREUR
│
├── 2. LIVREURS - Endpoints Proteges
│   ├── GET /api/livreurs/available (PHARMACIST + ADMIN)
│   ├── POST /api/livreurs/register (ADMIN)
│   ├── PUT /api/livreurs/{id}/position (LIVREUR + ADMIN)
│   └── PUT /api/livreurs/{id}/statut (LIVREUR + ADMIN)
│
├── 3. COMMANDES - Endpoints Proteges
│   ├── POST /api/commandes (USER + PHARMACIST + ADMIN)
│   ├── GET /api/commandes (PHARMACIST + ADMIN)
│   ├── GET /api/commandes/{id}
│   ├── GET /api/commandes/numero/{numero}
│   └── PUT /api/commandes/{id}/statut
│
├── 4. LIVRAISONS - Endpoints Proteges
│   ├── GET /api/livraisons
│   ├── GET /api/livraisons/{id}
│   ├── GET /api/livraisons/commande/{commandeId}
│   ├── GET /api/livraisons/suivi/{numero}
│   └── PUT /api/livraisons/{id}/statut
│
├── 5. ITINERAIRES - Endpoints Proteges
│   ├── GET /api/itineraires/{livraisonId}
│   ├── GET /api/itineraires/map/{livraisonId}
│   └── GET /api/itineraires/pharmacie (PUBLIC)
│
└── 6. TEST ERREURS - Acces Refuse (403)
    ├── TEST: USER essaie GET /api/livreurs/available
    ├── TEST: LIVREUR essaie GET /api/commandes
    └── TEST: Pas de token
```

---

## 🎯 Resultats Attendus

### ✅ Acces AUTORISE (200 OK)
```
GET /api/livraisons/commande/1
Header: Authorization: Bearer <token_user>
↓
200 OK
{
  "id": 1,
  "numeroSuivi": "SUIVI-123",
  ...
}
```

### ❌ Acces REFUSE (403 Forbidden)
```
GET /api/livreurs/available
Header: Authorization: Bearer <token_user>  (USER n'a pas les droits!)
↓
403 Forbidden
{
  "timestamp": "2025-12-15...",
  "status": 403,
  "error": "Forbidden"
}
```

### ❌ PAS D'AUTHENTIFICATION (401 Unauthorized)
```
GET /api/livreurs/available
Header: (aucun)
↓
401 Unauthorized
```

---

## 🔄 Workflow Complet - Scenario USER

### 1. Register
```
POST /api/auth/register
Body: {"prenom": "Jean", "nom": "Dupont", "email": "jean@example.com", ...}
✓ 201 Created
Token: xxx...
```

### 2. Creer une commande
```
POST /api/commandes
Header: Bearer xxx...
Body: {"clientNom": "Jean Dupont", "adresseLivraison": "...", ...}
✓ 201 Created
CommandeId: 48
```

### 3. Consulter sa commande
```
GET /api/commandes/48
Header: Bearer xxx...
✓ 200 OK
```

### 4. Consulter la livraison de sa commande
```
GET /api/livraisons/commande/48
Header: Bearer xxx...
✓ 200 OK
```

### 5. Suivre l'itineraire
```
GET /api/itineraires/map/1
Header: Bearer xxx...
✓ 200 OK
```

---

## 🛠️ Astuces Postman

### Copier-Coller le Token Rapidement
1. Envoyer **Login - USER**
2. Dans onglet **Body** de la reponse, cliquer sur le token
3. Ctrl+C pour copier
4. Aller sur **Variables**
5. Ctrl+V pour coller

### Personnaliser les URLs
- **localhost:8084** = user-service
- **localhost:8081** = commande-service
- **localhost:8082** = livraison-service

### Tester avec Different Token
1. Dans l'onglet **Headers** d'une requete
2. Modifier la valeur d'Authorization
3. Ou aller dans Collection Variables et changer

---

## 🐛 Problemes Courants

### "401 Unauthorized"
- ❌ Token manquant ou mauvais
- ✅ Verifier le header Authorization
- ✅ Re-generer le token

### "403 Forbidden"
- ❌ Role insuffisant
- ✅ C'est normal! Essayer avec un autre token
- ✅ USER ne peut pas acceder a /api/livreurs/available

### "500 Internal Server Error"
- ❌ Erreur serveur
- ✅ Verifier que les services sont demarres
- ✅ Verifier les logs du serveur

### "Cannot GET /api/..."
- ❌ Erreur dans l'URL
- ✅ Verifier le port (8081, 8082, 8084)
- ✅ Verifier que le service est demarrée

---

## 📋 Checklist de Test

- [ ] Collection importee dans Postman
- [ ] Utilisateur USER cree
- [ ] Token USER copie dans les variables
- [ ] Utilisateur LIVREUR cree
- [ ] Token LIVREUR copie dans les variables
- [ ] Test 1: POST /api/commandes (USER) = 201 ✓
- [ ] Test 2: GET /api/livreurs/available (USER) = 403 ✓
- [ ] Test 3: GET /api/livraisons (LIVREUR) = 403 ✓
- [ ] Test 4: GET /api/itineraires/pharmacie (pas auth) = 200 ✓
- [ ] Tous les tests passes !

---

## 🔗 Fichiers Associes

1. **Pharmacy_Auth_Testing.postman_collection.json** - Collection Postman a importer
2. **POSTMAN_TESTING_GUIDE.md** - Guide detaille (toutes les infos)
3. **CORRECTIONS_APPLIQUEES.md** - Detail des changements au code
4. **AUTHENTICATION_TESTING_GUIDE.md** - Documentation technique

---

## 💡 Besoin d'Aide?

Si ca ne marche pas:
1. Verifier que `user-service`, `commande-service`, `livraison-service` tournent
2. Verifier les ports: 8084, 8081, 8082
3. Lire [POSTMAN_TESTING_GUIDE.md](POSTMAN_TESTING_GUIDE.md) pour plus de details
4. Verifier que le token n'est pas expire

**Bonne chance! 🎉**
