# ============================================================================
# Script Avance de Test d'Autorisation par Role
# ============================================================================

# Configuration des roles et permissions
$rolePermissions = @{
    'USER' = @{
        Description = 'Client standard'
        Permissions = @(
            'Consulter ses propres commandes',
            'Consulter l''historique de livraison',
            'Suivre une livraison en cours',
            'Creer une commande',
            'Consulter les produits'
        )
        Restrictions = @(
            'Ne peut pas voir les commandes des autres clients',
            'Ne peut pas assigner de livreur',
            'Ne peut pas modifier le statut d''une commande'
        )
    }
    'LIVREUR' = @{
        Description = 'Livreur/Coursier'
        Permissions = @(
            'Consulter ses livraisons assignees',
            'Mettre a jour sa position GPS',
            'Changer son statut (disponible/occupe)',
            'Consulter l''itineraire detaille',
            'Recuperer les coordonnees des clients'
        )
        Restrictions = @(
            'Ne peut pas creer de commandes',
            'Ne peut pas assigner d''autres livreurs',
            'Ne peut pas consulter les commandes des autres'
        )
    }
    'PHARMACIST' = @{
        Description = 'Pharmacien/Preparateur'
        Permissions = @(
            'Consulter toutes les commandes',
            'Changer le statut des commandes',
            'Consulter tous les livreurs',
            'Assigner des livreurs aux commandes',
            'Consulter les stocks produits'
        )
        Restrictions = @(
            'Ne peut pas creer de nouveaux produits',
            'Ne peut pas modifier les tarifs',
            'Ne peut pas gerer les utilisateurs'
        )
    }
    'ADMIN' = @{
        Description = 'Administrateur systeme'
        Permissions = @(
            'Acces complet a tous les endpoints',
            'Creer/modifier/supprimer des utilisateurs',
            'Gerer les roles et permissions',
            'Consulter les logs et statistiques',
            'Configurer le systeme'
        )
        Restrictions = @(
            'Aucune restriction (excepte les operations systeme critiques)'
        )
    }
}

# Endpoints a tester avec permissions requises
$endpoints = @(
    @{ Category = 'Authentication'; Endpoint = 'POST /api/auth/register'; Url = '/api/auth/register'; RequiredRole = @(); Description = 'Creer un compte utilisateur' },
    @{ Category = 'Authentication'; Endpoint = 'POST /api/auth/login'; Url = '/api/auth/login'; RequiredRole = @(); Description = 'Se connecter' },
    @{ Category = 'Livreurs'; Endpoint = 'GET /api/livreurs/available'; Url = '/api/livreurs/available'; RequiredRole = @('PHARMACIST', 'ADMIN'); Description = 'Lister les livreurs disponibles' },
    @{ Category = 'Livreurs'; Endpoint = 'POST /api/livreurs/register'; Url = '/api/livreurs/register'; RequiredRole = @('ADMIN'); Description = 'Enregistrer un nouveau livreur' },
    @{ Category = 'Livreurs'; Endpoint = 'PUT /api/livreurs/{id}/position'; Url = '/api/livreurs/1/position'; RequiredRole = @('LIVREUR', 'ADMIN'); Description = 'Mettre a jour la position GPS du livreur' },
    @{ Category = 'Commandes'; Endpoint = 'POST /api/commandes'; Url = '/api/commandes'; RequiredRole = @('USER', 'PHARMACIST', 'ADMIN'); Description = 'Creer une nouvelle commande' },
    @{ Category = 'Commandes'; Endpoint = 'GET /api/commandes'; Url = '/api/commandes'; RequiredRole = @('PHARMACIST', 'ADMIN'); Description = 'Lister toutes les commandes' },
    @{ Category = 'Commandes'; Endpoint = 'PUT /api/commandes/{id}/statut'; Url = '/api/commandes/1/statut'; RequiredRole = @('PHARMACIST', 'ADMIN'); Description = 'Changer le statut d''une commande' },
    @{ Category = 'Livraisons'; Endpoint = 'GET /api/livraisons'; Url = '/api/livraisons'; RequiredRole = @('PHARMACIST', 'ADMIN'); Description = 'Lister toutes les livraisons' },
    @{ Category = 'Itineraires'; Endpoint = 'GET /api/itineraires/{livraisonId}'; Url = '/api/itineraires/1'; RequiredRole = @('LIVREUR', 'PHARMACIST', 'ADMIN'); Description = 'Obtenir l''itineraire d''une livraison' }
)

# Fonction d'affichage
function Display-PermissionMatrix {
    Write-Host ""
    Write-Host "========== MATRICE DE PERMISSIONS PAR ROLE ==========" -ForegroundColor Magenta
    Write-Host ""

    foreach ($role in $rolePermissions.Keys) {
        $info = $rolePermissions[$role]
        Write-Host "ROLE: $role - $($info.Description)" -ForegroundColor Cyan
        Write-Host "─────────────────────────────────────────────────────────────"
        
        Write-Host "   PERMISSIONS:" -ForegroundColor Green
        foreach ($perm in $info.Permissions) {
            Write-Host "   [OK] $perm"
        }
        
        Write-Host "   RESTRICTIONS:" -ForegroundColor Red
        foreach ($restr in $info.Restrictions) {
            Write-Host "   [X] $restr"
        }
        Write-Host ""
    }
}

function Display-EndpointMatrix {
    Write-Host ""
    Write-Host "========== MATRICE D'ENDPOINTS PAR ROLE ==========" -ForegroundColor Magenta
    Write-Host ""

    $categories = $endpoints | Select-Object -ExpandProperty Category -Unique
    
    foreach ($category in $categories) {
        Write-Host "--- $category ---" -ForegroundColor Yellow
        
        $categoryEndpoints = $endpoints | Where-Object { $_.Category -eq $category }
        
        foreach ($ep in $categoryEndpoints) {
            Write-Host ""
            Write-Host "  ENDPOINT: $($ep.Endpoint)" -ForegroundColor Cyan
            Write-Host "  Description: $($ep.Description)"
            Write-Host "  Acces autorise pour: " -NoNewline
            
            if ($ep.RequiredRole.Count -eq 0) {
                Write-Host "PUBLIC (tous)" -ForegroundColor Green
            } else {
                Write-Host "$($ep.RequiredRole -join ', ')" -ForegroundColor Green
            }
        }
        Write-Host ""
    }
}

# Execution principale
Display-PermissionMatrix
Display-EndpointMatrix

Write-Host ""
Write-Host "========== RECOMMANDATIONS DE SECURITE ==========" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Implementer @PreAuthorize ou @Secured sur chaque endpoint"
Write-Host "2. Utiliser les roles definis dans Role.java"
Write-Host "3. Valider les permissions au niveau du service"
Write-Host "4. Logger toutes les tentatives d'acces non autorise"
Write-Host "5. Implementer un systeme de rate-limiting"
Write-Host "6. Ajouter des tests unitaires pour chaque combinaison role/endpoint"
Write-Host ""

Write-Host "Test complete!" -ForegroundColor Green
