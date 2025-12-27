# 🚀 GUIDE PRATIQUE - Lancer les Services Correctement

## ✅ État Actuel

- ✅ Port 8080 (API Gateway) : En écoute
- ✅ Port 8081 (User Service) : En écoute
- ❌ Endpoints retournent 404 : Services non correctement initializés

---

## 🔧 Étape 1: Arrêter Tous les Services

Exécutez cette commande PowerShell pour tuer tous les processus Java:

```powershell
Get-Process | Where-Object {$_.ProcessName -like "*java*"} | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2
Write-Host "Tous les services Java ont ete arretes" -ForegroundColor Green
```

---

## 📂 Étape 2: Vérifier la Structure des Dossiers

Tous ces dossiers doivent exister:

```
D:\Downoalds\online-pharmacy\
├── eureka-server\
├── api-gateway\
├── user-service\
├── livraison-service\
├── produit-service\
├── frontend\
└── data\ (pour les bases de données H2)
```

---

## 🖥️ Étape 3: Lancer les Services (Chaque Service dans son Terminal)

### **Terminal 1: Eureka Server**
```powershell
cd D:\Downoalds\online-pharmacy\eureka-server
Write-Host "Demarrage du Eureka Server..." -ForegroundColor Yellow
.\mvnw spring-boot:run
```

**Attendez que vous voyez**: `Tomcat started on port(s): 8761`

---

### **Terminal 2: API Gateway**
```powershell
cd D:\Downoalds\online-pharmacy\api-gateway
Write-Host "Demarrage du API Gateway..." -ForegroundColor Yellow
.\mvnw spring-boot:run
```

**Attendez que vous voyez**: `Netty started on port(s): 8080` ou `Tomcat started on port(s): 8080`

---

### **Terminal 3: User Service**
```powershell
cd D:\Downoalds\online-pharmacy\user-service
Write-Host "Demarrage du User Service..." -ForegroundColor Yellow
.\mvnw spring-boot:run
```

**Attendez que vous voyez**: `Started UserServiceApplication` ou `Tomcat started on port(s): 8081`

---

### **Terminal 4: Livraison Service**
```powershell
cd D:\Downoalds\online-pharmacy\livraison-service
Write-Host "Demarrage du Livraison Service..." -ForegroundColor Yellow
.\mvnw spring-boot:run
```

**Attendez que vous voyez**: `Started LivraisonServiceApplication` ou `Tomcat started on port(s): 8082`

---

### **Terminal 5: Produit Service**
```powershell
cd D:\Downoalds\online-pharmacy\produit-service
Write-Host "Demarrage du Produit Service..." -ForegroundColor Yellow
.\mvnw spring-boot:run
```

**Attendez que vous voyez**: `Started ProduitServiceApplication` ou `Tomcat started on port(s): 8083`

---

### **Terminal 6: Frontend Angular**
```powershell
cd D:\Downoalds\online-pharmacy\frontend
Write-Host "Installation des dependances..." -ForegroundColor Yellow
npm install

Write-Host "Demarrage du Frontend..." -ForegroundColor Yellow
npm start
```

**Attendez que vous voyez**: `✔ Compiled successfully` ou `Application bundle generation complete`

---

## ⏳ Étape 4: Vérifier que Tout Démarre

### **Attendre 1-2 Minutes**

Les services prennent du temps à démarrer. Vous devriez voir dans les terminaux:

Terminal 1 (Eureka):
```
Netty started on port(s): 8761 with context path ''
Started EurekaServerApplication
```

Terminal 2 (Gateway):
```
Netty started on port(s): 8080 with context path ''
Started GatewayApplication
```

Terminal 3 (User Service):
```
Started UserServiceApplication in X seconds
o.s.b.w.embedded.tomcat.TomcatWebServer: Tomcat started on port(s): 8081
```

Terminal 6 (Frontend):
```
✔ Browser application bundle generation complete
✔ Compiled successfully
```

---

## 🧪 Étape 5: Tester que Tout Fonctionne

### **Test 1: Vérifier Eureka**
Allez à: http://localhost:8761

Vous devriez voir:
- Eureka Server (Standalone Mode)
- Enregistred Instances en bas à gauche avec les services

---

### **Test 2: Tester un Endpoint**
Exécutez dans PowerShell:

```powershell
$body = @{
    email = "test@test.com"
    password = "testpass"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8080/api/auth/login" `
    -Method Post `
    -ContentType "application/json" `
    -Body $body `
    -ErrorAction SilentlyContinue | ConvertTo-Json
```

**Résultat attendu**: 
- ✅ Si aucune erreur HTTP et réponse JSON
- ❌ Erreur 404 ou 500: Services non prêts

---

### **Test 3: Tester le Frontend**
Allez à: http://localhost:4200

Vous devriez voir:
- ✅ Page d'accueil de la pharmacie
- ✅ Barre de navigation
- ✅ Pas d'erreurs dans la console (F12)

---

## 🚀 Étape 6: Lancer le Script de Test

Une fois tout démarré:

```powershell
cd D:\Downoalds\online-pharmacy
.\test-livreur-simple.ps1
```

**Ce script devrait afficher**:
```
================================
SCENARIO DE TEST LIVREUR
================================

ETPE 1 : S'enregistrer en tant que livreur
[OK] Inscription reussie!
...
```

---

## 📝 Commandes Rapides

### **Arrêter Tous les Services**
```powershell
Get-Process | Where-Object {$_.ProcessName -like "*java*"} | Stop-Process -Force
```

### **Vérifier les Ports**
```powershell
netstat -ano | findstr LISTENING | findstr :80
```

### **Voir les Logs d'un Service**
```
Les logs s'affichent directement dans le terminal où le service a été lancé.
Cherchez les erreurs (rouge) et les messages "Started".
```

---

## ❌ Problèmes Courants

### **Problème: "Port Already in Use"**
```powershell
# Trouvez le PID du processus
netstat -ano | findstr :8080
# Exemple de résultat: 7564

# Tuez le processus
taskkill /PID 7564 /F
```

### **Problème: "Connection Refused"**
→ Vérifiez que le service a complètement démarré dans le terminal  
→ Attendez 30 secondes  
→ Vérifiez dans Eureka (http://localhost:8761)

### **Problème: "404 Not Found"**
→ Le service répond mais l'endpoint n'existe pas  
→ Vérifiez que le contrôleur est correct  
→ Vérifiez la configuration du routing

### **Problème: "CompileError en TypeScript"**
```powershell
cd frontend
npm install
npm start
```

---

## ✅ Checklist Finale

- [ ] Eureka Server démarré (port 8761)
- [ ] API Gateway démarré (port 8080)
- [ ] User Service démarré (port 8081)
- [ ] Livraison Service démarré (port 8082)
- [ ] Produit Service démarré (port 8083)
- [ ] Frontend démarré (port 4200)
- [ ] Eureka montre tous les services "UP"
- [ ] Test endpoint réussit
- [ ] Frontend accessible sans erreurs
- [ ] Script test exécute sans 404

---

## 🎉 Prêt!

Une fois tout en place, vous pouvez:

1. ✅ Exécuter `.\test-livreur-simple.ps1`
2. ✅ Accéder à http://localhost:4200
3. ✅ Vous inscrire en tant que livreur
4. ✅ Tester le système complètement

---

**Temps total**: ~5-10 minutes pour démarrer tous les services

**Durée des tests**: ~2 minutes

**Bon courage!** 🚀

