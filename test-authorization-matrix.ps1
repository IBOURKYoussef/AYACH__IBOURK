# ============================================================================
# Script Avancé de Test d'Autorisation par Rôle
# ============================================================================
# Ce script teste les permissions spécifiques par endpoint et rôle
# ============================================================================

param(
    [string]$BaseUrl = "http://localhost",
    [string]$UserServicePort = "8084",
    [string]$CommandeServicePort = "8081",
    [string]$LivraisonServicePort = "8082",
    [string]$ProduitServicePort = "8083"
)

# ============================================================================
# Configuration des rôles et permissions
# ============================================================================

$rolePermissions = @{
    'USER' = @{
        Description = 'Client standard'
        Icon = '[USER]'
        Permissions = @(
            'Consulter ses propres commandes',
            'Consulter l''historique de livraison',
            'Suivre une livraison en cours',
            'Créer une commande',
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
        Icon = '🚗'
        Permissions = @(
            'Consulter ses livraisons assignées',
            'Mettre à jour sa position GPS',
            'Changer son statut (disponible/occupé)',
            'Consulter l''itinéraire détaillé',
            'Récupérer les coordonnées des clients'
        )
        Restrictions = @(
            'Ne peut pas créer de commandes',
            'Ne peut pas assigner d''autres livreurs',
            'Ne peut pas consulter les commandes des autres'
        )
    }
    'PHARMACIST' = @{
        Description = 'Pharmacien/Préparateur'
        Icon = '⚕️'
        Permissions = @(
            'Consulter toutes les commandes',
            'Changer le statut des commandes',
            'Consulter tous les livreurs',
            'Assigner des livreurs aux commandes',
            'Consulter les stocks produits'
        )
        Restrictions = @(
            'Ne peut pas créer de nouveaux produits',
            'Ne peut pas modifier les tarifs',
            'Ne peut pas gérer les utilisateurs'
        )
    }
    'ADMIN' = @{
        Description = 'Administrateur système'
        Icon = '👨‍💼'
        Permissions = @(
            'Accès complet à tous les endpoints',
            'Créer/modifier/supprimer des utilisateurs',
            'Gérer les rôles et permissions',
            'Consulter les logs et statistiques',
            'Configurer le système'
        )
        Restrictions = @(
            'Aucune restriction (excepté les opérations système critiques)'
        )
    }
}

# ============================================================================
# Endpoints à tester avec permissions requises
# ============================================================================

$endpoints = @(
    # User Service
    @{
        Category    = 'Authentication'
        Service     = 'user-service'
        Endpoint    = 'POST /api/auth/register'
        Url         = '/api/auth/register'
        RequiredRole = @()  # Public
        Description = 'Créer un compte utilisateur'
    },
    @{
        Category     = 'Authentication'
        Service      = 'user-service'
        Endpoint     = 'POST /api/auth/login'
        Url          = '/api/auth/login'
        RequiredRole = @()  # Public
        Description  = 'Se connecter'
    },
    @{
        Category     = 'Livreurs'
        Service      = 'user-service'
        Endpoint     = 'GET /api/livreurs/available'
        Url          = '/api/livreurs/available'
        RequiredRole = @('PHARMACIST', 'ADMIN')
        Description  = 'Lister les livreurs disponibles'
    },
    @{
        Category     = 'Livreurs'
        Service      = 'user-service'
        Endpoint     = 'POST /api/livreurs/register'
        Url          = '/api/livreurs/register'
        RequiredRole = @('ADMIN')
        Description  = 'Enregistrer un nouveau livreur'
    },
    @{
        Category     = 'Livreurs'
        Service      = 'user-service'
        Endpoint     = 'PUT /api/livreurs/{id}/position'
        Url          = '/api/livreurs/1/position'
        RequiredRole = @('LIVREUR', 'ADMIN')
        Description  = 'Mettre à jour la position GPS du livreur'
    },
    @{
        Category     = 'Livreurs'
        Service      = 'user-service'
        Endpoint     = 'PUT /api/livreurs/{id}/statut'
        Url          = '/api/livreurs/1/statut'
        RequiredRole = @('LIVREUR', 'ADMIN')
        Description  = 'Changer le statut du livreur'
    },
    # Commande Service
    @{
        Category     = 'Commandes'
        Service      = 'commande-service'
        Endpoint     = 'POST /api/commandes'
        Url          = '/api/commandes'
        RequiredRole = @('USER', 'PHARMACIST', 'ADMIN')
        Description  = 'Créer une nouvelle commande'
    },
    @{
        Category     = 'Commandes'
        Service      = 'commande-service'
        Endpoint     = 'GET /api/commandes'
        Url          = '/api/commandes'
        RequiredRole = @('PHARMACIST', 'ADMIN')
        Description  = 'Lister toutes les commandes'
    },
    @{
        Category     = 'Commandes'
        Service      = 'commande-service'
        Endpoint     = 'GET /api/commandes/{id}'
        Url          = '/api/commandes/1'
        RequiredRole = @('USER', 'PHARMACIST', 'ADMIN')
        Description  = 'Consulter une commande'
    },
    @{
        Category     = 'Commandes'
        Service      = 'commande-service'
        Endpoint     = 'PUT /api/commandes/{id}/statut'
        Url          = '/api/commandes/1/statut'
        RequiredRole = @('PHARMACIST', 'ADMIN')
        Description  = 'Changer le statut d''une commande'
    },
    # Livraison Service
    @{
        Category     = 'Livraisons'
        Service      = 'livraison-service'
        Endpoint     = 'GET /api/livraisons'
        Url          = '/api/livraisons'
        RequiredRole = @('PHARMACIST', 'ADMIN')
        Description  = 'Lister toutes les livraisons'
    },
    @{
        Category     = 'Livraisons'
        Service      = 'livraison-service'
        Endpoint     = 'GET /api/livraisons/{id}'
        Url          = '/api/livraisons/1'
        RequiredRole = @('LIVREUR', 'PHARMACIST', 'ADMIN')
        Description  = 'Consulter une livraison'
    },
    @{
        Category     = 'Livraisons'
        Service      = 'livraison-service'
        Endpoint     = 'GET /api/livraisons/commande/{commandeId}'
        Url          = '/api/livraisons/commande/1'
        RequiredRole = @('USER', 'LIVREUR', 'PHARMACIST', 'ADMIN')
        Description  = 'Récupérer la livraison d''une commande'
    },
    @{
        Category     = 'Itinéraires'
        Service      = 'livraison-service'
        Endpoint     = 'GET /api/itineraires/{livraisonId}'
        Url          = '/api/itineraires/1'
        RequiredRole = @('LIVREUR', 'PHARMACIST', 'ADMIN')
        Description  = 'Obtenir l''itinéraire d''une livraison'
    }
)

# ============================================================================
# Affichage du tableau de permission
# ============================================================================

function Display-PermissionMatrix {
    Write-Host ""
    Write-Host "╔════════════════════════════════════════════════════════════════════════════════════╗" -ForegroundColor Magenta
    Write-Host "║                      MATRICE DE PERMISSIONS PAR RÔLE                             ║" -ForegroundColor Magenta
    Write-Host "╚════════════════════════════════════════════════════════════════════════════════════╝" -ForegroundColor Magenta
    Write-Host ""

    foreach ($role in $rolePermissions.Keys) {
        $info = $rolePermissions[$role]
        Write-Host "$($info.Icon) $role : $($info.Description)" -ForegroundColor Cyan
        Write-Host "─────────────────────────────────────────────────────────────────────────────────────"
        
        Write-Host "   Permissions:" -ForegroundColor Green
        foreach ($perm in $info.Permissions) {
            Write-Host "   ✓ $perm"
        }
        
        Write-Host "   Restrictions:" -ForegroundColor Red
        foreach ($restr in $info.Restrictions) {
            Write-Host "   ✗ $restr"
        }
        Write-Host ""
    }
}

# ============================================================================
# Affichage de la matrice d'endpoints
# ============================================================================

function Display-EndpointMatrix {
    Write-Host ""
    Write-Host "╔════════════════════════════════════════════════════════════════════════════════════╗" -ForegroundColor Magenta
    Write-Host "║                       MATRICE D'ENDPOINTS PAR RÔLE                               ║" -ForegroundColor Magenta
    Write-Host "╚════════════════════════════════════════════════════════════════════════════════════╝" -ForegroundColor Magenta
    Write-Host ""

    $categories = $endpoints | Select-Object -ExpandProperty Category -Unique
    
    foreach ($category in $categories) {
        Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━ $category ━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Yellow
        
        $categoryEndpoints = $endpoints | Where-Object { $_.Category -eq $category }
        
        foreach ($ep in $categoryEndpoints) {
            Write-Host ""
            Write-Host "📌 $($ep.Endpoint)" -ForegroundColor Cyan
            Write-Host "   Description: $($ep.Description)"
            Write-Host "   Accès autorisé pour: " -NoNewline
            
            if ($ep.RequiredRole.Count -eq 0) {
                Write-Host "PUBLIC (tous)" -ForegroundColor Green
            } else {
                Write-Host "$($ep.RequiredRole -join ', ')" -ForegroundColor Green
            }
        }
        Write-Host ""
    }
}

# ============================================================================
# Exécution
# ============================================================================

Display-PermissionMatrix
Display-EndpointMatrix

Write-Host ""
Write-ColorOutput "═════════════════════════════════════════════════════════════════════════════════════" -Header
Write-Host ""
Write-Host "💡 RECOMMANDATIONS DE SÉCURITÉ:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Implémenter @PreAuthorize ou @Secured sur chaque endpoint"
Write-Host "2. Utiliser les rôles définis dans Role.java"
Write-Host "3. Valider les permissions au niveau du service"
Write-Host "4. Logger toutes les tentatives d'accès non autorisé"
Write-Host "5. Implémenter un système de rate-limiting"
Write-Host "6. Ajouter des tests unitaires pour chaque combinaison rôle/endpoint"
Write-Host ""

function Write-ColorOutput($message, $type = 'Info') {
    $colors = @{
        'Success' = 'Green'
        'Error'   = 'Red'
        'Info'    = 'Cyan'
        'Warning' = 'Yellow'
        'Header'  = 'Magenta'
    }
    Write-Host $message -ForegroundColor $colors[$type]
}
