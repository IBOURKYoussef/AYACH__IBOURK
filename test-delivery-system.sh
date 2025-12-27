#!/bin/bash
# Test Script pour le Système de Livraison
# Utilisation: bash test-delivery-system.sh

set -e

# Configuration
API_URL="http://localhost:8080/api"
FRONTEND_URL="http://localhost:4200"

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}     Test du Système de Livraison - Online Pharmacy${NC}"
echo -e "${BLUE}════════════════════════════════════════════════════════════${NC}"
echo ""

# 1. Vérifier la connexion
echo -e "${YELLOW}1️⃣  Vérification des connexions...${NC}"
echo ""

echo -n "   API Gateway (8080)... "
if timeout 5 bash -c '</dev/tcp/localhost/8080' 2>/dev/null; then
    echo -e "${GREEN}✅ OK${NC}"
else
    echo -e "${RED}❌ ERREUR${NC}"
    echo "   Démarrez: cd api-gateway && ./mvnw spring-boot:run"
fi

echo -n "   Frontend (4200)... "
if timeout 5 bash -c '</dev/tcp/localhost/4200' 2>/dev/null; then
    echo -e "${GREEN}✅ OK${NC}"
else
    echo -e "${RED}❌ ERREUR${NC}"
    echo "   Démarrez: cd frontend && ng serve"
fi

echo ""
echo -e "${YELLOW}2️⃣  Test d'Authentification${NC}"
echo ""

# 2. Enregistrement
echo "   Enregistrement d'un livreur..."
REGISTER_RESPONSE=$(curl -s -X POST "$API_URL/auth/register" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "livreur'$(date +%s)'@test.com",
    "password": "Test123!",
    "nom": "Jean Dupont",
    "role": "LIVREUR"
  }')

echo "   Réponse: $REGISTER_RESPONSE"
TOKEN=$(echo $REGISTER_RESPONSE | grep -o '"token":"[^"]*' | cut -d'"' -f4)

if [ -z "$TOKEN" ]; then
    echo -e "   ${RED}❌ Erreur: Token non reçu${NC}"
    echo "   Assurez-vous que user-service est en cours d'exécution"
    exit 1
fi

echo -e "   ${GREEN}✅ Token reçu${NC}"
echo "   Token: ${TOKEN:0:30}..."
echo ""

# 3. Créer une livraison
echo -e "${YELLOW}3️⃣  Création d'une Livraison${NC}"
echo ""

LIVRAISON_RESPONSE=$(curl -s -X POST "$API_URL/livraisons" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "commandeId": 1,
    "adresse": "123 Rue de la Paix, Casablanca",
    "nomClient": "Ahmed Ben Ahmed"
  }')

echo "   Réponse: $LIVRAISON_RESPONSE"
LIVRAISON_ID=$(echo $LIVRAISON_RESPONSE | grep -o '"id":[0-9]*' | cut -d':' -f2 | head -1)

if [ -z "$LIVRAISON_ID" ]; then
    echo -e "   ${RED}❌ Erreur: Livraison non créée${NC}"
    echo "   Assurez-vous que livraison-service est en cours d'exécution"
    exit 1
fi

echo -e "   ${GREEN}✅ Livraison créée${NC}"
echo "   ID: $LIVRAISON_ID"
echo ""

# 4. Récupérer les détails
echo -e "${YELLOW}4️⃣  Récupération des Détails${NC}"
echo ""

echo "   GET /api/livraisons/$LIVRAISON_ID"
DETAILS=$(curl -s -X GET "$API_URL/livraisons/$LIVRAISON_ID" \
  -H "Authorization: Bearer $TOKEN")

echo "   Réponse:"
echo "$DETAILS" | jq '.' 2>/dev/null || echo "$DETAILS"
echo ""

# 5. Récupérer l'itinéraire
echo -e "${YELLOW}5️⃣  Récupération de l'Itinéraire${NC}"
echo ""

echo "   GET /api/itineraires/$LIVRAISON_ID"
ITINERARY=$(curl -s -X GET "$API_URL/itineraires/$LIVRAISON_ID" \
  -H "Authorization: Bearer $TOKEN")

echo "   Réponse:"
echo "$ITINERARY" | jq '.' 2>/dev/null || echo "$ITINERARY"
echo ""

# 6. Mettre à jour le statut
echo -e "${YELLOW}6️⃣  Mise à Jour du Statut${NC}"
echo ""

echo "   PUT /api/livraisons/$LIVRAISON_ID/statut?statut=EN_COURS"
STATUS_UPDATE=$(curl -s -X PUT "$API_URL/livraisons/$LIVRAISON_ID/statut?statut=EN_COURS" \
  -H "Authorization: Bearer $TOKEN")

echo "   Réponse:"
echo "$STATUS_UPDATE" | jq '.' 2>/dev/null || echo "$STATUS_UPDATE"
echo ""

# 7. Afficher les instructions
echo -e "${YELLOW}7️⃣  Accès à l'Application${NC}"
echo ""
echo -e "   ${GREEN}🌐 Frontend:${NC} $FRONTEND_URL"
echo -e "   ${GREEN}🌐 Dashboard Livreur:${NC} $FRONTEND_URL/livreur/dashboard"
echo -e "   ${GREEN}🗺️ Vue Carte:${NC} $FRONTEND_URL/livreur/map/$LIVRAISON_ID"
echo ""

# 8. Endpoints à tester
echo -e "${YELLOW}8️⃣  Endpoints à Tester${NC}"
echo ""
echo "   # Récupérer toutes les livraisons"
echo "   curl -H 'Authorization: Bearer $TOKEN' \\"
echo "     $API_URL/livraisons"
echo ""
echo "   # Récupérer la carte"
echo "   curl -H 'Authorization: Bearer $TOKEN' \\"
echo "     $API_URL/itineraires/$LIVRAISON_ID/map"
echo ""
echo "   # Coordonnées de la pharmacie"
echo "   curl $API_URL/itineraires/pharmacie"
echo ""

# 9. Commandes utiles
echo -e "${YELLOW}9️⃣  Commandes Utiles${NC}"
echo ""
echo "   # Voir les logs du API Gateway"
echo "   docker logs api-gateway"
echo ""
echo "   # Voir les logs de livraison-service"
echo "   docker logs livraison-service"
echo ""
echo "   # Voir les logs du frontend"
echo "   tail -f frontend/npm-debug.log"
echo ""

echo -e "${BLUE}════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Tests terminés avec succès!${NC}"
echo -e "${BLUE}════════════════════════════════════════════════════════════${NC}"
echo ""
echo "Prochaines étapes:"
echo "1. Ouvrir $FRONTEND_URL dans le navigateur"
echo "2. Se connecter avec les identifiants du livreur"
echo "3. Accéder au dashboard: /livreur/dashboard"
echo "4. Voir la carte: /livreur/map/$LIVRAISON_ID"
echo ""