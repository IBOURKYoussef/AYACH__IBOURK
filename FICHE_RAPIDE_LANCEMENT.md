# 🎯 FICHE RAPIDE - VÉRIFICATION & LANCEMENT

## ✅ VÉRIFICATION FAITE

### Ce qui a été vérifié
```
✓ Gateway (8080)        - Routes OK, CORS OK
✓ Eureka (8761)         - Service Discovery OK
✓ User Service (8084)   - Configuration FIXÉE
✓ Produit (8081)        - Configuration OK
✓ Commande (8082)       - Configuration OK
✓ Livraison (8083)      - Configuration OK
✓ Aucun conflit ports   - Tous les ports libres
✓ JWT Secret            - Partagé correctement
```

### Problème trouvé & corrigé
```
❌ User Service H2 en mémoire
✅ CORRIGÉ: Changé à H2 persistant (file)
✅ Fichier modifié: application.properties
```

---

## 🚀 AVANT DE LANCER (À FAIRE MAINTENANT)

### ÉTAPE 1: Créer les répertoires data

**Ouvrir PowerShell** et copier-coller:

```powershell
New-Item -ItemType Directory -Path "D:\Downoalds\online-pharmacy\user-service\data" -Force
New-Item -ItemType Directory -Path "D:\Downoalds\online-pharmacy\produit-service\data" -Force
New-Item -ItemType Directory -Path "D:\Downoalds\online-pharmacy\commande-service\data" -Force
New-Item -ItemType Directory -Path "D:\Downoalds\online-pharmacy\livraison-service\data" -Force
```

✅ **Résultat**: 4 répertoires créés

---

### ÉTAPE 2: Recompiler User Service

**Ouvrir PowerShell** et exécuter:

```powershell
cd D:\Downoalds\online-pharmacy\user-service
.\mvnw.cmd clean compile
```

✅ **Résultat attendu**: `[INFO] BUILD SUCCESS`

**⏳ Temps**: ~2 minutes

---

## 🎬 LANCER LES SERVICES

**Ouvrir 7 terminaux PowerShell**

### Terminal 1: Eureka Server (DÉMARRER EN PREMIER)
```powershell
cd D:\Downoalds\online-pharmacy\eureka-server
.\mvnw.cmd spring-boot:run
```

Attendre: `[INFO] Tomcat started on port(s): 8761`

---

### Terminal 2: Produit Service
```powershell
cd D:\Downoalds\online-pharmacy\produit-service
.\mvnw.cmd spring-boot:run
```

Attendre: `[INFO] Tomcat started on port(s): 8081`

---

### Terminal 3: Commande Service
```powershell
cd D:\Downoalds\online-pharmacy\commande-service
.\mvnw.cmd spring-boot:run
```

Attendre: `[INFO] Tomcat started on port(s): 8082`

---

### Terminal 4: Livraison Service
```powershell
cd D:\Downoalds\online-pharmacy\livraison-service
.\mvnw.cmd spring-boot:run
```

Attendre: `[INFO] Tomcat started on port(s): 8083`

---

### Terminal 5: User Service
```powershell
cd D:\Downoalds\online-pharmacy\user-service
.\mvnw.cmd spring-boot:run
```

Attendre: `[INFO] Tomcat started on port(s): 8084`

---

### Terminal 6: API Gateway
```powershell
cd D:\Downoalds\online-pharmacy\api-gateway
.\mvnw.cmd spring-boot:run
```

Attendre: `[INFO] Tomcat started on port(s): 8080`

---

### Terminal 7: Frontend
```powershell
cd D:\Downoalds\online-pharmacy\frontend
ng serve
```

Attendre: `✔ Compiled successfully.`

---

## ✅ VÉRIFIER QUE TOUT FONCTIONNE

### 1️⃣ Eureka Dashboard
```
Ouvrir: http://localhost:8761

Vous devriez voir 5 services:
✓ USER-SERVICE
✓ PRODUIT-SERVICE
✓ COMMANDE-SERVICE
✓ LIVRAISON-SERVICE
✓ API-GATEWAY
```

### 2️⃣ Frontend
```
Ouvrir: http://localhost:4200

La page devrait charger sans erreurs CORS
```

### 3️⃣ Test Gateway
```powershell
Invoke-WebRequest -Uri "http://localhost:8080/api/produits" -SkipHttpErrorCheck

Devrait répondre: 200 ou 401 (authentification requise)
```

---

## 📊 TIMELINE

```
T+0:   Créer répertoires data              (1 min)
T+1:   Recompiler User Service             (2 min)
T+3:   Lancer Eureka                       (1 min)
T+4:   Lancer Produit + Commande           (1 min)
T+5:   Lancer Livraison + User             (1 min)
T+6:   Lancer Gateway                      (1 min)
T+7:   Lancer Frontend                     (1 min)
T+8:   Vérifier Eureka Dashboard           (1 min)
T+9:   ✅ APP COMPLÈTEMENT FONCTIONNELLE
```

**Temps total: ~10 minutes de démarrage**

---

## 🎓 RÉSUMÉ CONFIGURATION

| Service | Port | Database | Status |
|---------|------|----------|--------|
| Eureka | 8761 | - | ✅ OK |
| Produit | 8081 | H2 File | ✅ OK |
| Commande | 8082 | H2 File | ✅ OK |
| Livraison | 8083 | H2 File | ✅ OK |
| User | 8084 | H2 File ✅ FIXÉ | ✅ OK |
| Gateway | 8080 | - | ✅ OK |
| Frontend | 4200 | - | ✅ OK |

---

## ❌ EN CAS DE PROBLÈME

### Port utilisé?
```powershell
Get-NetTCPConnection -LocalPort 8080 | Get-Process
Stop-Process -Id <PID> -Force
```

### Build échoue?
```powershell
cd user-service
.\mvnw.cmd clean
.\mvnw.cmd compile
```

### Services ne s'enregistrent pas dans Eureka?
- Vérifier les logs pour "Successfully registered with Eureka"
- Vérifier eureka.client.service-url.defaultZone dans application.properties

### CORS error au frontend?
- Vérifier que allowedOrigins inclut http://localhost:4200
- Dans: api-gateway/src/main/resources/application.yml

---

## 🎯 CHECKLIST FINALE

- [ ] Répertoires data créés (4)
- [ ] User Service recompilé (BUILD SUCCESS)
- [ ] Eureka démarre sur 8761
- [ ] Produit Service démarre sur 8081
- [ ] Commande Service démarre sur 8082
- [ ] Livraison Service démarre sur 8083
- [ ] User Service démarre sur 8084
- [ ] Gateway démarre sur 8080
- [ ] Frontend démarre sur 4200
- [ ] Eureka Dashboard affiche 5 services
- [ ] Frontend charge: http://localhost:4200

✅ **TOUS COCHÉS?** → SUCCÈS! 🎉

---

## 📚 PLUS D'INFOS

- **Vue d'ensemble rapide**: RESUME_VISUEL_VERIFICATION.md
- **Rapport détaillé**: RAPPORT_VERIFICATION_FINAL.md
- **Tous les détails techniques**: VERIFICATION_CONFIGURATION_SERVICES.md
- **Commandes complètes**: COMMANDES_PRET_COPIER_COLLER.md

---

```
╔══════════════════════════════════════════════════════════════╗
║                   FICHE RAPIDE - À GARDER                   ║
║                                                              ║
║  1. Créer répertoires data         (1 min)                  ║
║  2. Recompiler User Service        (2 min)                  ║
║  3. Lancer 7 terminaux             (5 min)                  ║
║  4. Vérifier Eureka + Frontend     (2 min)                  ║
║                                                              ║
║  Total: ~10 minutes ⏱️                                       ║
║                                                              ║
║  ✅ RÉSULTAT: APP FONCTIONNELLE                            ║
║                                                              ║
╚══════════════════════════════════════════════════════════════╝
```

**Prêt? Commencez par la ÉTAPE 1 ci-dessus! 🚀**
