# 🚀 Commandes Essentielles - Système de Livraison

## 🏃 Démarrer Rapidement

### Option 1: Démarrer tous les services (Recommandé)

```bash
# MacOS/Linux - Script bash
#!/bin/bash
trap 'kill $(jobs -p)' EXIT

# Lancer tous les services en arrière-plan
cd eureka-server && ./mvnw spring-boot:run &
cd ../user-service && ./mvnw spring-boot:run &
cd ../livraison-service && ./mvnw spring-boot:run &
cd ../api-gateway && ./mvnw spring-boot:run &
cd ../frontend && npm install && ng serve &

# Attendre que tous les services démarrent
sleep 30

# Ouvrir le navigateur
open http://localhost:4200
```

### Option 2: Démarrer individuellement

```bash
# Terminal 1 - Eureka
cd eureka-server
./mvnw spring-boot:run

# Terminal 2 - User Service
cd user-service
./mvnw spring-boot:run

# Terminal 3 - Livraison Service
cd livraison-service
./mvnw spring-boot:run

# Terminal 4 - API Gateway
cd api-gateway
./mvnw spring-boot:run

# Terminal 5 - Frontend
cd frontend
npm install
ng serve
```

## 🌐 Accéder à l'Application

```bash
# Frontend
http://localhost:4200

# Dashboard Livreur
http://localhost:4200/livreur/dashboard

# Carte (remplacer {ID} par une vraie ID)
http://localhost:4200/livreur/map/1

# Eureka Dashboard
http://localhost:8761

# API Gateway Health
http://localhost:8080/actuator/health
```

## 🧪 Tester les APIs

### Windows PowerShell
```powershell
# Lancer le script de test
.\test-delivery-system.ps1
```

### Mac/Linux Bash
```bash
# Lancer le script de test
bash test-delivery-system.sh
```

## 🔑 Authentification

### 1. Enregistrement
```bash
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "livreur@test.com",
    "password": "Test123!",
    "nom": "Jean Dupont",
    "role": "LIVREUR"
  }'
```

**Réponse**:
```json
{
  "token": "eyJhbGc...",
  "role": "LIVREUR",
  "userId": 1
}
```

### 2. Copier le Token
```bash
TOKEN="eyJhbGc..."  # Remplacer avec le token reçu
echo $TOKEN
```

## 📦 CRUD Livraisons

### Créer une livraison
```bash
curl -X POST http://localhost:8080/api/livraisons \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "commandeId": 1,
    "adresse": "123 Rue de la Paix, Casablanca",
    "nomClient": "Ahmed Ben Ahmed"
  }'
```

### Voir toutes les livraisons
```bash
curl -H "Authorization: Bearer $TOKEN" \
  http://localhost:8080/api/livraisons
```

### Voir une livraison
```bash
curl -H "Authorization: Bearer $TOKEN" \
  http://localhost:8080/api/livraisons/1
```

### Changer le statut
```bash
# EN_ATTENTE → EN_COURS
curl -X PUT "http://localhost:8080/api/livraisons/1/statut?statut=EN_COURS" \
  -H "Authorization: Bearer $TOKEN"

# EN_COURS → LIVREE
curl -X PUT "http://localhost:8080/api/livraisons/1/statut?statut=LIVREE" \
  -H "Authorization: Bearer $TOKEN"

# EN_COURS → ECHOUEE
curl -X PUT "http://localhost:8080/api/livraisons/1/statut?statut=ECHOUEE" \
  -H "Authorization: Bearer $TOKEN"
```

## 🗺️ Itinéraires

### Obtenir itinéraire complet
```bash
curl -H "Authorization: Bearer $TOKEN" \
  "http://localhost:8080/api/itineraires/1?livreurNom=Jean&livreurLat=33.57&livreurLon=-7.59"
```

### Obtenir données pour la carte
```bash
curl -H "Authorization: Bearer $TOKEN" \
  http://localhost:8080/api/itineraires/1/map
```

### Obtenir coordonnées pharmacie
```bash
curl http://localhost:8080/api/itineraires/pharmacie
```

## 🧹 Nettoyage & Reset

### Supprimer la BD (H2)
```bash
# MacOS/Linux
rm -rf livraison-service/data/livraisondb*

# Windows PowerShell
Remove-Item "livraison-service/data/livraisondb*" -Force
```

### Nettoyer npm cache
```bash
cd frontend
npm cache clean --force
rm -rf node_modules package-lock.json
npm install
```

### Tuer les processus Java
```bash
# MacOS/Linux
pkill -f spring-boot:run

# Windows PowerShell
Get-Process | Where-Object {$_.ProcessName -like "*java*"} | Stop-Process -Force
```

## 🐛 Debugging

### Voir les logs en temps réel
```bash
# Livraison Service
tail -f livraison-service/target/classes/application.properties

# Frontend (ng serve output)
# Déjà visible dans le terminal

# Check API Gateway
curl -v http://localhost:8080/api/livraisons
```

### Tester la connectivité
```bash
# Vérifier Eureka
curl http://localhost:8761/eureka/apps

# Vérifier API Gateway
curl http://localhost:8080/actuator/health

# Vérifier Nominatim
curl "https://nominatim.openstreetmap.org/search?q=Casablanca&format=json"
```

### Vérifier les ports
```bash
# MacOS/Linux
netstat -an | grep LISTEN | grep 808

# Windows PowerShell
Get-NetTCPConnection -LocalPort 8080,8081,8082,8083,8084 -ErrorAction SilentlyContinue
```

## 📦 Build & Production

### Compiler le backend
```bash
cd livraison-service
./mvnw clean install
./mvnw package -DskipTests
```

### Compiler le frontend
```bash
cd frontend
npm run build
# Ou
ng build --configuration=production
```

### Créer l'image Docker (optionnel)
```bash
# Livraison Service
cd livraison-service
docker build -t livraison-service:1.0 .
docker run -p 8083:8083 livraison-service:1.0
```

## 🎯 Workflows Complets

### Workflow: Créer et Voir une Livraison

```bash
#!/bin/bash

# 1. Register
RESPONSE=$(curl -s -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "livreur'$(date +%s)'@test.com",
    "password": "Test123!",
    "nom": "Jean",
    "role": "LIVREUR"
  }')

TOKEN=$(echo $RESPONSE | jq -r '.token')
echo "Token: $TOKEN"

# 2. Create Delivery
LIV=$(curl -s -X POST http://localhost:8080/api/livraisons \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "commandeId": 1,
    "adresse": "123 Rue Test, Casablanca",
    "nomClient": "Test Client"
  }')

LIV_ID=$(echo $LIV | jq -r '.id')
echo "Livraison ID: $LIV_ID"

# 3. Get Details
curl -H "Authorization: Bearer $TOKEN" \
  http://localhost:8080/api/livraisons/$LIV_ID | jq '.'

# 4. Get Route
curl -H "Authorization: Bearer $TOKEN" \
  http://localhost:8080/api/itineraires/$LIV_ID | jq '.'

# 5. Update Status
curl -X PUT "http://localhost:8080/api/livraisons/$LIV_ID/statut?statut=EN_COURS" \
  -H "Authorization: Bearer $TOKEN" | jq '.'

# 6. Open in Browser
open "http://localhost:4200/livreur/map/$LIV_ID"
```

### Workflow: Complet du Livreur

```bash
#!/bin/bash

TOKEN="your-token-here"

# 1. Voir le dashboard
echo "Accès: http://localhost:4200/livreur/dashboard"

# 2. Voir les livraisons
curl -H "Authorization: Bearer $TOKEN" \
  http://localhost:8080/api/livraisons | jq '.[] | {id, commandeId, statut}'

# 3. Commencer la première livraison
LIV_ID=1
curl -X PUT "http://localhost:8080/api/livraisons/$LIV_ID/statut?statut=EN_COURS" \
  -H "Authorization: Bearer $TOKEN"

# 4. Voir la carte
echo "Carte: http://localhost:4200/livreur/map/$LIV_ID"

# 5. Compléter la livraison
curl -X PUT "http://localhost:8080/api/livraisons/$LIV_ID/statut?statut=LIVREE" \
  -H "Authorization: Bearer $TOKEN"

# 6. Voir le dashboard mise à jour
echo "Dashboard: http://localhost:4200/livreur/dashboard"
```

## 📊 Vérification Health

### Script de santé complète
```bash
#!/bin/bash

echo "🔍 Vérification de la santé du système"
echo ""

echo -n "Eureka (8761): "
curl -s http://localhost:8761/eureka/apps | grep -q "application" && echo "✅" || echo "❌"

echo -n "API Gateway (8080): "
curl -s http://localhost:8080/actuator/health | grep -q "UP" && echo "✅" || echo "❌"

echo -n "Livraison Service (8083): "
curl -s http://localhost:8083/actuator/health | grep -q "UP" && echo "✅" || echo "❌"

echo -n "Frontend (4200): "
curl -s http://localhost:4200 | grep -q "Angular" && echo "✅" || echo "❌"

echo -n "Nominatim API: "
curl -s "https://nominatim.openstreetmap.org/search?q=Casablanca&format=json" | grep -q "lat" && echo "✅" || echo "❌"

echo ""
echo "✅ Système opérationnel!" || echo "❌ Problèmes détectés"
```

## 🆘 Troubleshooting Rapide

### Frontend ne charge pas
```bash
cd frontend
npm install --legacy-peer-deps
ng serve
# ou
ng serve --poll=2000  # Pour les problèmes de watch
```

### API Gateway ne répond pas
```bash
# Vérifier port
netstat -an | grep 8080

# Tuer processus sur le port
lsof -ti:8080 | xargs kill -9

# Redémarrer
cd api-gateway && ./mvnw spring-boot:run
```

### BD corrompue
```bash
# Supprimer et recréer
rm -rf livraison-service/data/
cd livraison-service && ./mvnw spring-boot:run
```

### Nominatim timeout
```bash
# Vérifier internet
ping nominatim.openstreetmap.org

# ou utiliser reverse
curl "https://nominatim.openstreetmap.org/reverse?lat=33.5&lon=-7.6&format=json"
```

---

**Prêt à commencer! 🚀**
Exécutez simplement `ng serve` et ouvrez `http://localhost:4200` dans votre navigateur.
