#!/usr/bin/env pwsh
# Scénario de test complet pour la fonctionnalité livreur

Write-Host "================================" -ForegroundColor Cyan
Write-Host "SCÉNARIO DE TEST LIVREUR" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan

# Configuration
$baseUrl = "http://localhost:8080/api"
$livreurEmail = "livreur@test.com"
$livreurPassword = "password123"
$livreurNom = "Dupont"
$livreurPrenom = "Jean"

Write-Host "`n📝 ÉTAPE 1 : S'enregistrer en tant que livreur" -ForegroundColor Yellow

$registerBody = @{
    email = $livreurEmail
    password = $livreurPassword
    nom = $livreurNom
    prenom = $livreurPrenom
    telephone = "0612345678"
} | ConvertTo-Json

try {
    $registerResponse = Invoke-RestMethod -Uri "$baseUrl/auth/register-livreur" `
        -Method Post `
        -ContentType "application/json" `
        -Body $registerBody `
        -ErrorAction Stop

    Write-Host "✅ Inscription réussie!" -ForegroundColor Green
    Write-Host "   Email: $($registerResponse.email)" -ForegroundColor Green
    Write-Host "   Role: $($registerResponse.role)" -ForegroundColor Green
    Write-Host "   Token: $($registerResponse.token.Substring(0, 20))..." -ForegroundColor Green
    $token = $registerResponse.token
} catch {
    Write-Host "❌ Erreur lors de l'inscription" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host "Tentative de connexion avec données existantes..." -ForegroundColor Yellow

    # Essayer de se connecter si l'inscription échoue
    $loginBody = @{
        email = $livreurEmail
        password = $livreurPassword
    } | ConvertTo-Json

    try {
        $loginResponse = Invoke-RestMethod -Uri "$baseUrl/auth/login" `
            -Method Post `
            -ContentType "application/json" `
            -Body $loginBody `
            -ErrorAction Stop

        Write-Host "✅ Connexion réussie!" -ForegroundColor Green
        Write-Host "   Email: $($loginResponse.email)" -ForegroundColor Green
        Write-Host "   Role: $($loginResponse.role)" -ForegroundColor Green
        $token = $loginResponse.token
    } catch {
        Write-Host "❌ Erreur lors de la connexion" -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor Red
        exit 1
    }
}

Write-Host "`n📝 ÉTAPE 2 : Récupérer toutes les livraisons du livreur" -ForegroundColor Yellow

$headers = @{
    Authorization = "Bearer $token"
    "Content-Type" = "application/json"
}

try {
    $livraisons = Invoke-RestMethod -Uri "$baseUrl/livraisons-livreur/mes-livraisons" `
        -Method Get `
        -Headers $headers `
        -ErrorAction Stop

    if ($livraisons -is [array]) {
        Write-Host "✅ Livraisons récupérées: $($livraisons.Count)" -ForegroundColor Green
        $livraisons | ForEach-Object {
            Write-Host "   - ID: $($_.id), Commande: $($_.numeroCommande), Statut: $($_.statut), Adresse: $($_.adresse)" -ForegroundColor Green
        }

        if ($livraisons.Count -gt 0) {
            $testLivraison = $livraisons[0]
            $testLivraisonId = $testLivraison.id
        }
    } else {
        Write-Host "✅ Aucune livraison trouvée (réponse: $($livraisons | ConvertTo-Json))" -ForegroundColor Green
        $testLivraisonId = $null
    }
} catch {
    Write-Host "❌ Erreur lors de la récupération des livraisons" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host "Réponse: $($_.Exception.Response | ConvertTo-Json)" -ForegroundColor Red
}

Write-Host "`n📝 ÉTAPE 3 : Récupérer les livraisons en cours" -ForegroundColor Yellow

try {
    $livraisonsEnCours = Invoke-RestMethod -Uri "$baseUrl/livraisons-livreur/en-cours" `
        -Method Get `
        -Headers $headers `
        -ErrorAction Stop

    if ($livraisonsEnCours -is [array]) {
        Write-Host "✅ Livraisons en cours: $($livraisonsEnCours.Count)" -ForegroundColor Green
    } else {
        Write-Host "✅ Aucune livraison en cours" -ForegroundColor Green
    }
} catch {
    Write-Host "❌ Erreur lors de la récupération des livraisons en cours" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
}

Write-Host "`n📝 ÉTAPE 4 : Vérifier si une livraison existe pour tester la map" -ForegroundColor Yellow

if ($testLivraisonId) {
    try {
        $singleLivraison = Invoke-RestMethod -Uri "$baseUrl/livraisons/$testLivraisonId" `
            -Method Get `
            -Headers $headers `
            -ErrorAction Stop

        Write-Host "✅ Livraison trouvée pour la map:" -ForegroundColor Green
        Write-Host "   ID: $($singleLivraison.id)" -ForegroundColor Green
        Write-Host "   Adresse: $($singleLivraison.adresse)" -ForegroundColor Green
        Write-Host "   Latitude: $($singleLivraison.latitude)" -ForegroundColor Green
        Write-Host "   Longitude: $($singleLivraison.longitude)" -ForegroundColor Green
        Write-Host "   Statut: $($singleLivraison.statut)" -ForegroundColor Green
        Write-Host "`n   🗺️  Accédez à la map : http://localhost:4200/livreur/map/$testLivraisonId" -ForegroundColor Cyan
    } catch {
        Write-Host "❌ Erreur lors de la récupération de la livraison" -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
} else {
    Write-Host "⚠️  Aucune livraison disponible pour tester la map" -ForegroundColor Yellow
    Write-Host "   Veuillez d'abord créer une livraison via l'interface client" -ForegroundColor Yellow
}

Write-Host "`n📝 ÉTAPE 5 : Tester la mise à jour de statut (si une livraison existe)" -ForegroundColor Yellow

if ($testLivraisonId) {
    try {
        $statusUpdateBody = @{
            statut = "EN_TRANSIT"
        } | ConvertTo-Json

        $updatedLivraison = Invoke-RestMethod -Uri "$baseUrl/livraisons/$testLivraisonId/statut?statut=EN_TRANSIT" `
            -Method Put `
            -Headers $headers `
            -Body "" `
            -ErrorAction Stop

        Write-Host "✅ Statut mis à jour :" -ForegroundColor Green
        Write-Host "   Ancien statut: $($testLivraison.statut)" -ForegroundColor Green
        Write-Host "   Nouveau statut: $($updatedLivraison.statut)" -ForegroundColor Green
    } catch {
        Write-Host "❌ Erreur lors de la mise à jour du statut" -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
} else {
    Write-Host "⚠️  Pas de livraison pour tester la mise à jour de statut" -ForegroundColor Yellow
}

Write-Host "`n================================" -ForegroundColor Cyan
Write-Host "RÉSUMÉ" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host "✅ Tous les tests disponibles ont été exécutés" -ForegroundColor Green
Write-Host "`n📋 Pour terminer les tests:" -ForegroundColor Cyan
Write-Host "   1. Ouvrez http://localhost:4200 dans votre navigateur" -ForegroundColor Cyan
Write-Host "   2. Connectez-vous avec:" -ForegroundColor Cyan
Write-Host "      Email: $livreurEmail" -ForegroundColor Cyan
Write-Host "      Mot de passe: $livreurPassword" -ForegroundColor Cyan
Write-Host "   3. Allez à 'Mes Livraisons'" -ForegroundColor Cyan
Write-Host "   4. Cliquez sur une livraison pour voir la carte" -ForegroundColor Cyan
Write-Host "   5. Testez les actions (Démarrer, Terminer, Échoué)" -ForegroundColor Cyan

