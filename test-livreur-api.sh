#!/bin/bash
# Script de test des endpoints Livreur
# Utiliser cURL pour tester les API

# Variables
BASE_URL="http://localhost:8080"
LIVREUR_EMAIL="jean.martin@delivery.fr"
LIVREUR_PASSWORD="password123"

echo "=========================================="
echo "TEST API LIVREUR - SCRIPT DE DÉMONSTRATION"
echo "=========================================="
echo ""

# 1. Enregistrer un livreur
echo "1️⃣  ENREGISTREMENT D'UN LIVREUR"
echo "POST /api/livreurs/register"
echo ""

LIVREUR_RESPONSE=$(curl -s -X POST "$BASE_URL/api/livreurs/register" \
  -H "Content-Type: application/json" \
  -d '{
    "prenom": "Jean",
    "nom": "Martin",
    "email": "'$LIVREUR_EMAIL'",
    "password": "'$LIVREUR_PASSWORD'",
    "telephone": "0612345678",
    "vehicule": "Moto",
    "numeroImmatriculation": "AB-123-CD"
  }')

echo "$LIVREUR_RESPONSE" | jq .
echo ""

# Extraire l'ID du livreur
LIVREUR_ID=$(echo "$LIVREUR_RESPONSE" | jq -r '.id')
USER_ID=$(echo "$LIVREUR_RESPONSE" | jq -r '.userId')

echo "Livreur créé avec ID: $LIVREUR_ID"
echo "User ID: $USER_ID"
echo ""

# 2. Se connecter avec le livreur
echo "2️⃣  CONNEXION DU LIVREUR"
echo "POST /api/auth/login"
echo ""

AUTH_RESPONSE=$(curl -s -X POST "$BASE_URL/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "'$LIVREUR_EMAIL'",
    "password": "'$LIVREUR_PASSWORD'"
  }')

echo "$AUTH_RESPONSE" | jq .
echo ""

# Extraire le token JWT
TOKEN=$(echo "$AUTH_RESPONSE" | jq -r '.token')
echo "Token JWT: $TOKEN"
echo ""

# 3. Vérifier que l'utilisateur est livreur
echo "3️⃣  VÉRIFICATION DU RÔLE LIVREUR"
echo "GET /api/livreurs/check/$USER_ID"
echo ""

curl -s -X GET "$BASE_URL/api/livreurs/check/$USER_ID" \
  -H "Authorization: Bearer $TOKEN" | jq .
echo ""

# 4. Récupérer le profil livreur
echo "4️⃣  RÉCUPÉRATION DU PROFIL LIVREUR"
echo "GET /api/livreurs/user/$USER_ID"
echo ""

curl -s -X GET "$BASE_URL/api/livreurs/user/$USER_ID" \
  -H "Authorization: Bearer $TOKEN" | jq .
echo ""

# 5. Mettre à jour la position GPS
echo "5️⃣  MISE À JOUR DE LA POSITION GPS"
echo "PUT /api/livreurs/$LIVREUR_ID/position?latitude=33.5734&longitude=-7.5898"
echo ""

curl -s -X PUT "$BASE_URL/api/livreurs/$LIVREUR_ID/position" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  --data-urlencode "latitude=33.5734" \
  --data-urlencode "longitude=-7.5898" | jq .
echo ""

# 6. Changer le statut du livreur
echo "6️⃣  CHANGEMENT DE STATUT"
echo "PUT /api/livreurs/$LIVREUR_ID/statut?statut=DISPONIBLE"
echo ""

curl -s -X PUT "$BASE_URL/api/livreurs/$LIVREUR_ID/statut" \
  -H "Authorization: Bearer $TOKEN" \
  --data-urlencode "statut=DISPONIBLE" | jq .
echo ""

# 7. Récupérer les livraisons du livreur
echo "7️⃣  RÉCUPÉRATION DES LIVRAISONS"
echo "GET /api/livraisons-livreur/mes-livraisons?livreur=Jean Martin"
echo ""

curl -s -X GET "$BASE_URL/api/livraisons-livreur/mes-livraisons" \
  -H "Authorization: Bearer $TOKEN" \
  --data-urlencode "livreur=Jean Martin" | jq .
echo ""

# 8. Récupérer les livraisons en cours
echo "8️⃣  RÉCUPÉRATION DES LIVRAISONS EN COURS"
echo "GET /api/livraisons-livreur/en-cours?livreur=Jean Martin"
echo ""

curl -s -X GET "$BASE_URL/api/livraisons-livreur/en-cours" \
  -H "Authorization: Bearer $TOKEN" \
  --data-urlencode "livreur=Jean Martin" | jq .
echo ""

# 9. Récupérer un itinéraire (suppose une livraison existante)
echo "9️⃣  RÉCUPÉRATION D'UN ITINÉRAIRE"
echo "GET /api/itineraires/1?livreurNom=Jean%20Martin&livreurLat=33.5734&livreurLon=-7.5898"
echo ""

curl -s -X GET "$BASE_URL/api/itineraires/1" \
  -H "Authorization: Bearer $TOKEN" \
  --data-urlencode "livreurNom=Jean Martin" \
  --data-urlencode "livreurLat=33.5734" \
  --data-urlencode "livreurLon=-7.5898" | jq .
echo ""

# 10. Obtenir les coordonnées de la pharmacie
echo "🔟 RÉCUPÉRATION DES COORDONNÉES PHARMACIE"
echo "GET /api/itineraires/pharmacie"
echo ""

curl -s -X GET "$BASE_URL/api/itineraires/pharmacie" \
  -H "Authorization: Bearer $TOKEN" | jq .
echo ""

# 11. Démarrer une livraison (suppose une livraison existante)
echo "1️⃣1️⃣  DÉMARRAGE D'UNE LIVRAISON"
echo "PUT /api/livraisons-livreur/1/demarrer"
echo ""

curl -s -X PUT "$BASE_URL/api/livraisons-livreur/1/demarrer" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" | jq .
echo ""

# 12. Terminer une livraison
echo "1️⃣2️⃣  TERMINAISON D'UNE LIVRAISON"
echo "PUT /api/livraisons-livreur/1/terminer?commentaire=Livré%20avec%20succès"
echo ""

curl -s -X PUT "$BASE_URL/api/livraisons-livreur/1/terminer" \
  -H "Authorization: Bearer $TOKEN" \
  --data-urlencode "commentaire=Livré avec succès" | jq .
echo ""

echo "=========================================="
echo "✅ TESTS TERMINÉS"
echo "=========================================="

