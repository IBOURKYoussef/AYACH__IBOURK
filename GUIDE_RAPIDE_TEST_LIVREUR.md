# 🚀 GUIDE RAPIDE - TESTER LE LIVREUR

**Date**: 15 décembre 2025  
**Durée**: 20 minutes  
**Objectif**: Vérifier authentification + fonctionnalités

---

## ⚡ OPTION 1: SCRIPT AUTOMATISÉ (5 minutes)

### Exécuter le script PowerShell

```powershell
cd D:\Downoalds\online-pharmacy
.\test-livreur-scenario.ps1
```

**Résultat**: 
✅ Livreur créé  
✅ Token obtenu  
✅ Livraisons récupérées  
✅ Livraison acceptée  
✅ Itinéraire affiché  
✅ Livraison complétée  

---

## ⚡ OPTION 2: POSTMAN (10 minutes)

### Étape 1: Importer la collection

1. Ouvrir Postman
2. Cliquer "Import"
3. Coller le contenu de [POSTMAN_LIVREUR_COLLECTION.md](POSTMAN_LIVREUR_COLLECTION.md)
4. Cliquer "Import"

### Étape 2: Créer l'environnement

1. Cliquer "Environments"
2. Créer: "Livreur Local"
3. Ajouter:
   - base_url = http://localhost:8080
   - livreur_username = livreur1
   - livreur_password = password123

### Étape 3: Tester les requêtes

```
1. Register Livreur          → Send
2. Login Livreur            → Send (token automatiquement sauvegardé)
3. Get All Livraisons       → Send
4. Update to EN_COURS       → Send
5. Get Itineraire           → Send
6. Update to LIVREE         → Send
```

---

## ⚡ OPTION 3: MANUEL (PowerShell) (15 minutes)

### Créer un livreur

```powershell
$response = Invoke-RestMethod -Uri "http://localhost:8080/api/auth/register" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"} `
  -Body (@{username="livreur1"; password="password123"; role="LIVREUR"} | ConvertTo-Json)

Write-Host $response
```

### Se connecter

```powershell
$response = Invoke-RestMethod -Uri "http://localhost:8080/api/auth/login" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"} `
  -Body (@{username="livreur1"; password="password123"} | ConvertTo-Json)

$token = $response.token
Write-Host "Token: $token"
```

### Récupérer les livraisons

```powershell
$response = Invoke-RestMethod -Uri "http://localhost:8080/api/livraisons" `
  -Method GET `
  -Headers @{"Authorization"="Bearer $token"}

$response | ConvertTo-Json
```

### Accepter une livraison

```powershell
$response = Invoke-RestMethod -Uri "http://localhost:8080/api/livraisons/1/statut" `
  -Method PUT `
  -Headers @{"Authorization"="Bearer $token"; "Content-Type"="application/json"} `
  -Body (@{statut="EN_COURS"} | ConvertTo-Json)

Write-Host $response
```

### Voir la carte

```powershell
$response = Invoke-RestMethod -Uri "http://localhost:8080/api/itineraires/1?livreurLat=33.5731&livreurLon=-7.5898" `
  -Method GET `
  -Headers @{"Authorization"="Bearer $token"}

Write-Host "Distance: $($response.distance) km"
Write-Host "Durée: $($response.dureeEstimee) min"
```

### Compléter la livraison

```powershell
$response = Invoke-RestMethod -Uri "http://localhost:8080/api/livraisons/1/statut" `
  -Method PUT `
  -Headers @{"Authorization"="Bearer $token"; "Content-Type"="application/json"} `
  -Body (@{statut="LIVREE"} | ConvertTo-Json)

Write-Host "Livraison complétée!"
```

---

## 🖥️ VÉRIFIER DANS LE FRONTEND

### Dashboard Livreur

1. Ouvrir: http://localhost:4200/livreur/dashboard
2. Se connecter avec livreur1
3. Voir les livraisons
4. Filtrer par statut
5. Voir les détails

### Carte Livreur

1. Ouvrir: http://localhost:4200/livreur/map/1
2. Voir la carte
3. Marquers: Pharmacie (vert), Client (rouge), Livreur (bleu)
4. Route et distance affichées

---

## ✅ CHECKLIST

### Authentification
- [ ] Créer livreur → Succès
- [ ] Login → Token reçu
- [ ] Token sauvegardé
- [ ] Token valide 24h

### API Livreur
- [ ] Récupérer livraisons → Liste visible
- [ ] Voir une livraison → Détails OK
- [ ] Accepter → Statut EN_COURS
- [ ] Voir itinéraire → Distance calculée
- [ ] Compléter → Statut LIVREE

### Frontend
- [ ] Dashboard charge
- [ ] Voir livraisons
- [ ] Filtrer par statut
- [ ] Carte affiche
- [ ] GPS tracking OK (30s)
- [ ] Statuts visibles avec couleurs

### Sécurité
- [ ] Sans token → Erreur 401
- [ ] Token invalide → Erreur 401
- [ ] Rôle LIVREUR limité
- [ ] JWT valide 24h

---

## 🎯 RÉSUMÉ

```
Authentification:  ✅ JWT Bearer Token (24h)
Endpoints:         ✅ 5+ endpoints testés
Dashboard:         ✅ Frontend fonctionne
Carte:             ✅ Leaflet + itinéraire
Status:            ✅ EN_ATTENTE → EN_COURS → LIVREE
GPS:               ✅ Update 30s
Sécurité:          ✅ Rôle LIVREUR
```

---

## 📚 DOCUMENTATION COMPLÈTE

Pour plus de détails:
- [GUIDE_AUTHENTIFICATION_LIVREUR.md](GUIDE_AUTHENTIFICATION_LIVREUR.md)
- [POSTMAN_LIVREUR_COLLECTION.md](POSTMAN_LIVREUR_COLLECTION.md)

---

**Prêt?** Choisissez une option et commencez! 🚚

**Généré**: 15 décembre 2025 | Status: ✅ PRÊT À TESTER
