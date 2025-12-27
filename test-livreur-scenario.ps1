#!/usr/bin/env powershell
# ============================================================================
# SCRIPT DE TEST LIVREUR - Scénario complet en automatisé
# ============================================================================
# Exécution: ./test-livreur-scenario.ps1
# Auteur: Système de vérification
# Date: 15 décembre 2025
# ============================================================================

Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║          TEST COMPLET - LIVREUR & AUTHENTIFICATION             ║" -ForegroundColor Green
Write-Host "╚════════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Configuration
$baseUrl = "http://localhost:8080"
$username = "livreur_test_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
$password = "test123456"

Write-Host "📋 Configuration:" -ForegroundColor Yellow
Write-Host "   Base URL: $baseUrl" -ForegroundColor Cyan
Write-Host "   Username: $username" -ForegroundColor Cyan
Write-Host "   Password: $password" -ForegroundColor Cyan
Write-Host ""

# ============================================================================
# ÉTAPE 1: Créer un livreur
# ============================================================================

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
Write-Host "ÉTAPE 1: CRÉER UN LIVREUR" -ForegroundColor Yellow
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
Write-Host ""

try {
    $registerBody = @{
        username = $username
        password = $password
        role = "LIVREUR"
    } | ConvertTo-Json

    $response = Invoke-RestMethod -Uri "$baseUrl/api/auth/register" `
      -Method POST `
      -Headers @{"Content-Type"="application/json"} `
      -Body $registerBody `
      -SkipHttpErrorCheck

    Write-Host "✅ Livreur créé avec succès!" -ForegroundColor Green
    Write-Host "   ID: $($response.id)" -ForegroundColor Cyan
    Write-Host "   Username: $($response.username)" -ForegroundColor Cyan
    Write-Host "   Role: $($response.role)" -ForegroundColor Cyan
    Write-Host ""
}
catch {
    Write-Host "❌ Erreur lors de la création du livreur:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

# ============================================================================
# ÉTAPE 2: Se connecter (Login)
# ============================================================================

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
Write-Host "ÉTAPE 2: SE CONNECTER (LOGIN)" -ForegroundColor Yellow
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
Write-Host ""

try {
    $loginBody = @{
        username = $username
        password = $password
    } | ConvertTo-Json

    $response = Invoke-RestMethod -Uri "$baseUrl/api/auth/login" `
      -Method POST `
      -Headers @{"Content-Type"="application/json"} `
      -Body $loginBody

    $token = $response.token
    
    Write-Host "✅ Authentification réussie!" -ForegroundColor Green
    Write-Host "   Type: $($response.type)" -ForegroundColor Cyan
    Write-Host "   Username: $($response.username)" -ForegroundColor Cyan
    Write-Host "   Role: $($response.role)" -ForegroundColor Cyan
    Write-Host "   Token: $($token.Substring(0, 50))..." -ForegroundColor Cyan
    Write-Host ""
}
catch {
    Write-Host "❌ Erreur lors de la connexion:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

# ============================================================================
# ÉTAPE 3: Récupérer les livraisons
# ============================================================================

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
Write-Host "ÉTAPE 3: RÉCUPÉRER LES LIVRAISONS" -ForegroundColor Yellow
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
Write-Host ""

try {
    $response = Invoke-RestMethod -Uri "$baseUrl/api/livraisons" `
      -Method GET `
      -Headers @{
        "Content-Type" = "application/json"
        "Authorization" = "Bearer $token"
      }

    Write-Host "✅ Livraisons récupérées!" -ForegroundColor Green
    Write-Host "   Total: $($response.Count) livraisons" -ForegroundColor Cyan
    Write-Host ""
    
    if ($response.Count -gt 0) {
        Write-Host "   Détails des livraisons:" -ForegroundColor Yellow
        $response | ForEach-Object {
            Write-Host "   ┌─ ID: $($_.id)" -ForegroundColor Cyan
            Write-Host "   ├─ Statut: $($_.statut)" -ForegroundColor Cyan
            Write-Host "   ├─ Adresse: $($_.adresse)" -ForegroundColor Cyan
            Write-Host "   └─ Date: $($_.dateCreation)" -ForegroundColor Cyan
        }
        Write-Host ""
        
        $livraisonId = $response[0].id
    }
    else {
        Write-Host "⚠️  Aucune livraison disponible!" -ForegroundColor Yellow
        Write-Host "   Veuillez créer une commande d'abord" -ForegroundColor Yellow
        Write-Host ""
        exit 0
    }
}
catch {
    Write-Host "❌ Erreur lors de la récupération des livraisons:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

# ============================================================================
# ÉTAPE 4: Accepter une livraison (EN_COURS)
# ============================================================================

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
Write-Host "ÉTAPE 4: ACCEPTER UNE LIVRAISON (EN_COURS)" -ForegroundColor Yellow
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
Write-Host ""

try {
    $statusBody = @{
        statut = "EN_COURS"
    } | ConvertTo-Json

    $response = Invoke-RestMethod -Uri "$baseUrl/api/livraisons/$livraisonId/statut" `
      -Method PUT `
      -Headers @{
        "Content-Type" = "application/json"
        "Authorization" = "Bearer $token"
      } `
      -Body $statusBody

    Write-Host "✅ Livraison acceptée!" -ForegroundColor Green
    Write-Host "   ID: $($response.id)" -ForegroundColor Cyan
    Write-Host "   Nouveau statut: $($response.statut)" -ForegroundColor Cyan
    Write-Host ""
}
catch {
    Write-Host "❌ Erreur lors de l'acceptation:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

# ============================================================================
# ÉTAPE 5: Récupérer les données de la carte (Itinéraire)
# ============================================================================

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
Write-Host "ÉTAPE 5: RÉCUPÉRER LES DONNÉES DE LA CARTE" -ForegroundColor Yellow
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
Write-Host ""

try {
    $uri = "$baseUrl/api/itineraires/$livraisonId`?livreurLat=33.5731`&livreurLon=-7.5898`&livreurNom=$username"
    $response = Invoke-RestMethod -Uri $uri `
      -Method GET `
      -Headers @{
        "Content-Type" = "application/json"
        "Authorization" = "Bearer $token"
      }

    Write-Host "✅ Itinéraire récupéré!" -ForegroundColor Green
    Write-Host ""
    Write-Host "   PHARMACIE (Départ):" -ForegroundColor Cyan
    Write-Host "   ├─ Adresse: $($response.pharmacieAdresse)" -ForegroundColor Cyan
    Write-Host "   ├─ Latitude: $($response.pharmacieLatitude)" -ForegroundColor Cyan
    Write-Host "   └─ Longitude: $($response.pharmacieLongitude)" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "   CLIENT (Destination):" -ForegroundColor Cyan
    Write-Host "   ├─ Adresse: $($response.clientAdresse)" -ForegroundColor Cyan
    Write-Host "   ├─ Latitude: $($response.clientLatitude)" -ForegroundColor Cyan
    Write-Host "   └─ Longitude: $($response.clientLongitude)" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "   LIVREUR (Position):" -ForegroundColor Cyan
    Write-Host "   ├─ Nom: $($response.livreurNom)" -ForegroundColor Cyan
    Write-Host "   ├─ Latitude: $($response.livreurLatitude)" -ForegroundColor Cyan
    Write-Host "   └─ Longitude: $($response.livreurLongitude)" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "   ITINÉRAIRE:" -ForegroundColor Cyan
    Write-Host "   ├─ Distance: $($response.distance) km" -ForegroundColor Cyan
    Write-Host "   └─ Durée estimée: $($response.dureeEstimee) minutes" -ForegroundColor Cyan
    Write-Host ""
}
catch {
    Write-Host "❌ Erreur lors de la récupération de l'itinéraire:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

# ============================================================================
# ÉTAPE 6: Compléter la livraison (LIVREE)
# ============================================================================

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
Write-Host "ÉTAPE 6: COMPLÉTER LA LIVRAISON (LIVREE)" -ForegroundColor Yellow
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
Write-Host ""

try {
    $statusBody = @{
        statut = "LIVREE"
    } | ConvertTo-Json

    $response = Invoke-RestMethod -Uri "$baseUrl/api/livraisons/$livraisonId/statut" `
      -Method PUT `
      -Headers @{
        "Content-Type" = "application/json"
        "Authorization" = "Bearer $token"
      } `
      -Body $statusBody

    Write-Host "✅ Livraison complétée!" -ForegroundColor Green
    Write-Host "   ID: $($response.id)" -ForegroundColor Cyan
    Write-Host "   Statut final: $($response.statut)" -ForegroundColor Cyan
    Write-Host ""
}
catch {
    Write-Host "❌ Erreur lors de la complétion:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

# ============================================================================
# RÉSUMÉ
# ============================================================================

Write-Host "╔════════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║                    ✅ TEST RÉUSSI!                            ║" -ForegroundColor Green
Write-Host "╚════════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""
Write-Host "📊 Résumé des tests:" -ForegroundColor Green
Write-Host "   ✅ Création du livreur" -ForegroundColor Green
Write-Host "   ✅ Authentification (JWT Token)" -ForegroundColor Green
Write-Host "   ✅ Récupération des livraisons" -ForegroundColor Green
Write-Host "   ✅ Acceptation d'une livraison" -ForegroundColor Green
Write-Host "   ✅ Récupération de l'itinéraire" -ForegroundColor Green
Write-Host "   ✅ Complétion de la livraison" -ForegroundColor Green
Write-Host ""
Write-Host "🎯 Prochaines étapes:" -ForegroundColor Yellow
Write-Host "   1. Ouvrir: http://localhost:4200/livreur/dashboard" -ForegroundColor Cyan
Write-Host "   2. Se connecter avec:" -ForegroundColor Cyan
Write-Host "      • Username: $username" -ForegroundColor Cyan
Write-Host "      • Password: $password" -ForegroundColor Cyan
Write-Host "   3. Voir la livraison complétée" -ForegroundColor Cyan
Write-Host "   4. Ouvrir la carte: http://localhost:4200/livreur/map/$livraisonId" -ForegroundColor Cyan
Write-Host ""
Write-Host "💾 Informations sauvegardées:" -ForegroundColor Yellow
Write-Host "   • Livreur: $username" -ForegroundColor Cyan
Write-Host "   • Password: $password" -ForegroundColor Cyan
Write-Host "   • Livraison ID: $livraisonId" -ForegroundColor Cyan
Write-Host ""
