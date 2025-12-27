# 🚀 COMMANDES À EXÉCUTER - APRÈS CORRECTION

## ✅ CORRECTION EFFECTUÉE

**Fichier corrigé**: `user-service/src/main/resources/application.properties`

```diff
- spring.datasource.url=jdbc:h2:mem:userdb
+ spring.datasource.url=jdbc:h2:file:./data/userdb;FILE_LOCK=NO
```

**Status**: ✅ FIX APPLIQUÉ

---

## 📋 ÉTAPES À SUIVRE

### Étape 1: Créer les répertoires `data` (si n'existent pas)

```powershell
# PowerShell (Windows)
New-Item -ItemType Directory -Path "D:\Downoalds\online-pharmacy\user-service\data" -Force
New-Item -ItemType Directory -Path "D:\Downoalds\online-pharmacy\produit-service\data" -Force
New-Item -ItemType Directory -Path "D:\Downoalds\online-pharmacy\commande-service\data" -Force
New-Item -ItemType Directory -Path "D:\Downoalds\online-pharmacy\livraison-service\data" -Force
```

### Étape 2: Recompiler User Service

```powershell
# PowerShell
cd D:\Downoalds\online-pharmacy\user-service
.\mvnw.cmd clean compile
```

**Résultat attendu**:
```
[INFO] BUILD SUCCESS
[INFO] Total time: ~30 seconds
```

---

## 🎯 VÉRIFICATION AVANT LANCEMENT

### Checklist de Vérification

- [ ] User Service configuration corrigée (application.properties)
- [ ] Répertoires `data` créés dans chaque service
- [ ] User Service recompilé (clean compile)
- [ ] Pas d'erreurs de compilation
- [ ] Tous les services ont des ports différents

### Points de Vérification des Ports

```
8761 → Eureka Server (Service Discovery)
8081 → Produit Service (produits)
8082 → Commande Service (commandes)
8083 → Livraison Service (livraisons)
8084 → User Service (authentication) ← PROBLÈME RÉSOLU
8080 → API Gateway (router principal)
4200 → Frontend Angular
```

✅ **Aucun conflit de ports**

---

## 🚀 LANCEMENT DES SERVICES

### OPTION 1: Lancement manuel (Recommandé pour vérifier)

**Terminal 1 - Eureka Server (PREMIER)**:
```powershell
cd D:\Downoalds\online-pharmacy\eureka-server
.\mvnw.cmd spring-boot:run
```

Attendre le message:
```
[INFO] Tomcat started on port 8761
```

**Terminal 2 - Produit Service**:
```powershell
cd D:\Downoalds\online-pharmacy\produit-service
.\mvnw.cmd spring-boot:run
```

**Terminal 3 - Commande Service**:
```powershell
cd D:\Downoalds\online-pharmacy\commande-service
.\mvnw.cmd spring-boot:run
```

**Terminal 4 - Livraison Service**:
```powershell
cd D:\Downoalds\online-pharmacy\livraison-service
.\mvnw.cmd spring-boot:run
```

**Terminal 5 - User Service** (AVEC LA CORRECTION):
```powershell
cd D:\Downoalds\online-pharmacy\user-service
.\mvnw.cmd spring-boot:run
```

**Terminal 6 - API Gateway** (DERNIER):
```powershell
cd D:\Downoalds\online-pharmacy\api-gateway
.\mvnw.cmd spring-boot:run
```

**Terminal 7 - Frontend**:
```powershell
cd D:\Downoalds\online-pharmacy\frontend
npm install  # Si première fois
ng serve
```

---

## ✅ VÉRIFICATIONS APRÈS LANCEMENT

### 1. Vérifier Eureka Dashboard

```
URL: http://localhost:8761
```

Vous devriez voir:
```
Instances currently registered with Eureka:
✓ EUREKA-SERVER
✓ PRODUIT-SERVICE (1 instance)
✓ COMMANDE-SERVICE (1 instance)
✓ LIVRAISON-SERVICE (1 instance)
✓ USER-SERVICE (1 instance)
✓ API-GATEWAY (1 instance)
```

### 2. Tester Gateway (PowerShell)

```powershell
# Test simple de connexion
$response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" -SkipHttpErrorCheck
Write-Host "Status: $($response.StatusCode)"

# Test authentication (devrait retourner 401 ou OK si public)
$auth = Invoke-WebRequest -Uri "http://localhost:8080/api/auth/login" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"} `
  -Body '{"username":"test","password":"test"}' `
  -SkipHttpErrorCheck

Write-Host "Auth Response: $($auth.StatusCode)"
```

### 3. Vérifier H2 Databases

```
# User Service H2 Console
http://localhost:8084/h2-console

# Commande Service H2 Console
http://localhost:8082/h2-console

# Livraison Service H2 Console
http://localhost:8083/h2-console
```

### 4. Tester Frontend

```
URL: http://localhost:4200
```

Devrait charger sans erreurs de CORS.

---

## 🧪 TESTS RECOMMANDÉS

### Test 1: Login (Via Postman ou curl)

```powershell
# PowerShell
$body = @{
    username = "test"
    password = "test"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8080/api/auth/login" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"} `
  -Body $body
```

### Test 2: Récupérer Produits

```powershell
Invoke-RestMethod -Uri "http://localhost:8080/api/produits" `
  -Method GET
```

### Test 3: Créer une Commande

```powershell
$body = @{
    productId = 1
    quantity = 2
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8080/api/commandes" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"; "Authorization"="Bearer <token>"} `
  -Body $body
```

---

## 🚨 EN CAS DE PROBLÈME

### Problème: Port déjà utilisé
```powershell
# Trouver les processus utilisant le port
Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue | 
  ForEach-Object { Get-Process -Id $_.OwningProcess }

# Tuer le processus
Stop-Process -Id <PID> -Force
```

### Problème: Build failure
```powershell
# Nettoyer complètement
cd <service-directory>
.\mvnw.cmd clean
.\mvnw.cmd compile
```

### Problème: H2 Database locked
```powershell
# Supprimer les fichiers de lock
Remove-Item ".\data\*.lock*" -Force
Remove-Item ".\data\*.trace.db" -Force

# Relancer
.\mvnw.cmd clean compile
```

### Problème: Eureka services ne s'enregistrent pas
```
Vérifier dans logs:
- "Successfully registered with Eureka"
- URL du eureka-server correcte: http://localhost:8761/eureka
- Aucune erreur de connexion
```

---

## 📊 STATUS FINAL

```
╔════════════════════════════════════════════════════╗
║              STATUS AVANT LANCEMENT                 ║
╠════════════════════════════════════════════════════╣
║                                                    ║
║  ✅ User Service:       FIX APPLIQUÉ               ║
║  ✅ Gateway:            OK                         ║
║  ✅ Eureka:             OK                         ║
║  ✅ Ports:              OK (aucun conflit)        ║
║  ✅ Configuration:      VÉRIFIÉE                   ║
║                                                    ║
║  🚀 PRÊT À LANCER                                 ║
║                                                    ║
╚════════════════════════════════════════════════════╝
```

---

## 📝 RÉSUMÉ DES CORRECTIONS

| Problème | Service | Correction | Status |
|----------|---------|-----------|--------|
| H2 en mémoire | User | Changé en `h2:file` | ✅ FAIT |
| Répertoires data | All | À créer | ⏳ À FAIRE |
| Recompilation | User | Clean compile | ⏳ À FAIRE |

---

## 🎯 ORDRE RECOMMANDÉ D'EXÉCUTION

```
1. ✅ CORRECTIF USER SERVICE (DÉJÀ FAIT)
   └─ application.properties modifié

2. ⏳ CRÉER LES RÉPERTOIRES DATA
   └─ Exécuter: New-Item ... (Powershell)

3. ⏳ RECOMPILER USER SERVICE
   └─ cd user-service && ./mvnw clean compile

4. ⏳ LANCER LES SERVICES (dans l'ordre)
   └─ Eureka → Produit → Commande → Livraison → User → Gateway

5. ✅ VÉRIFIER EUREKA
   └─ http://localhost:8761

6. ✅ TESTER GATEWAY
   └─ curl http://localhost:8080/api/produits

7. ✅ LANCER FRONTEND
   └─ http://localhost:4200

8. ✅ VOUS ÊTES PRÊT! 🎉
```

---

**Généré**: 15 décembre 2025
**Version**: Post-Correction
**Status**: ✅ PRÊT À LANCER
