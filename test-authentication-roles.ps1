# ============================================================================
# Script de Test d'Authentification par Rôle - Online Pharmacy
# ============================================================================
# Ce script teste l'authentification et les accès aux endpoints pour chaque rôle
# Rôles disponibles : USER, PHARMACIST, ADMIN, LIVREUR
# ============================================================================

param(
    [string]$BaseUrl = "http://localhost",
    [string]$UserServicePort = "8084",
    [string]$CommandeServicePort = "8081",
    [string]$LivraisonServicePort = "8082"
)

# Couleurs pour l'affichage
$colors = @{
    'Success' = 'Green'
    'Error'   = 'Red'
    'Info'    = 'Cyan'
    'Warning' = 'Yellow'
    'Header'  = 'Magenta'
}

function Write-ColorOutput($message, $type = 'Info') {
    Write-Host $message -ForegroundColor $colors[$type]
}

function Write-Section($title) {
    Write-Host ""
    Write-ColorOutput "╔════════════════════════════════════════════════════════════════╗" -Header
    Write-ColorOutput "║ $($title.PadRight(62)) ║" -Header
    Write-ColorOutput "╚════════════════════════════════════════════════════════════════╝" -Header
}

function Invoke-ApiCall($uri, $method = 'Get', $body = $null, $token = $null) {
    try {
        $headers = @{
            'Content-Type' = 'application/json'
        }
        
        if ($token) {
            $headers['Authorization'] = "Bearer $token"
        }
        
        $params = @{
            Uri     = $uri
            Method  = $method
            Headers = $headers
        }
        
        if ($body -and ($method -eq 'Post' -or $method -eq 'Put')) {
            $params['Body'] = $body | ConvertTo-Json
        }
        
        $response = Invoke-RestMethod @params
        return @{
            Success = $true
            Data    = $response
            Status  = 200
        }
    } catch {
        return @{
            Success = $false
            Error   = $_.Exception.Message
            Status  = $_.Exception.Response.StatusCode
        }
    }
}

# ============================================================================
# 1. CRÉER DES UTILISATEURS DE TEST POUR CHAQUE RÔLE
# ============================================================================

Write-Section "ÉTAPE 1 : Création des Utilisateurs de Test"

$userServiceUrl = "$BaseUrl`:$UserServicePort"
$commandeServiceUrl = "$BaseUrl`:$CommandeServicePort"
$livraisonServiceUrl = "$BaseUrl`:$LivraisonServicePort"

# Données de test
$testUsers = @{
    'USER' = @{
        name     = 'User Client'
        email    = "test.client.$(Get-Random 10000)@example.com"
        password = 'Test@1234'
        telephone = '0600000001'
    }
    'PHARMACIST' = @{
        name     = 'Pharmaciste Test'
        email    = "test.pharmacien.$(Get-Random 10000)@example.com"
        password = 'Test@1234'
        telephone = '0601000001'
    }
    'ADMIN' = @{
        name     = 'Admin Test'
        email    = "test.admin.$(Get-Random 10000)@example.com"
        password = 'Test@1234'
        telephone = '0602000001'
    }
    'LIVREUR' = @{
        name     = 'Livreur Test'
        email    = "test.livreur.$(Get-Random 10000)@example.com"
        password = 'Test@1234'
        telephone = '0603000001'
    }
}

$tokens = @{}
$userIds = @{}

foreach ($role in $testUsers.Keys) {
    $user = $testUsers[$role]
    $names = $user.name -split ' '
    
    Write-Host "`nInscription $role..." -ForegroundColor Yellow
    
    $registerBody = @{
        prenom    = $names[0]
        nom       = $names[1]
        email     = $user.email
        password  = $user.password
        telephone = $user.telephone
    } | ConvertTo-Json
    
    if ($role -eq 'LIVREUR') {
        # Enregistrement spécifique pour livreur
        $registerUrl = "$userServiceUrl/api/auth/register-livreur"
    } else {
        # Enregistrement standard pour autres rôles
        $registerUrl = "$userServiceUrl/api/auth/register"
    }
    
    $registerResult = Invoke-ApiCall -Uri $registerUrl -Method Post -Body $registerBody
    
    if ($registerResult.Success) {
        $tokens[$role] = $registerResult.Data.token
        $userIds[$role] = $registerResult.Data.id
        Write-ColorOutput "✓ $role créé avec succès - Email: $($user.email)" -Success
        Write-ColorOutput "  Token reçu: $($tokens[$role].Substring(0, 50))..." -Info
    } else {
        Write-ColorOutput "✗ Erreur création $role : $($registerResult.Error)" -Error
    }
}

# ============================================================================
# 2. TEST DES ENDPOINTS PAR RÔLE
# ============================================================================

Write-Section "ÉTAPE 2 : Test des Endpoints par Rôle"

# Définir les endpoints à tester et les rôles autorisés
$endpoints = @(
    @{
        Name      = 'Lister les Livraisons'
        Url       = "$livraisonServiceUrl/api/livraisons"
        Method    = 'Get'
        AllowedRoles = @('USER', 'LIVREUR', 'PHARMACIST', 'ADMIN')  # Tous autorisés pour le moment
        Description = 'Récupère toutes les livraisons'
    },
    @{
        Name      = 'Lister les Commandes'
        Url       = "$commandeServiceUrl/api/commandes"
        Method    = 'Get'
        AllowedRoles = @('USER', 'LIVREUR', 'PHARMACIST', 'ADMIN')
        Description = 'Récupère toutes les commandes'
    },
    @{
        Name      = 'Lister les Livreurs Disponibles'
        Url       = "$userServiceUrl/api/livreurs/available"
        Method    = 'Get'
        AllowedRoles = @('PHARMACIST', 'ADMIN')
        Description = 'Liste les livreurs disponibles (admin/pharmacien seulement)'
    },
    @{
        Name      = 'Créer une Commande'
        Url       = "$commandeServiceUrl/api/commandes"
        Method    = 'Post'
        AllowedRoles = @('USER', 'PHARMACIST', 'ADMIN')
        Body      = @{
            clientNom          = 'Test Client'
            clientEmail        = 'test@example.com'
            clientTelephone    = '0600000000'
            adresseLivraison   = '10 Rue Test, 75001 Paris'
            modeLivraison      = 'STANDARD'
            commentaire        = 'Test commande'
            lignes             = @()
        }
        Description = 'Créer une nouvelle commande'
    },
    @{
        Name      = 'S''Enregistrer comme Livreur'
        Url       = "$userServiceUrl/api/livreurs/register"
        Method    = 'Post'
        AllowedRoles = @('USER', 'ADMIN')
        Body      = @{
            prenom                = 'Test'
            nom                   = 'Livreur'
            email                 = "test.new.livreur.$(Get-Random 10000)@example.com"
            password              = 'Test@1234'
            telephone             = '0604000001'
            vehicule              = 'Moto'
            numeroImmatriculation = 'TEST-01'
            latitudeActuelle      = 33.57
            longitudeActuelle     = -7.59
        }
        Description = 'Enregistrer un nouveau profil livreur'
    }
)

# Résultats globaux
$testResults = @{}

foreach ($role in $testUsers.Keys) {
    $testResults[$role] = @{
        'Success'     = 0
        'Failed'      = 0
        'Unauthorized' = 0
        'Details'     = @()
    }
}

foreach ($endpoint in $endpoints) {
    Write-Host "`n" + ("─" * 70) -ForegroundColor Gray
    Write-ColorOutput "📍 Endpoint: $($endpoint.Name)" -Header
    Write-ColorOutput "   Description: $($endpoint.Description)" -Info
    Write-ColorOutput "   URL: $($endpoint.Url)" -Info
    Write-ColorOutput "   Rôles autorisés: $($endpoint.AllowedRoles -join ', ')" -Warning
    
    foreach ($role in $testUsers.Keys) {
        $token = $tokens[$role]
        $result = Invoke-ApiCall -Uri $endpoint.Url -Method $endpoint.Method -Body $endpoint.Body -Token $token
        
        $isAllowed = $endpoint.AllowedRoles -contains $role
        $wasSuccessful = $result.Success
        
        if ($wasSuccessful -eq $isAllowed) {
            # Cas correct : autorisé et succès, ou non autorisé et erreur
            Write-ColorOutput "   ✓ $role : Accès correct (Status: $($result.Status))" -Success
            $testResults[$role]['Success']++
        } else {
            # Cas incorrect
            if ($wasSuccessful -and -not $isAllowed) {
                Write-ColorOutput "   ⚠ $role : Accès non autorisé mais obtenu ! (Status: 200)" -Warning
                $testResults[$role]['Failed']++
            } elseif (-not $wasSuccessful -and $isAllowed) {
                Write-ColorOutput "   ✗ $role : Accès autorisé mais refusé (Status: $($result.Status))" -Error
                $testResults[$role]['Failed']++
            }
        }
        
        $testResults[$role]['Details'] += @{
            Endpoint = $endpoint.Name
            Status   = $result.Status
            Success  = $result.Success
            Message  = if ($result.Success) { "OK" } else { $result.Error }
        }
    }
}

# ============================================================================
# 3. TEST DE CONNEXION / LOGIN
# ============================================================================

Write-Section "ÉTAPE 3 : Test de Connexion (Login)"

foreach ($role in $testUsers.Keys) {
    $user = $testUsers[$role]
    
    $loginBody = @{
        email    = $user.email
        password = $user.password
    } | ConvertTo-Json
    
    $loginUrl = "$userServiceUrl/api/auth/login"
    $loginResult = Invoke-ApiCall -Uri $loginUrl -Method Post -Body $loginBody
    
    if ($loginResult.Success) {
        $loginData = $loginResult.Data
        Write-ColorOutput "✓ $role Login réussi" -Success
        Write-ColorOutput "  Email: $($loginData.email)" -Info
        Write-ColorOutput "  ID: $($loginData.id)" -Info
        Write-ColorOutput "  Rôle: $($loginData.role)" -Info
    } else {
        Write-ColorOutput "✗ $role Login échoué: $($loginResult.Error)" -Error
    }
}

# ============================================================================
# 4. RÉSUMÉ DES RÉSULTATS
# ============================================================================

Write-Section "RÉSUMÉ DES TESTS D'AUTHENTIFICATION"

Write-Host ""
Write-ColorOutput "Statistiques globales:" -Header
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

$totalTests = 0
$totalSuccess = 0
$totalFailed = 0

foreach ($role in $testResults.Keys) {
    $stats = $testResults[$role]
    $total = $stats['Success'] + $stats['Failed']
    $percentage = if ($total -gt 0) { [math]::Round(($stats['Success'] / $total) * 100, 2) } else { 0 }
    
    $totalTests += $total
    $totalSuccess += $stats['Success']
    $totalFailed += $stats['Failed']
    
    if ($percentage -eq 100) {
        Write-ColorOutput "├─ $role : $($stats['Success'])/$total tests réussis ($percentage%)" -Success
    } elseif ($percentage -ge 50) {
        Write-ColorOutput "├─ $role : $($stats['Success'])/$total tests réussis ($percentage%)" -Warning
    } else {
        Write-ColorOutput "├─ $role : $($stats['Success'])/$total tests réussis ($percentage%)" -Error
    }
}

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
$globalPercentage = if ($totalTests -gt 0) { [math]::Round(($totalSuccess / $totalTests) * 100, 2) } else { 0 }

if ($globalPercentage -eq 100) {
    Write-ColorOutput "✓ RÉSULTAT GLOBAL: $totalSuccess/$totalTests tests réussis ($globalPercentage%)" -Success
} elseif ($globalPercentage -ge 70) {
    Write-ColorOutput "⚠ RÉSULTAT GLOBAL: $totalSuccess/$totalTests tests réussis ($globalPercentage%)" -Warning
} else {
    Write-ColorOutput "✗ RÉSULTAT GLOBAL: $totalSuccess/$totalTests tests réussis ($globalPercentage%)" -Error
}

Write-Host ""
Write-ColorOutput "Données utilisateurs de test créés:" -Header
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

foreach ($role in $testUsers.Keys) {
    $user = $testUsers[$role]
    Write-Host "├─ $role"
    Write-Host "│  Email: $($user.email)"
    Write-Host "│  ID: $($userIds[$role])"
    Write-Host "│"
}

Write-Host ""
Write-ColorOutput "Test terminé !" -Success
Write-Host ""
