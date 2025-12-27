# 🔧 DIAGNOSTIC ET RÉSOLUTION - Services Backend

## ✅ État Détecté

✅ **API Gateway (port 8080)**: EN COURS D'EXÉCUTION
✅ **User Service (port 8081)**: EN COURS D'EXÉCUTION  
❌ **Endpoints**: Retournent 404

## 🔍 Problème Identifié

Les services sont en cours d'exécution MAIS:
1. ❌ Le user-service ne réagit pas aux appels `/api/auth/login`
2. ❌ Le gateway ne route pas correctement les requêtes
3. ❌ Les contrôleurs peuvent ne pas être correctement déployés

## 🔄 Solutions à Essayer

### **Option 1: Redémarrer le Service Complètement (Recommandé)**

```powershell
# 1. Tuer le user-service
taskkill /PID 6908 /F

# 2. Nettoyer et recompiler
cd D:\Downoalds\online-pharmacy\user-service
Remove-Item -Path "target" -Recurse -Force
.\mvnw clean compile spring-boot:run

# OU simplement relancer
.\mvnw spring-boot:run
```

### **Option 2: Relancer Tous les Services**

```powershell
# Terminal 1 - Eureka
cd D:\Downoalds\online-pharmacy\eureka-server
.\mvnw spring-boot:run

# Terminal 2 - API Gateway
cd D:\Downoalds\online-pharmacy\api-gateway
.\mvnw spring-boot:run

# Terminal 3 - User Service
cd D:\Downoalds\online-pharmacy\user-service
.\mvnw spring-boot:run

# Terminal 4 - Livraison Service
cd D:\Downoalds\online-pharmacy\livraison-service
.\mvnw spring-boot:run

# Terminal 5 - Produit Service
cd D:\Downoalds\online-pharmacy\produit-service
.\mvnw spring-boot:run

# Terminal 6 - Frontend
cd D:\Downoalds\online-pharmacy\frontend
npm install
npm start
```

### **Option 3: Vérifier les Logs**

Les services devraient afficher des logs dans les terminaux. Cherchez:
- ✅ `Netty started on port`
- ✅ `Started [ServiceName] in X seconds`
- ❌ `ERROR`, `FAILED`, `Exception`

### **Option 4: Vérifier la Configuration Eureka**

Allez à: http://localhost:8761

Vérifiez que:
- ✅ User-Service est enregistré
- ✅ Livraison-Service est enregistré
- ✅ API-Gateway est enregistré

## 📝 Résumé des Endpoints

Après le redémarrage, les endpoints devraient répondre:

| Endpoint | Méthode | Port | URL Complète |
|----------|---------|------|-------------|
| Register Livreur | POST | 8081 | http://localhost:8081/api/auth/register-livreur |
| Login | POST | 8081 | http://localhost:8081/api/auth/login |
| Mes Livraisons | GET | 8082 | http://localhost:8082/api/livraisons-livreur/mes-livraisons |
| Livraisons En Cours | GET | 8082 | http://localhost:8082/api/livraisons-livreur/en-cours |

**Via Gateway (préféré)**:
- POST /api/auth/register-livreur → http://localhost:8080/api/auth/register-livreur
- POST /api/auth/login → http://localhost:8080/api/auth/login
- GET /api/livraisons-livreur/mes-livraisons → http://localhost:8080/api/livraisons-livreur/mes-livraisons

## ✅ Après Redémarrage

1. Attendez 30 secondes que tous les services démarrent
2. Vérifiez Eureka: http://localhost:8761
3. Exécutez le test: `.\test-livreur-simple.ps1`
4. Ou testez manuellement: http://localhost:4200

## 🆘 Si ça ne Marche Toujours Pas

### Vérifier les Logs

```powershell
# Voir les processus Java en cours
Get-Process | Where-Object {$_.ProcessName -like "*java*"}

# Tuer tous les processus Java
Get-Process | Where-Object {$_.ProcessName -like "*java*"} | Stop-Process -Force
```

### Vérifier les Ports

```powershell
# Vérifier quels ports sont utilisés
netstat -ano | findstr LISTENING

# Ports attendus:
# 8761 = Eureka
# 8080 = API Gateway
# 8081 = User Service
# 8082 = Livraison Service
# 8083 = Produit Service
# 8084 = Commande Service
```

### Vérifier la Base de Données

```powershell
# Vérifier que les fichiers .db existent
ls D:\Downoalds\online-pharmacy\data\

# Fichiers attendus:
# - userdb.mv.db
# - livraisondb.mv.db
# - produitdb.mv.db
# - commandedb.mv.db
```

## 📋 Checklist de Redémarrage

- [ ] Tuer tous les processus Java
- [ ] Supprimer le dossier `target` (optionnel)
- [ ] Attendre 2 minutes
- [ ] Relancer tous les services
- [ ] Vérifier Eureka (http://localhost:8761)
- [ ] Vérifier que les 5 services sont "UP"
- [ ] Tester un endpoint
- [ ] Exécuter le script de test

## 🎯 Prochaines Étapes

Après que les services répondent correctement:

1. Exécutez: `.\test-livreur-simple.ps1`
2. Ouvrez: http://localhost:4200
3. Inscrivez-vous en tant que livreur
4. Testez le dashboard

---

**Besoin d'aide?** Consultez les logs dans le terminal où le service a été lancé.

