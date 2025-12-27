#!/usr/bin/env pwsh
# Test complet - Scenario de test pour la fonctionnalite livreur

Write-Host "================================" -ForegroundColor Cyan
Write-Host "SCENARIO DE TEST LIVREUR" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan

# Configuration
$baseUrl = "http://localhost:8080/api"
$livreurEmail = "livreur@test.com"
$livreurPassword = "password123"
$livreurNom = "Dupont"
$livreurPrenom = "Jean"

Write-Host "`nETPE 1 : S'enregistrer en tant que livreur" -ForegroundColor Yellow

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

    Write-Host "[OK] Inscription reussie!" -ForegroundColor Green
    Write-Host "Email: $($registerResponse.email)" -ForegroundColor Green
    Write-Host "Role: $($registerResponse.role)" -ForegroundColor Green
    Write-Host "Token: $($registerResponse.token.Substring(0, 20))..." -ForegroundColor Green
    $token = $registerResponse.token
} catch {
    Write-Host "[ERREUR] Erreur lors de l'inscription" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host "Tentative de connexion avec donnees existantes..." -ForegroundColor Yellow

    # Essayer de se connecter si l'inscription echoue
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

        Write-Host "[OK] Connexion reussie!" -ForegroundColor Green
        Write-Host "Email: $($loginResponse.email)" -ForegroundColor Green
        Write-Host "Role: $($loginResponse.role)" -ForegroundColor Green
        $token = $loginResponse.token
    } catch {
        Write-Host "[ERREUR] Erreur lors de la connexion" -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor Red
        exit 1
    }
}

Write-Host "`nETPE 2 : Recuperer toutes les livraisons du livreur" -ForegroundColor Yellow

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
        Write-Host "[OK] Livraisons recuperees: $($livraisons.Count)" -ForegroundColor Green
        $livraisons | ForEach-Object {
            Write-Host "ID: $($_.id), Commande: $($_.numeroCommande), Statut: $($_.statut), Adresse: $($_.adresse)" -ForegroundColor Green
        }

        if ($livraisons.Count -gt 0) {
            $testLivraison = $livraisons[0]
            $testLivraisonId = $testLivraison.id
        }
    } else {
        Write-Host "[OK] Aucune livraison trouvee (reponse: vide)" -ForegroundColor Green
        $testLivraisonId = $null
    }
} catch {
    Write-Host "[ERREUR] Erreur lors de la recuperation des livraisons" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
}

Write-Host "`nETPE 3 : Recuperer les livraisons en cours" -ForegroundColor Yellow

try {
    $livraisonsEnCours = Invoke-RestMethod -Uri "$baseUrl/livraisons-livreur/en-cours" `
        -Method Get `
        -Headers $headers `
        -ErrorAction Stop

    if ($livraisonsEnCours -is [array]) {
        Write-Host "[OK] Livraisons en cours: $($livraisonsEnCours.Count)" -ForegroundColor Green
    } else {
        Write-Host "[OK] Aucune livraison en cours" -ForegroundColor Green
    }
} catch {
    Write-Host "[ERREUR] Erreur lors de la recuperation des livraisons en cours" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
}

Write-Host "`nETPE 4 : Verifier si une livraison existe pour tester la map" -ForegroundColor Yellow

if ($testLivraisonId) {
    try {
        $singleLivraison = Invoke-RestMethod -Uri "$baseUrl/livraisons/$testLivraisonId" `
            -Method Get `
            -Headers $headers `
            -ErrorAction Stop

        Write-Host "[OK] Livraison trouvee pour la map:" -ForegroundColor Green
        Write-Host "ID: $($singleLivraison.id)" -ForegroundColor Green
        Write-Host "Adresse: $($singleLivraison.adresse)" -ForegroundColor Green
        Write-Host "Latitude: $($singleLivraison.latitude)" -ForegroundColor Green
        Write-Host "Longitude: $($singleLivraison.longitude)" -ForegroundColor Green
        Write-Host "Statut: $($singleLivraison.statut)" -ForegroundColor Green
        Write-Host "`nAccedez a la map : http://localhost:4200/livreur/map/$testLivraisonId" -ForegroundColor Cyan
    } catch {
        Write-Host "[ERREUR] Erreur lors de la recuperation de la livraison" -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
} else {
    Write-Host "[ATTENTION] Aucune livraison disponible pour tester la map" -ForegroundColor Yellow
    Write-Host "Veuillez d'abord creer une livraison via l'interface client" -ForegroundColor Yellow
}

Write-Host "`nETPE 5 : Tester la mise a jour de statut (si une livraison existe)" -ForegroundColor Yellow

if ($testLivraisonId) {
    try {
        $updatedLivraison = Invoke-RestMethod -Uri "$baseUrl/livraisons/$testLivraisonId/statut?statut=EN_TRANSIT" `
            -Method Put `
            -Headers $headers `
            -Body "" `
            -ErrorAction Stop

        Write-Host "[OK] Statut mis a jour :" -ForegroundColor Green
        Write-Host "Ancien statut: $($testLivraison.statut)" -ForegroundColor Green
        Write-Host "Nouveau statut: $($updatedLivraison.statut)" -ForegroundColor Green
    } catch {
        Write-Host "[ERREUR] Erreur lors de la mise a jour du statut" -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
} else {
    Write-Host "[ATTENTION] Pas de livraison pour tester la mise a jour de statut" -ForegroundColor Yellow
}

Write-Host "`n================================" -ForegroundColor Cyan
Write-Host "RESUME" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host "[OK] Tous les tests disponibles ont ete executes" -ForegroundColor Green
Write-Host "`nPour terminer les tests:" -ForegroundColor Cyan
Write-Host "1. Ouvrez http://localhost:4200 dans votre navigateur" -ForegroundColor Cyan
Write-Host "2. Connectez-vous avec:" -ForegroundColor Cyan
Write-Host "   Email: $livreurEmail" -ForegroundColor Cyan
Write-Host "   Mot de passe: $livreurPassword" -ForegroundColor Cyan
Write-Host "3. Allez a 'Mes Livraisons'" -ForegroundColor Cyan
Write-Host "4. Cliquez sur une livraison pour voir la carte" -ForegroundColor Cyan
Write-Host "5. Testez les actions (Demarrer, Terminer, Echoue)" -ForegroundColor Cyan

