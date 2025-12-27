# Script: scripts\run_livreur_check.ps1
# Usage: powershell -ExecutionPolicy Bypass -File .\scripts\run_livreur_check.ps1
# Démarre les services essentiels dans de nouvelles fenêtres PowerShell,
# attend leurs endpoints de health, crée un livreur démo, réalise login,
# et appelle les endpoints livreur / livraisons pour vérifier l'authentification.

function Start-ServiceWindow {
    param(
        [string]$workingDir,
        [string]$command,
        [string]$title
    )
    Write-Host "Starting $title in new window (cd $workingDir)" -ForegroundColor Cyan
    $args = "-NoExit","-Command","cd '$workingDir'; $command"
    Start-Process powershell -ArgumentList $args -WindowStyle Normal
}

function Wait-ForHttp {
    param(
        [string]$url,
        [int]$timeoutSec = 60
    )
    $start = Get-Date
    while ((Get-Date) -lt $start.AddSeconds($timeoutSec)) {
        try {
            $r = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop
            Write-Host "[OK] $url (HTTP $($r.StatusCode))" -ForegroundColor Green
            return $true
        } catch {
            Write-Host "Waiting for $url ..." -ForegroundColor Yellow
            Start-Sleep -Seconds 2
        }
    }
    Write-Host "[TIMEOUT] $url not available after $timeoutSec seconds" -ForegroundColor Red
    return $false
}

# Paths (adaptez si votre dépôt n'est pas à la racine attendue)
$root = (Get-Location).Path
$eurekaDir = Join-Path $root 'eureka-server'
$userDir = Join-Path $root 'user-service'
$commandeDir = Join-Path $root 'commande-service'
$livraisonDir = Join-Path $root 'livraison-service'
$gatewayDir = Join-Path $root 'api-gateway'

# Commands to run (mvnw.cmd present) - no tests to speed up
$runCmd = '.\\mvnw.cmd -DskipTests spring-boot:run'

# Start services in new windows
Start-ServiceWindow -workingDir $eurekaDir -command $runCmd -title 'eureka-server'
Start-Sleep -Seconds 3
Start-ServiceWindow -workingDir $userDir -command $runCmd -title 'user-service'
Start-Sleep -Seconds 3
Start-ServiceWindow -workingDir $commandeDir -command $runCmd -title 'commande-service'
Start-Sleep -Seconds 3
Start-ServiceWindow -workingDir $livraisonDir -command $runCmd -title 'livraison-service'
Start-Sleep -Seconds 3
Start-ServiceWindow -workingDir $gatewayDir -command $runCmd -title 'api-gateway'

Write-Host "Services démarrés (fenêtres séparées). Je vais maintenant vérifier les endpoints de health." -ForegroundColor Cyan

# Wait for health endpoints
$ok = $true
$ok = $ok -and (Wait-ForHttp -url 'http://localhost:8761/' -timeoutSec 60)
$ok = $ok -and (Wait-ForHttp -url 'http://localhost:8084/api/auth/test' -timeoutSec 60)
$ok = $ok -and (Wait-ForHttp -url 'http://localhost:8083/actuator/health' -timeoutSec 60)
$ok = $ok -and (Wait-ForHttp -url 'http://localhost:8080/api/auth/test' -timeoutSec 60)

if (-not $ok) {
    Write-Host "Au moins un service n'est pas prêt — regardez les consoles des fenêtres PowerShell démarrées pour les logs." -ForegroundColor Red
    exit 2
}

Write-Host "Tous les services répondent, lancement des tests d'API (création / login / endpoints livreur)" -ForegroundColor Green

# Create demo livreur
try {
    $create = Invoke-RestMethod -Uri 'http://localhost:8084/api/auth/create-livreur-demo' -UseBasicParsing -ErrorAction Stop
    Write-Host "create-livreur-demo: OK" -ForegroundColor Green
    $create | ConvertTo-Json -Depth 6 | Write-Host
} catch {
    Write-Host "create-livreur-demo failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Login
try {
    $loginBody = @{ email = 'demo.livreur@example.com'; password = 'demo1234' } | ConvertTo-Json
    $loginResp = Invoke-RestMethod -Uri 'http://localhost:8084/api/auth/login' -Method POST -Headers @{ 'Content-Type'='application/json' } -Body $loginBody -UseBasicParsing -ErrorAction Stop
    Write-Host "login: OK" -ForegroundColor Green
    $loginResp | ConvertTo-Json -Depth 6 | Write-Host
    $token = $loginResp.token
} catch {
    Write-Host "login failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 3
}

# Decode token payload to get user id if present
function Decode-JwtPayload {
    param([string]$token)
    $parts = $token -split '\.'
    if ($parts.Length -lt 2) { return $null }
    $payload = $parts[1]
    $padded = $payload + ('=' * ((4 - ($payload.Length % 4)) % 4))
    $bytes = [System.Convert]::FromBase64String($padded.Replace('-','+').Replace('_','/'))
    return [System.Text.Encoding]::UTF8.GetString($bytes) | ConvertFrom-Json
}

$claims = Decode-JwtPayload -token $token
if ($claims -ne $null) {
    Write-Host "Token claims:" -ForegroundColor Cyan
    $claims | ConvertTo-Json -Depth 6 | Write-Host
} else {
    Write-Host "Impossible de décoder le token." -ForegroundColor Yellow
}

# Call livreur endpoint get by userId if claim present
$userId = $null
if ($claims -ne $null) {
    if ($claims.userId) { $userId = $claims.userId } elseif ($claims.sub) { $userId = $claims.sub }
}

if ($userId) {
    Write-Host "Appel /api/livreurs/user/$userId" -ForegroundColor Cyan
    try {
        $hdr = @{ 'Authorization' = "Bearer $token" }
        $res = Invoke-RestMethod -Uri "http://localhost:8084/api/livreurs/user/$userId" -Headers $hdr -UseBasicParsing -ErrorAction Stop
        Write-Host "GET /api/livreurs/user/$userId OK" -ForegroundColor Green
        $res | ConvertTo-Json -Depth 6 | Write-Host
    } catch {
        Write-Host "GET /api/livreurs/user/$userId failed: $($_.Exception.Message)" -ForegroundColor Red
    }
} else {
    Write-Host "Aucun userId trouvé dans le token: ne peut pas appeler /api/livreurs/user/{id}" -ForegroundColor Yellow
}

# Call gateway livraisons endpoint (may forward to livraison-service)
Write-Host "Appel gateway /api/livraisons (avec token)" -ForegroundColor Cyan
try {
    $res2 = Invoke-RestMethod -Uri 'http://localhost:8080/api/livraisons' -Headers @{ 'Authorization' = "Bearer $token" } -UseBasicParsing -ErrorAction Stop
    Write-Host "Gateway /api/livraisons OK" -ForegroundColor Green
    $res2 | ConvertTo-Json -Depth 6 | Write-Host
} catch {
    Write-Host "Gateway /api/livraisons failed: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "\nTESTS TERMINÉS : regardez ci‑dessous le résumé et les données imprimées." -ForegroundColor Cyan
Write-Host "- Si vous voyez des erreurs, ouvrez les fenêtres PowerShell des services concernés et regardez les stacktraces." -ForegroundColor Yellow
Write-Host "- Eureka UI: http://localhost:8761/  (vérifier que les services sont inscrits)" -ForegroundColor Yellow

# End of script

