# Test d'Autorisation par Role
# Script d'affichage de la matrice de permissions

Write-Host ""
Write-Host "========== MATRICE DE PERMISSIONS PAR ROLE ==========" -ForegroundColor Magenta

# USER
Write-Host ""
Write-Host "ROLE: USER - Client standard" -ForegroundColor Cyan
Write-Host "PERMISSIONS:"  -ForegroundColor Green
Write-Host "  - Consulter ses propres commandes"
Write-Host "  - Consulter l'historique de livraison"
Write-Host "  - Suivre une livraison en cours"
Write-Host "  - Creer une commande"
Write-Host "  - Consulter les produits"
Write-Host "RESTRICTIONS:" -ForegroundColor Red
Write-Host "  - Ne peut pas voir les commandes des autres clients"
Write-Host "  - Ne peut pas assigner de livreur"
Write-Host "  - Ne peut pas modifier le statut d'une commande"

# LIVREUR
Write-Host ""
Write-Host "ROLE: LIVREUR - Livreur/Coursier" -ForegroundColor Cyan
Write-Host "PERMISSIONS:" -ForegroundColor Green
Write-Host "  - Consulter ses livraisons assignees"
Write-Host "  - Mettre a jour sa position GPS"
Write-Host "  - Changer son statut (disponible/occupe)"
Write-Host "  - Consulter l'itineraire detaille"
Write-Host "  - Recuperer les coordonnees des clients"
Write-Host "RESTRICTIONS:" -ForegroundColor Red
Write-Host "  - Ne peut pas creer de commandes"
Write-Host "  - Ne peut pas assigner d'autres livreurs"
Write-Host "  - Ne peut pas consulter les commandes des autres"

# PHARMACIST
Write-Host ""
Write-Host "ROLE: PHARMACIST - Pharmacien/Preparateur" -ForegroundColor Cyan
Write-Host "PERMISSIONS:" -ForegroundColor Green
Write-Host "  - Consulter toutes les commandes"
Write-Host "  - Changer le statut des commandes"
Write-Host "  - Consulter tous les livreurs"
Write-Host "  - Assigner des livreurs aux commandes"
Write-Host "  - Consulter les stocks produits"
Write-Host "RESTRICTIONS:" -ForegroundColor Red
Write-Host "  - Ne peut pas creer de nouveaux produits"
Write-Host "  - Ne peut pas modifier les tarifs"
Write-Host "  - Ne peut pas gerer les utilisateurs"

# ADMIN
Write-Host ""
Write-Host "ROLE: ADMIN - Administrateur systeme" -ForegroundColor Cyan
Write-Host "PERMISSIONS:" -ForegroundColor Green
Write-Host "  - Acces complet a tous les endpoints"
Write-Host "  - Creer/modifier/supprimer des utilisateurs"
Write-Host "  - Gerer les roles et permissions"
Write-Host "  - Consulter les logs et statistiques"
Write-Host "  - Configurer le systeme"
Write-Host "RESTRICTIONS:" -ForegroundColor Red
Write-Host "  - Aucune restriction (excepte les operations systeme critiques)"

Write-Host ""
Write-Host "========== MATRICE D'ENDPOINTS PAR ROLE ==========" -ForegroundColor Magenta

# Authentication
Write-Host ""
Write-Host "--- AUTHENTICATION ---" -ForegroundColor Yellow
Write-Host "POST /api/auth/register" -ForegroundColor Cyan
Write-Host "  PUBLIC (tous) - Creer un compte utilisateur"
Write-Host "POST /api/auth/login" -ForegroundColor Cyan
Write-Host "  PUBLIC (tous) - Se connecter"

# Livreurs
Write-Host ""
Write-Host "--- LIVREURS ---" -ForegroundColor Yellow
Write-Host "GET /api/livreurs/available" -ForegroundColor Cyan
Write-Host "  PHARMACIST, ADMIN - Lister les livreurs disponibles"
Write-Host "POST /api/livreurs/register" -ForegroundColor Cyan
Write-Host "  ADMIN - Enregistrer un nouveau livreur"
Write-Host "PUT /api/livreurs/{id}/position" -ForegroundColor Cyan
Write-Host "  LIVREUR, ADMIN - Mettre a jour la position GPS"
Write-Host "PUT /api/livreurs/{id}/statut" -ForegroundColor Cyan
Write-Host "  LIVREUR, ADMIN - Changer le statut du livreur"

# Commandes
Write-Host ""
Write-Host "--- COMMANDES ---" -ForegroundColor Yellow
Write-Host "POST /api/commandes" -ForegroundColor Cyan
Write-Host "  USER, PHARMACIST, ADMIN - Creer une nouvelle commande"
Write-Host "GET /api/commandes" -ForegroundColor Cyan
Write-Host "  PHARMACIST, ADMIN - Lister toutes les commandes"
Write-Host "GET /api/commandes/{id}" -ForegroundColor Cyan
Write-Host "  USER, PHARMACIST, ADMIN - Recuperer une commande"
Write-Host "PUT /api/commandes/{id}/statut" -ForegroundColor Cyan
Write-Host "  PHARMACIST, ADMIN - Changer le statut d'une commande"

# Livraisons
Write-Host ""
Write-Host "--- LIVRAISONS ---" -ForegroundColor Yellow
Write-Host "GET /api/livraisons" -ForegroundColor Cyan
Write-Host "  PHARMACIST, ADMIN - Lister toutes les livraisons"
Write-Host "GET /api/livraisons/{id}" -ForegroundColor Cyan
Write-Host "  LIVREUR, PHARMACIST, ADMIN - Recuperer une livraison"
Write-Host "GET /api/livraisons/commande/{commandeId}" -ForegroundColor Cyan
Write-Host "  USER, LIVREUR, PHARMACIST, ADMIN - Livraison d'une commande"
Write-Host "PUT /api/livraisons/{id}/statut" -ForegroundColor Cyan
Write-Host "  PHARMACIST, ADMIN - Changer le statut d'une livraison"

# Itineraires
Write-Host ""
Write-Host "--- ITINERAIRES ---" -ForegroundColor Yellow
Write-Host "GET /api/itineraires/{livraisonId}" -ForegroundColor Cyan
Write-Host "  LIVREUR, PHARMACIST, ADMIN - Obtenir l'itineraire"
Write-Host "GET /api/itineraires/map/{livraisonId}" -ForegroundColor Cyan
Write-Host "  LIVREUR, PHARMACIST, ADMIN - Donnees pour carte"
Write-Host "GET /api/itineraires/pharmacie" -ForegroundColor Cyan
Write-Host "  PUBLIC (tous) - Position de la pharmacie"

Write-Host ""
Write-Host "========== RECOMMANDATIONS DE SECURITE ==========" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Implementer @PreAuthorize ou @Secured sur chaque endpoint"
Write-Host "2. Utiliser les roles definis dans Role.java"
Write-Host "3. Valider les permissions au niveau du service"
Write-Host "4. Logger toutes les tentatives d'acces non autorise"
Write-Host "5. Implementer un systeme de rate-limiting"
Write-Host "6. Ajouter des tests unitaires pour chaque role/endpoint"
Write-Host ""
Write-Host "Test complete!" -ForegroundColor Green
