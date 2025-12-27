#!/bin/bash

echo "🔄 Recréation des commandes de test pour user@pharmacy.com"
echo "=================================================="
echo ""

# Commande 1
echo "📦 Création de la commande 1..."
curl -s -X POST http://localhost:8080/api/commandes \
  -H "Content-Type: application/json" \
  -d '{
    "clientNom": "Client Test",
    "clientEmail": "user@pharmacy.com",
    "clientTelephone": "0611111111",
    "adresseLivraison": "123 Rue de Test, 75001 Paris",
    "lignes": [
      {
        "produitId": 1,
        "produitNom": "Paracétamol 500mg",
        "quantite": 2,
        "prixUnitaire": 5.5
      }
    ],
    "montantTotal": 11.0,
    "statut": "EN_ATTENTE",
    "modeLivraison": "STANDARD",
    "fraisLivraison": 0.0
  }' | python3 -c "import sys, json; data = json.load(sys.stdin); print(f'✅ {data[\"numeroCommande\"]} créée')"

sleep 1

# Commande 2
echo "📦 Création de la commande 2..."
curl -s -X POST http://localhost:8080/api/commandes \
  -H "Content-Type: application/json" \
  -d '{
    "clientNom": "Client Test",
    "clientEmail": "user@pharmacy.com",
    "clientTelephone": "0611111111",
    "adresseLivraison": "123 Rue de Test, 75001 Paris",
    "lignes": [
      {
        "produitId": 2,
        "produitNom": "Ibuprofène 400mg",
        "quantite": 1,
        "prixUnitaire": 7.2
      },
      {
        "produitId": 3,
        "produitNom": "Amoxicilline 1g",
        "quantite": 1,
        "prixUnitaire": 12.5
      }
    ],
    "montantTotal": 19.7,
    "statut": "CONFIRMEE",
    "modeLivraison": "EXPRESS",
    "fraisLivraison": 5.0
  }' | python3 -c "import sys, json; data = json.load(sys.stdin); print(f'✅ {data[\"numeroCommande\"]} créée')"

sleep 1

# Commande 3
echo "📦 Création de la commande 3..."
curl -s -X POST http://localhost:8080/api/commandes \
  -H "Content-Type: application/json" \
  -d '{
    "clientNom": "Client Test",
    "clientEmail": "user@pharmacy.com",
    "clientTelephone": "0611111111",
    "adresseLivraison": "123 Rue de Test, 75001 Paris",
    "lignes": [
      {
        "produitId": 4,
        "produitNom": "Doliprane 1000mg",
        "quantite": 3,
        "prixUnitaire": 6.8
      }
    ],
    "montantTotal": 20.4,
    "statut": "EN_PREPARATION",
    "modeLivraison": "STANDARD",
    "fraisLivraison": 0.0
  }' | python3 -c "import sys, json; data = json.load(sys.stdin); print(f'✅ {data[\"numeroCommande\"]} créée')"

echo ""
echo "=================================================="
echo "📊 Vérification finale..."
count=$(curl -s http://localhost:8080/api/commandes/client/user@pharmacy.com | python3 -c "import sys, json; print(len(json.load(sys.stdin)))")
echo "✅ Total: $count commandes pour user@pharmacy.com"
echo "=================================================="
