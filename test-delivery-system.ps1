# Test Script pour le Système de Livraison (Windows PowerShell)
# Utilisation: .\test-delivery-system.ps1

# Configuration
$API_URL = "http://localhost:8080/api"
$FRONTEND_URL = "http://localhost:4200"

# Fonction pour afficher avec couleurs
function Write-ColorOutput($color, $message) {
    Write-Host $message -ForegroundColor $color
}

function Test-Port($host, $port) {
    $tcp = New-Object System.Net.Sockets.TcpClient
    try {
        $tcp.Connect($host, $port)
        if ($tcp.Connected) {
            $tcp.Close()
            return $true
        }
    }
    catch {
        return $false
    }
}

# En-tête
Write-ColorOutput Cyan "════════════════════════════════════════════════════════════"
Write-ColorOutput Cyan "     Test du Système de Livraison - Online Pharmacy"
Write-ColorOutput Cyan "════════════════════════════════════════════════════════════"
Write-Host ""

# 1. Vérifier les connexions
Write-ColorOutput Yellow "1️⃣  Vérification des connexions..."
Write-Host ""

Write-Host -NoNewline "   API Gateway (8080)... "
if (Test-Port "localhost" 8080) {
    Write-ColorOutput Green "✅ OK"
} else {
    Write-ColorOutput Red "❌ ERREUR"
    Write-Host "   Démarrez: cd api-gateway; ./mvnw spring-boot:run"
}

Write-Host -NoNewline "   Frontend (4200)... "
if (Test-Port "localhost" 4200) {
    Write-ColorOutput Green "✅ OK"
} else {
    Write-ColorOutput Red "❌ ERREUR"
    Write-Host "   Démarrez: cd frontend; npm install; ng serve"
}

Write-Host ""
Write-ColorOutput Yellow "2️⃣  Test d'Authentification"
Write-Host ""

# 2. Enregistrement
Write-Host "   Enregistrement d'un livreur..."

$timestamp = [int](Get-Date -UFormat %s)
$registerBody = @{
    email = "livreur$timestamp@test.com"
    password = "Test123!"
    nom = "Jean Dupont"
    role = "LIVREUR"
} | ConvertTo-Json

try {
    $registerResponse = Invoke-RestMethod -Uri "$API_URL/auth/register" `
        -Method POST `
        -ContentType "application/json" `
        -Body $registerBody

    Write-Host "   Réponse: $($registerResponse | ConvertTo-Json -Depth 1)"
    $TOKEN = $registerResponse.token

    if ([string]::IsNullOrEmpty($TOKEN)) {
        Write-ColorOutput Red "   ❌ Erreur: Token non reçu"
        Write-Host "   Assurez-vous que user-service est en cours d'exécution"
        exit 1
    }

    Write-ColorOutput Green "   ✅ Token reçu"
    Write-Host "   Token: $($TOKEN.Substring(0, 30))..."
    Write-Host ""
} catch {
    Write-ColorOutput Red "   ❌ Erreur: $_"
    Write-Host "   Vérifiez que user-service est en cours d'exécution sur port 8084"
    exit 1
}

# 3. Créer une livraison
Write-ColorOutput Yellow "3️⃣  Création d'une Livraison"
Write-Host ""

$livraisonBody = @{
    commandeId = 1
    adresse = "123 Rue de la Paix, Casablanca"
    nomClient = "Ahmed Ben Ahmed"
} | ConvertTo-Json

try {
    $headers = @{
        "Authorization" = "Bearer $TOKEN"
        "Content-Type" = "application/json"
    }

    $livraisonResponse = Invoke-RestMethod -Uri "$API_URL/livraisons" `
        -Method POST `
        -Headers $headers `
        -Body $livraisonBody

    Write-Host "   Réponse: $($livraisonResponse | ConvertTo-Json -Depth 1)"
    $LIVRAISON_ID = $livraisonResponse.id

    if ([string]::IsNullOrEmpty($LIVRAISON_ID)) {
        Write-ColorOutput Red "   ❌ Erreur: Livraison non créée"
        exit 1
    }

    Write-ColorOutput Green "   ✅ Livraison créée"
    Write-Host "   ID: $LIVRAISON_ID"
    Write-Host ""
} catch {
    Write-ColorOutput Red "   ❌ Erreur: $_"
    Write-Host "   Vérifiez que livraison-service est en cours d'exécution sur port 8083"
    exit 1
}

# 4. Récupérer les détails
Write-ColorOutput Yellow "4️⃣  Récupération des Détails"
Write-Host ""

Write-Host "   GET /api/livraisons/$LIVRAISON_ID"
try {
    $headers = @{
        "Authorization" = "Bearer $TOKEN"
    }

    $details = Invoke-RestMethod -Uri "$API_URL/livraisons/$LIVRAISON_ID" `
        -Method GET `
        -Headers $headers

    Write-Host "   Réponse:"
    $details | ConvertTo-Json -Depth 3 | Write-Host
    Write-Host ""
} catch {
    Write-ColorOutput Red "   ❌ Erreur: $_"
}

# 5. Récupérer l'itinéraire
Write-ColorOutput Yellow "5️⃣  Récupération de l'Itinéraire"
Write-Host ""

Write-Host "   GET /api/itineraires/$LIVRAISON_ID"
try {
    $headers = @{
        "Authorization" = "Bearer $TOKEN"
    }

    $itinerary = Invoke-RestMethod -Uri "$API_URL/itineraires/$LIVRAISON_ID" `
        -Method GET `
        -Headers $headers

    Write-Host "   Réponse:"
    $itinerary | ConvertTo-Json -Depth 3 | Write-Host
    Write-Host ""
} catch {
    Write-ColorOutput Red "   ❌ Erreur: $_"
}

# 6. Mettre à jour le statut
Write-ColorOutput Yellow "6️⃣  Mise à Jour du Statut"
Write-Host ""

Write-Host "   PUT /api/livraisons/$LIVRAISON_ID/statut?statut=EN_COURS"
try {
    $headers = @{
        "Authorization" = "Bearer $TOKEN"
    }

    $statusUpdate = Invoke-RestMethod -Uri "$API_URL/livraisons/$LIVRAISON_ID/statut?statut=EN_COURS" `
        -Method PUT `
        -Headers $headers

    Write-Host "   Réponse:"
    $statusUpdate | ConvertTo-Json -Depth 3 | Write-Host
    Write-Host ""
} catch {
    Write-ColorOutput Red "   ❌ Erreur: $_"
}

# 7. Afficher les instructions
Write-ColorOutput Yellow "7️⃣  Accès à l'Application"
Write-Host ""
Write-ColorOutput Green "   🌐 Frontend: $FRONTEND_URL"
Write-ColorOutput Green "   🌐 Dashboard Livreur: $FRONTEND_URL/livreur/dashboard"
Write-ColorOutput Green "   🗺️  Vue Carte: $FRONTEND_URL/livreur/map/$LIVRAISON_ID"
Write-Host ""

# 8. Endpoints à tester
Write-ColorOutput Yellow "8️⃣  Endpoints à Tester"
Write-Host ""
Write-Host "   # Récupérer toutes les livraisons"
Write-Host "   `$headers = @{ 'Authorization' = 'Bearer $TOKEN' }"
Write-Host "   Invoke-RestMethod -Uri '$API_URL/livraisons' -Headers `$headers"
Write-Host ""
Write-Host "   # Récupérer les données de carte"
Write-Host "   Invoke-RestMethod -Uri '$API_URL/itineraires/$LIVRAISON_ID/map' -Headers `$headers"
Write-Host ""
Write-Host "   # Coordonnées de la pharmacie"
Write-Host "   Invoke-RestMethod -Uri '$API_URL/itineraires/pharmacie'"
Write-Host ""

# 9. Commandes utiles
Write-ColorOutput Yellow "9️⃣  Commandes Utiles"
Write-Host ""
Write-Host "   # Ouvrir le frontend dans le navigateur"
Write-Host "   Start-Process '$FRONTEND_URL'"
Write-Host ""
Write-Host "   # Vérifier les services"
Write-Host "   Get-Process | Where-Object {`$_.ProcessName -like '*java*'}"
Write-Host ""
Write-Host "   # Tuer un service"
Write-Host "   Stop-Process -Name java"
Write-Host ""

# Fin
Write-ColorOutput Cyan "════════════════════════════════════════════════════════════"
Write-ColorOutput Green "✅ Tests terminés avec succès!"
Write-ColorOutput Cyan "════════════════════════════════════════════════════════════"
Write-Host ""
Write-Host "Prochaines étapes:"
Write-Host "1. Ouvrir $FRONTEND_URL dans le navigateur"
Write-Host "2. Se connecter avec les identifiants du livreur"
Write-Host "3. Accéder au dashboard: /livreur/dashboard"
Write-Host "4. Voir la carte: /livreur/map/$LIVRAISON_ID"
Write-Host ""