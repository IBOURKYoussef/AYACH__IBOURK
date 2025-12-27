# 🚚 Scénario de Test Complet - Fonctionnalité Livreur

## 📋 Résumé des Corrections Apportées

### 1. ✅ Backend - Créé le contrôleur `LivreurLivraisonController`
- **Fichier**: `livraison-service/src/main/java/com/pharmacy/livraison/controller/LivreurLivraisonController.java`
- **Endpoints créés**:
  - `GET /api/livraisons-livreur/mes-livraisons` - Récupère les livraisons d'un livreur
  - `GET /api/livraisons-livreur/en-cours` - Récupère les livraisons en cours
  - `GET /api/livraisons-livreur` - Récupère toutes les livraisons

### 2. ✅ Frontend - Corrections TypeScript
- **Fichier**: `frontend/src/app/components/livreur-dashboard/livreur-dashboard.component.ts`
  - Remplacé les statuts invalides `'EN_COURS'` → `'EN_TRANSIT'`
  - Remplacé les statuts invalides `'ECHOUEE'` → `'ECHEC'`
  - Mis à jour les couleurs des statuts

- **Fichier**: `frontend/src/app/components/livreur-map/livreur-map.component.ts`
  - Corrigé l'accès aux propriétés de coordonnées (latitude/longitude)
  - Ajouté la rétro-compatibilité avec les anciens noms

### 3. ✅ Modèles
- Le modèle `Livraison` backend a les propriétés `latitude` et `longitude`
- Le modèle TypeScript frontend a toutes les propriétés nécessaires avec les alias

---

## 🚀 Guide de Test - Étapes à Suivre

### **PHASE 1: Préparation**

#### Étape 1.1 - Démarrer tous les services
```bash
# Terminal 1 - Eureka Server
cd eureka-server
./mvnw spring-boot:run

# Terminal 2 - API Gateway
cd api-gateway
./mvnw spring-boot:run

# Terminal 3 - User Service
cd user-service
./mvnw spring-boot:run

# Terminal 4 - Livraison Service
cd livraison-service
./mvnw spring-boot:run

# Terminal 5 - Produit Service
cd produit-service
./mvnw spring-boot:run

# Terminal 6 - Frontend
cd frontend
npm install
npm start
```

#### Étape 1.2 - Attendre que tous les services soient prêts
- ✅ Eureka: http://localhost:8761
- ✅ Gateway: http://localhost:8080
- ✅ Frontend: http://localhost:4200

---

### **PHASE 2: Test de l'Authentification Livreur**

#### Étape 2.1 - S'enregistrer en tant que Livreur (Frontend)
1. Ouvrez http://localhost:4200/login
2. Cliquez sur l'onglet **"S'inscrire"**
3. Remplissez le formulaire:
   - **Prénom**: Jean
   - **Nom**: Dupont
   - **Email**: livreur@pharmacy.com
   - **Mot de passe**: SecurePass123!
   - **Téléphone**: +212612345678
4. Cliquez sur **"S'inscrire en tant que Livreur"**
5. ✅ Vous devriez être redirigé vers le dashboard livreur

**OU utilisez le script de test automatisé**:
```powershell
cd D:\Downoalds\online-pharmacy
.\test-livreur-complet.ps1
```

---

### **PHASE 3: Test du Dashboard Livreur**

#### Étape 3.1 - Accéder au Dashboard
1. Après connexion, cliquez sur **"🚚 Mes Livraisons"** dans la barre de navigation
2. Vous devriez voir:
   - **Liste de livraisons** (au départ vide si aucune commande n'a été placée)
   - **Filtres de statut**: TOUS, EN_ATTENTE, EN_TRANSIT, LIVREE, ECHEC
   - **Statut du livreur**: DISPONIBLE / OCCUPE
   - **Position GPS**: Mise à jour en temps réel

#### Étape 3.2 - Attendre des livraisons
Pour voir des livraisons, vous devez:
1. **Créer un compte CLIENT** (si ce n'est pas fait)
2. **Commander des produits** (ajouter au panier → Checkout)
3. **Confirmer la commande**
4. Le système créera automatiquement une **livraison** associée

---

### **PHASE 4: Test de la Carte et de la Navigation**

#### Étape 4.1 - Créer une Livraison (en tant que Client)
1. Déconnectez-vous (si connecté en tant que livreur)
2. Connectez-vous en tant que **CLIENT** (ou créez un compte)
   - Email: `client@pharmacy.com`
   - Mot de passe: `ClientPass123!`
3. Allez à **"Produits"** → Ajoutez un produit au panier
4. Cliquez sur **"Panier"** → **"Passer la commande"**
5. Remplissez l'adresse de livraison et validez
6. ✅ Une livraison devrait être créée

#### Étape 4.2 - Voir les Livraisons en tant que Livreur
1. Déconnectez-vous
2. Reconnectez-vous en tant que **LIVREUR**
   - Email: `livreur@pharmacy.com`
   - Mot de passe: `SecurePass123!`
3. Allez à **"🚚 Mes Livraisons"**
4. ✅ Vous devriez voir la livraison créée (statut: EN_ATTENTE)

#### Étape 4.3 - Tester la Carte
1. Cliquez sur une livraison dans la liste
2. Cliquez sur **"🗺️ Voir sur la carte"**
3. ✅ La carte devrait s'afficher avec:
   - **Marqueur vert** 🏥 = Pharmacie (centre)
   - **Marqueur rouge** 📦 = Client (destination)
   - **Marqueur bleu** 📍 = Votre position (GPS)
   - **Ligne pointillée** = Itinéraire

#### Étape 4.4 - Tester la Navigation sur la Carte
- Cliquez sur **"🏥 Pharmacie"** → Centre sur la pharmacie
- Cliquez sur **"📍 Vous"** → Centre sur votre position
- Cliquez sur **"📦 Client"** → Centre sur la destination
- Cliquez sur **"📍 Voir tout"** → Zoom sur tous les points

---

### **PHASE 5: Test des Actions Livreur**

#### Étape 5.1 - Changer le Statut d'une Livraison
Depuis le dashboard:

1. **Démarrer la livraison**:
   - Cliquez sur une livraison (EN_ATTENTE)
   - Cliquez sur **"▶️ Démarrer"**
   - ✅ Le statut change à EN_TRANSIT
   - ✅ Votre statut change à OCCUPE

2. **Terminer la livraison**:
   - Cliquez sur **"✅ Terminer"**
   - ✅ Le statut change à LIVREE
   - ✅ Votre statut revient à DISPONIBLE

3. **Marquer comme échouée**:
   - Cliquez sur une livraison (EN_TRANSIT ou EN_ATTENTE)
   - Cliquez sur **"❌ Échoué"**
   - ✅ Le statut change à ECHEC

#### Étape 5.2 - Filtrer par Statut
1. Utilisez les boutons de filtre: **TOUS**, **EN_ATTENTE**, **EN_TRANSIT**, **LIVREE**, **ECHEC**
2. ✅ La liste devrait se mettre à jour

---

### **PHASE 6: Test des Endpoints API**

#### Étape 6.1 - Exécuter le Script de Test Automatisé
```powershell
cd D:\Downoalds\online-pharmacy
.\test-livreur-complet.ps1
```

Cela testera:
- ✅ Inscription/Connexion livreur
- ✅ Récupération des livraisons
- ✅ Récupération des livraisons en cours
- ✅ Accès à une livraison spécifique
- ✅ Mise à jour du statut

#### Étape 6.2 - Tester Manuellement (Optionnel)
```powershell
# Variables
$token = "votre_token_jwt_ici"
$livreurNom = "Jean Dupont"

# Test 1: Mes livraisons
curl -H "Authorization: Bearer $token" `
  "http://localhost:8080/api/livraisons-livreur/mes-livraisons?livreur=$livreurNom"

# Test 2: Livraisons en cours
curl -H "Authorization: Bearer $token" `
  "http://localhost:8080/api/livraisons-livreur/en-cours?livreur=$livreurNom"

# Test 3: Détail d'une livraison
curl -H "Authorization: Bearer $token" `
  "http://localhost:8080/api/livraisons/1"

# Test 4: Mettre à jour le statut
curl -X PUT `
  -H "Authorization: Bearer $token" `
  "http://localhost:8080/api/livraisons/1/statut?statut=EN_TRANSIT"
```

---

## ✅ Checklist de Vérification

### Authentification
- [ ] Inscription livreur réussit
- [ ] Connexion livreur réussit
- [ ] Token JWT est stocké et envoyé dans les requêtes
- [ ] Rôle LIVREUR est correctement assigné

### Dashboard
- [ ] Les livraisons s'affichent
- [ ] Les filtres fonctionnent
- [ ] Les actions (Démarrer, Terminer, Échoué) mettent à jour le statut
- [ ] Le statut du livreur change (DISPONIBLE ↔ OCCUPE)

### Carte
- [ ] La carte s'affiche
- [ ] Les marqueurs (pharmacie, client, livreur) s'affichent
- [ ] L'itinéraire s'affiche
- [ ] Les boutons de zoom fonctionnent
- [ ] Les coordonnées GPS se mettent à jour

### Endpoints API
- [ ] GET `/api/livraisons-livreur/mes-livraisons` retourne les livraisons
- [ ] GET `/api/livraisons-livreur/en-cours` retourne les livraisons en transit
- [ ] PUT `/api/livraisons/{id}/statut` met à jour le statut
- [ ] Les erreurs 403 (non autorisé) sont correctement gérées

---

## 🐛 Troubleshooting

### Problème: "Aucune livraison trouvée"
**Solution**:
1. Assurez-vous qu'une commande a été créée en tant que client
2. Vérifiez que la livraison a été créée automatiquement
3. Vérifiez la base de données: `SELECT * FROM livraison;`

### Problème: "Erreur 401 Unauthorized"
**Solution**:
1. Vérifiez que le token JWT est présent dans le header `Authorization`
2. Vérifiez que le token n'est pas expiré
3. Reconnectez-vous pour obtenir un nouveau token

### Problème: "Erreur 403 Forbidden"
**Solution**:
1. Vérifiez que l'utilisateur a le rôle LIVREUR
2. Vérifiez les annotations `@PreAuthorize` dans les contrôleurs
3. Vérifiez que la sécurité Spring est correctement configurée

### Problème: "La carte ne s'affiche pas"
**Solution**:
1. Vérifiez que la div `<div id="map">` existe dans le HTML
2. Vérifiez que Leaflet est chargé (scripts.js)
3. Vérifiez que les coordonnées lat/lon sont numériques
4. Ouvrez la console du navigateur pour les erreurs JavaScript

### Problème: "CORS Error"
**Solution**:
1. Vérifiez que `@CrossOrigin` est présent dans les contrôleurs
2. Vérifiez la configuration du proxy dans `proxy.conf.json`
3. Assurez-vous que le gateway ajoute les bons headers CORS

---

## 📞 Support

En cas de problème, consultez:
- 📖 [Documentation Authentification](AUTHENTICATION_TESTING_GUIDE.md)
- 📖 [Documentation Livraison](DELIVERY_SYSTEM_SETUP.md)
- 📖 [Documentation Sécurité](README_SECURITE.md)

---

**🎉 Vous êtes prêt à tester !**

