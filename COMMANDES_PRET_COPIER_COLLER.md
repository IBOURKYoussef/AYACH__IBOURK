# 💻 COMMANDES PRÊTES À COPIER-COLLER

## ⚡ QUICK START

### Étape 1: Créer les répertoires data (Copier-Coller dans PowerShell)

```powershell
New-Item -ItemType Directory -Path "D:\Downoalds\online-pharmacy\user-service\data" -Force
New-Item -ItemType Directory -Path "D:\Downoalds\online-pharmacy\produit-service\data" -Force
New-Item -ItemType Directory -Path "D:\Downoalds\online-pharmacy\commande-service\data" -Force
New-Item -ItemType Directory -Path "D:\Downoalds\online-pharmacy\livraison-service\data" -Force
```

✅ Ceci crée automatiquement les 4 répertoires s'ils n'existent pas

---

### Étape 2: Recompiler User Service

```powershell
cd D:\Downoalds\online-pharmacy\user-service
.\mvnw.cmd clean compile
```

⏳ Attendre: `[INFO] BUILD SUCCESS`

---

## 🚀 LANCER LES SERVICES

### Configuration: 7 Terminaux (ou onglets)

#### Terminal 1: Eureka Server (PREMIER)
```powershell
cd D:\Downoalds\online-pharmacy\eureka-server
.\mvnw.cmd spring-boot:run
```

**Attendez cette ligne**:
```
[INFO] Tomcat started on port(s): 8761
```

---

#### Terminal 2: Produit Service
```powershell
cd D:\Downoalds\online-pharmacy\produit-service
.\mvnw.cmd spring-boot:run
```

**Attendez cette ligne**:
```
[INFO] Tomcat started on port(s): 8081
```

---

#### Terminal 3: Commande Service
```powershell
cd D:\Downoalds\online-pharmacy\commande-service
.\mvnw.cmd spring-boot:run
```

**Attendez cette ligne**:
```
[INFO] Tomcat started on port(s): 8082
```

---

#### Terminal 4: Livraison Service
```powershell
cd D:\Downoalds\online-pharmacy\livraison-service
.\mvnw.cmd spring-boot:run
```

**Attendez cette ligne**:
```
[INFO] Tomcat started on port(s): 8083
```

---

#### Terminal 5: User Service (Avec la correction H2)
```powershell
cd D:\Downoalds\online-pharmacy\user-service
.\mvnw.cmd spring-boot:run
```

**Attendez cette ligne**:
```
[INFO] Tomcat started on port(s): 8084
```

---

#### Terminal 6: API Gateway
```powershell
cd D:\Downoalds\online-pharmacy\api-gateway
.\mvnw.cmd spring-boot:run
```

**Attendez cette ligne**:
```
[INFO] Tomcat started on port(s): 8080
```

---

#### Terminal 7: Frontend Angular
```powershell
cd D:\Downoalds\online-pharmacy\frontend
ng serve
```

**Attendez cette ligne**:
```
✔ Compiled successfully.
```

---

## ✅ VÉRIFICATIONS APRÈS LANCEMENT

### 1️⃣ Vérifier Eureka Dashboard

**Ouvrir dans le navigateur**:
```
http://localhost:8761
```

**Vous devriez voir**:
```
Application: USER-SERVICE (port 8084)
Application: PRODUIT-SERVICE (port 8081)
Application: COMMANDE-SERVICE (port 8082)
Application: LIVRAISON-SERVICE (port 8083)
Application: API-GATEWAY (port 8080)
```

✅ **Si vous voyez 5 applications** → Tous les services sont enregistrés!

---

### 2️⃣ Tester le Gateway

**Ouvrir PowerShell** (nouveau terminal ou dans un existant):

```powershell
# Test 1: Vérifier si le gateway répond
$response = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" -SkipHttpErrorCheck
Write-Host "Gateway Status: $($response.StatusCode)"
```

**Résultat attendu**: 
- `200` = OK
- `401` = Authentification requise (normal)
- `404` = Service non trouvé (problème)

---

### 3️⃣ Ouvrir le Frontend

**Dans le navigateur**:
```
http://localhost:4200
```

✅ La page devrait charger sans erreurs CORS

---

## 🧪 TESTS OPTIONNELS (PowerShell)

### Test: Login utilisateur

```powershell
$loginBody = @{
    username = "admin"
    password = "admin"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:8080/api/auth/login" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"} `
  -Body $loginBody `
  -SkipHttpErrorCheck

Write-Host "Login Response:"
Write-Host $response
```

---

### Test: Récupérer les produits

```powershell
$response = Invoke-RestMethod -Uri "http://localhost:8080/api/produits" `
  -Method GET `
  -SkipHttpErrorCheck

Write-Host "Produits Response:"
Write-Host $response
```

---

### Test: Vérifier H2 Database (User Service)

**Ouvrir dans le navigateur**:
```
http://localhost:8084/h2-console
```

**Configuration H2**:
- JDBC URL: `jdbc:h2:file:./data/userdb;FILE_LOCK=NO`
- Username: `sa`
- Password: (laisser vide)

✅ Vous devriez voir les tables de la base de données

---

## 🛑 EN CAS D'ERREUR

### Erreur: Port déjà utilisé

```powershell
# Trouver le processus utilisant le port
Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue | 
  ForEach-Object { Get-Process -Id $_.OwningProcess }

# Tuer le processus (remplacer PID par le numéro réel)
Stop-Process -Id <PID> -Force

# Relancer le service
```

---

### Erreur: "BUILD FAILURE" lors de la compilation

```powershell
# Nettoyer complètement
cd user-service
.\mvnw.cmd clean

# Recompiler
.\mvnw.cmd compile
```

---

### Erreur: "H2 database is locked"

```powershell
# Supprimer les fichiers de lock
cd user-service\data
Remove-Item *.lock -Force -ErrorAction SilentlyContinue
Remove-Item *.trace.db -Force -ErrorAction SilentlyContinue

# Relancer
```

---

### Erreur: Services ne s'enregistrent pas dans Eureka

**Vérifier les logs** pour:
```
"Registering with Eureka"
"Successfully registered with Eureka"
```

Si absence, vérifier dans `application.properties`:
```properties
eureka.client.service-url.defaultZone=http://localhost:8761/eureka
```

---

### Erreur: CORS error dans le frontend

**Vérifier que le Gateway CORS est correct**:
```yaml
allowedOrigins:
  - "http://localhost:4200"
```

Dans: `api-gateway/src/main/resources/application.yml`

---

## 📊 TABLEAU DES PORTS

| Service | Port | Commande | Vérification |
|---------|------|----------|--------------|
| Eureka | 8761 | `spring-boot:run` | http://localhost:8761 |
| Produit | 8081 | `spring-boot:run` | http://localhost:8081/h2-console |
| Commande | 8082 | `spring-boot:run` | http://localhost:8082/h2-console |
| Livraison | 8083 | `spring-boot:run` | http://localhost:8083/h2-console |
| User | 8084 | `spring-boot:run` | http://localhost:8084/h2-console |
| Gateway | 8080 | `spring-boot:run` | http://localhost:8080/api/produits |
| Frontend | 4200 | `ng serve` | http://localhost:4200 |

---

## 🎯 RÉSUMÉ RAPIDE

### Total: 3 étapes avant lancement

```
1️⃣  CRÉER RÉPERTOIRES DATA (1 min)
    └─ Copier-Coller 4 commandes PowerShell

2️⃣  RECOMPILER USER SERVICE (2 min)
    └─ cd user-service && ./mvnw clean compile

3️⃣  LANCER 7 SERVICES (5-10 min)
    └─ 7 terminaux, chacun avec 1 commande
```

### Puis vérifier

```
✅ Eureka: http://localhost:8761
✅ Gateway: curl/browser http://localhost:8080/api/produits
✅ Frontend: http://localhost:4200
```

---

## 📝 CHECKLIST À COCHER

- [ ] Répertoires data créés
- [ ] User Service recompilé (BUILD SUCCESS)
- [ ] Terminal 1: Eureka démarré (port 8761 OK)
- [ ] Terminal 2: Produit Service démarré (port 8081 OK)
- [ ] Terminal 3: Commande Service démarré (port 8082 OK)
- [ ] Terminal 4: Livraison Service démarré (port 8083 OK)
- [ ] Terminal 5: User Service démarré (port 8084 OK)
- [ ] Terminal 6: Gateway démarré (port 8080 OK)
- [ ] Terminal 7: Frontend démarré (port 4200 OK)
- [ ] Eureka Dashboard affiche 5 services
- [ ] Gateway répond: curl http://localhost:8080/api/produits
- [ ] Frontend charge: http://localhost:4200

✅ **TOUS COCHÉS?** → L'app fonctionne! 🎉

---

**Prêt à lancer?** Copier-Coller la première commande et c'est parti! 🚀

Généré: 15 décembre 2025 | Version: Commandes Prêtes | Status: ✅ À UTILISER
