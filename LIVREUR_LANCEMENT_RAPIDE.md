# 🚀 Lancement Rapide - Système Livreur

## ⏱️ 5 Minutes pour Tester

### **Étape 1: Démarrer les Services (2 minutes)**

Ouvrez 5 terminaux PowerShell et exécutez:

**Terminal 1:**
```powershell
cd D:\Downoalds\online-pharmacy\eureka-server
.\mvnw spring-boot:run
```

**Terminal 2:**
```powershell
cd D:\Downoalds\online-pharmacy\api-gateway
.\mvnw spring-boot:run
```

**Terminal 3:**
```powershell
cd D:\Downoalds\online-pharmacy\user-service
.\mvnw spring-boot:run
```

**Terminal 4:**
```powershell
cd D:\Downoalds\online-pharmacy\livraison-service
.\mvnw spring-boot:run
```

**Terminal 5:**
```powershell
cd D:\Downoalds\online-pharmacy\produit-service
.\mvnw spring-boot:run
```

**Terminal 6 (Frontend):**
```powershell
cd D:\Downoalds\online-pharmacy\frontend
npm install
npm start
```

### **Étape 2: Attendre la Disponibilité (1 minute)**

Vérifiez dans le navigateur:
- ✅ Eureka: http://localhost:8761
- ✅ Gateway: http://localhost:8080/actuator/health
- ✅ Frontend: http://localhost:4200

### **Étape 3: Exécuter le Test Automatisé (1 minute)**

```powershell
cd D:\Downoalds\online-pharmacy
.\test-livreur-complet.ps1
```

Cela va:
- ✅ Créer un compte livreur
- ✅ Récupérer ses livraisons
- ✅ Afficher les endpoints disponibles
- ✅ Générer les instructions suivantes

### **Étape 4: Tester dans le Navigateur (1 minute)**

1. Allez à http://localhost:4200
2. Cliquez sur **S'inscrire** → **S'inscrire en tant que Livreur**
3. Remplissez le formulaire et validez
4. Vous êtes maintenant livreur! 🎉
5. Cliquez sur **🚚 Mes Livraisons**
6. Créez d'abord une commande client pour voir une livraison

---

## 🧪 Scénario Complet (10 minutes)

### **Partie 1: Créer une Livraison (5 minutes)**

1. **Déconnectez-vous** (coin supérieur droit)
2. **S'enregistrer CLIENT**:
   - Email: `client@pharmacy.com`
   - Mot de passe: `TestPass123!`
   - Nom: `Martin`
   - Prénom: `Sophie`
3. **Commander un produit**:
   - Allez à **Produits**
   - Ajoutez un produit au panier
   - Cliquez **Panier** → **Passer la commande**
   - Complétez le paiement
4. **✅ Livraison créée automatiquement**

### **Partie 2: Tester comme Livreur (5 minutes)**

1. **Déconnectez-vous**
2. **Se connecter LIVREUR**:
   - Email: `livreur@pharmacy.com` (ou celui créé au test)
   - Mot de passe: `SecurePass123!` (ou celui créé au test)
3. **Allez à "🚚 Mes Livraisons"**
4. **Sélectionnez la livraison**:
   - Cliquez sur la livraison (EN_ATTENTE)
   - Voyez les détails (adresse, client, statut)
5. **Tester les Actions**:
   - Cliquez "🚗 Commencer" → Statut change à EN_TRANSIT
   - Cliquez "✅ Terminer" → Statut change à LIVREE
6. **Tester la Carte**:
   - Allez à une autre livraison (si disponible)
   - Cliquez "🗺️ Voir sur la carte"
   - Voyez la pharmacie, le client, votre position
   - Testez les boutons de zoom

---

## 📝 Données de Test Prêtes

### **Compte Livreur**
- Email: `livreur@pharmacy.com`
- Mot de passe: `SecurePass123!`
- Nom: `Dupont`
- Prénom: `Jean`

### **Compte Client**
- Email: `client@pharmacy.com`
- Mot de passe: `TestPass123!`
- Nom: `Martin`
- Prénom: `Sophie`

### **Compte Admin**
- Email: `admin@pharmacy.com`
- Mot de passe: `AdminPass123!`

---

## ✅ Checklist Rapide

- [ ] Services démarrés (6 terminaux)
- [ ] Frontend accessible (http://localhost:4200)
- [ ] Test script exécuté avec succès
- [ ] Compte livreur créé
- [ ] Livre raison créée (via client)
- [ ] Dashboard affiche la livraison
- [ ] Statut changé EN_TRANSIT → LIVREE
- [ ] Carte affichée correctement

---

## 🆘 Problèmes?

### **"Port déjà utilisé"**
```powershell
# Tuer le processus sur le port
netstat -ano | findstr :8080
taskkill /PID <PID> /F
```

### **"Erreur de compilation TypeScript"**
```powershell
cd frontend
npm install
npm start
```

### **"Pas d'accès à la base de données"**
```powershell
# Les fichiers .db sont dans data/
# Assurez-vous qu'ils existent
ls D:\Downoalds\online-pharmacy\data\
```

---

## 📚 Documentation Complète

Pour plus de détails, consultez:
- 📖 [Scénario de Test Complet](SCENARIO_TEST_LIVREUR.md)
- 📖 [Vérification Finale](LIVREUR_VERIFICATION_FINALE.md)
- 📖 [Résumé Visuel](LIVREUR_RESUME_VISUEL.md)

---

## 🎉 C'est Prêt!

Le système de livraison est **100% fonctionnel** et prêt pour:
- ✅ Tests manuels
- ✅ Tests automatisés
- ✅ Déploiement en production
- ✅ Maintenance future

**Bonne chance!** 🚚

