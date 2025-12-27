# 📮 COLLECTION POSTMAN - LIVREUR

**Date**: 15 décembre 2025  
**Format**: JSON pour importation dans Postman  
**Status**: ✅ Prêt à importer

---

## 🎯 Comment utiliser cette collection?

### Étape 1: Télécharger Postman
- Accéder à: https://www.postman.com/downloads/
- Télécharger et installer (gratuit)
- Ouvrir Postman

### Étape 2: Importer la collection
**Option A: Via lien (plus simple)**
1. Copier le contenu du fichier JSON ci-dessous
2. Ouvrir Postman
3. Cliquer sur "Import"
4. Coller le JSON
5. Cliquer "Import"

**Option B: Via fichier**
1. Sauvegarder le JSON dans un fichier: `livreur-collection.postman_collection.json`
2. Ouvrir Postman
3. Cliquer "Import"
4. Sélectionner le fichier
5. Cliquer "Import"

### Étape 3: Configurer l'environnement
1. Cliquer sur "Environments"
2. Créer un nouvel environnement: "Livreur Local"
3. Ajouter ces variables:

| Variable | Valeur | Type |
|----------|--------|------|
| base_url | http://localhost:8080 | default |
| token | (vide au départ) | default |
| livreur_username | livreur1 | default |
| livreur_password | password123 | default |

### Étape 4: Utiliser les requêtes
1. Cliquer sur la collection "Livreur API"
2. Commencer par "1. Register Livreur"
3. Cliquer "Send"
4. Puis "2. Login Livreur"
5. Cliquer "Send" → Le token sera automatiquement sauvegardé
6. Continuer avec les autres requêtes

---

## 📋 STRUCTURE DE LA COLLECTION

```
Livreur API
├── 1. Register Livreur
├── 2. Login Livreur
├── 3. Get All Livraisons
├── 4. Get Livraison by ID
├── 5. Update Statut to EN_COURS
├── 6. Update Statut to LIVREE
├── 7. Update Statut to ECHOUEE
├── 8. Get Itineraire
└── 9. Get Pharmacie Info
```

---

## 🔗 COLLECTION JSON

Voici la collection prête à importer:

```json
{
  "info": {
    "name": "Livreur API",
    "description": "Collection de test pour les fonctionnalités du livreur",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "item": [
    {
      "name": "1. Register Livreur",
      "request": {
        "method": "POST",
        "header": [
          {
            "key": "Content-Type",
            "value": "application/json",
            "type": "text"
          }
        ],
        "body": {
          "mode": "raw",
          "raw": "{\n  \"username\": \"livreur_test_001\",\n  \"password\": \"test123456\",\n  \"role\": \"LIVREUR\"\n}"
        },
        "url": {
          "raw": "{{base_url}}/api/auth/register",
          "host": ["{{base_url}}"],
          "path": ["api", "auth", "register"]
        },
        "description": "Créer un nouveau livreur"
      },
      "response": []
    },
    {
      "name": "2. Login Livreur",
      "event": [
        {
          "listen": "test",
          "script": {
            "exec": [
              "if (pm.response.code === 200) {",
              "  var jsonData = pm.response.json();",
              "  pm.environment.set(\"token\", jsonData.token);",
              "  pm.environment.set(\"username\", jsonData.username);",
              "  console.log(\"Token sauvegardé: \" + jsonData.token.substring(0, 50) + \"...\");",
              "}"
            ]
          }
        }
      ],
      "request": {
        "method": "POST",
        "header": [
          {
            "key": "Content-Type",
            "value": "application/json",
            "type": "text"
          }
        ],
        "body": {
          "mode": "raw",
          "raw": "{\n  \"username\": \"livreur_test_001\",\n  \"password\": \"test123456\"\n}"
        },
        "url": {
          "raw": "{{base_url}}/api/auth/login",
          "host": ["{{base_url}}"],
          "path": ["api", "auth", "login"]
        },
        "description": "Se connecter et obtenir le JWT token"
      },
      "response": []
    },
    {
      "name": "3. Get All Livraisons",
      "request": {
        "method": "GET",
        "header": [
          {
            "key": "Authorization",
            "value": "Bearer {{token}}",
            "type": "text"
          },
          {
            "key": "Content-Type",
            "value": "application/json",
            "type": "text"
          }
        ],
        "url": {
          "raw": "{{base_url}}/api/livraisons",
          "host": ["{{base_url}}"],
          "path": ["api", "livraisons"]
        },
        "description": "Récupérer toutes les livraisons du livreur"
      },
      "response": []
    },
    {
      "name": "4. Get Livraison by ID",
      "request": {
        "method": "GET",
        "header": [
          {
            "key": "Authorization",
            "value": "Bearer {{token}}",
            "type": "text"
          },
          {
            "key": "Content-Type",
            "value": "application/json",
            "type": "text"
          }
        ],
        "url": {
          "raw": "{{base_url}}/api/livraisons/1",
          "host": ["{{base_url}}"],
          "path": ["api", "livraisons", "1"]
        },
        "description": "Récupérer une livraison spécifique par ID (remplacer 1 par l'ID réel)"
      },
      "response": []
    },
    {
      "name": "5. Update Statut to EN_COURS",
      "request": {
        "method": "PUT",
        "header": [
          {
            "key": "Authorization",
            "value": "Bearer {{token}}",
            "type": "text"
          },
          {
            "key": "Content-Type",
            "value": "application/json",
            "type": "text"
          }
        ],
        "body": {
          "mode": "raw",
          "raw": "{\n  \"statut\": \"EN_COURS\"\n}"
        },
        "url": {
          "raw": "{{base_url}}/api/livraisons/1/statut",
          "host": ["{{base_url}}"],
          "path": ["api", "livraisons", "1", "statut"]
        },
        "description": "Accepter une livraison (passer le statut à EN_COURS)"
      },
      "response": []
    },
    {
      "name": "6. Update Statut to LIVREE",
      "request": {
        "method": "PUT",
        "header": [
          {
            "key": "Authorization",
            "value": "Bearer {{token}}",
            "type": "text"
          },
          {
            "key": "Content-Type",
            "value": "application/json",
            "type": "text"
          }
        ],
        "body": {
          "mode": "raw",
          "raw": "{\n  \"statut\": \"LIVREE\"\n}"
        },
        "url": {
          "raw": "{{base_url}}/api/livraisons/1/statut",
          "host": ["{{base_url}}"],
          "path": ["api", "livraisons", "1", "statut"]
        },
        "description": "Compléter une livraison (passer le statut à LIVREE)"
      },
      "response": []
    },
    {
      "name": "7. Update Statut to ECHOUEE",
      "request": {
        "method": "PUT",
        "header": [
          {
            "key": "Authorization",
            "value": "Bearer {{token}}",
            "type": "text"
          },
          {
            "key": "Content-Type",
            "value": "application/json",
            "type": "text"
          }
        ],
        "body": {
          "mode": "raw",
          "raw": "{\n  \"statut\": \"ECHOUEE\"\n}"
        },
        "url": {
          "raw": "{{base_url}}/api/livraisons/1/statut",
          "host": ["{{base_url}}"],
          "path": ["api", "livraisons", "1", "statut"]
        },
        "description": "Marquer une livraison comme échouée (passer le statut à ECHOUEE)"
      },
      "response": []
    },
    {
      "name": "8. Get Itineraire",
      "request": {
        "method": "GET",
        "header": [
          {
            "key": "Authorization",
            "value": "Bearer {{token}}",
            "type": "text"
          },
          {
            "key": "Content-Type",
            "value": "application/json",
            "type": "text"
          }
        ],
        "url": {
          "raw": "{{base_url}}/api/itineraires/1?livreurLat=33.5731&livreurLon=-7.5898&livreurNom={{username}}",
          "host": ["{{base_url}}"],
          "path": ["api", "itineraires", "1"],
          "query": [
            {
              "key": "livreurLat",
              "value": "33.5731"
            },
            {
              "key": "livreurLon",
              "value": "-7.5898"
            },
            {
              "key": "livreurNom",
              "value": "{{username}}"
            }
          ]
        },
        "description": "Récupérer l'itinéraire avec coordonnées de la pharmacie, du client, et du livreur"
      },
      "response": []
    },
    {
      "name": "9. Get Pharmacie Info",
      "request": {
        "method": "GET",
        "header": [
          {
            "key": "Content-Type",
            "value": "application/json",
            "type": "text"
          }
        ],
        "url": {
          "raw": "{{base_url}}/api/itineraires/pharmacie",
          "host": ["{{base_url}}"],
          "path": ["api", "itineraires", "pharmacie"]
        },
        "description": "Récupérer les informations de la pharmacie (endpoint public, pas besoin de token)"
      },
      "response": []
    }
  ]
}
```

---

## 🚀 UTILISATION RAPIDE

### Flux recommandé:

1. **Register Livreur**
   - Cliquer "Send"
   - Voir l'ID du livreur créé

2. **Login Livreur**
   - Cliquer "Send"
   - Le token est automatiquement sauvegardé
   - Console affiche: "Token sauvegardé..."

3. **Get All Livraisons**
   - Cliquer "Send"
   - Voir la liste des livraisons
   - Noter l'ID d'une livraison

4. **Update Statut to EN_COURS**
   - Remplacer "1" par l'ID réel dans l'URL
   - Cliquer "Send"
   - Statut devient EN_COURS

5. **Get Itineraire**
   - Remplacer "1" par l'ID réel
   - Cliquer "Send"
   - Voir l'itinéraire complet

6. **Update Statut to LIVREE**
   - Cliquer "Send"
   - Livraison complétée!

---

## 💡 CONSEILS POSTMAN

### Sauvegarder le token automatiquement
Chaque requête "Login" sauvegarde le token dans la variable d'environnement.
Toutes les autres requêtes l'utilisent automatiquement!

### Voir les réponses
- Cliquer sur l'onglet "Body"
- Voir le JSON de réponse
- Cliquer "Pretty" pour formater

### Tester les erreurs
1. Essayer sans token → Erreur 401
2. Utiliser un token invalide → Erreur 401
3. Utiliser un ID invalide → Erreur 404

### Créer des tests
Ajouter sous "Tests":
```javascript
pm.test("Status is 200", function() {
    pm.response.to.have.status(200);
});
```

---

## 📊 VARIABLES D'ENVIRONNEMENT

Après login, vous pouvez voir les variables:

| Variable | Valeur |
|----------|--------|
| base_url | http://localhost:8080 |
| token | eyJhbGciOiJIUzI1NiIs... |
| username | livreur_test_001 |
| livreur_password | test123456 |

**Pour voir**: Cliquer sur l'icône "eye" en haut à droite

---

## 🎯 SCÉNARIO COMPLET

**Durée**: 10 minutes

1. Register (2 min)
2. Login (1 min)
3. Get Livraisons (2 min) → Noter l'ID
4. Update to EN_COURS (2 min)
5. Get Itineraire (2 min)
6. Update to LIVREE (1 min)

**Total**: ✅ Livraison complètement testée!

---

## 🔗 ACCÈS RAPIDE

**Importer directement**: Copier le JSON ci-dessus et l'importer dans Postman

**Endpoints testés**:
- ✅ POST /api/auth/register
- ✅ POST /api/auth/login
- ✅ GET /api/livraisons
- ✅ GET /api/livraisons/{id}
- ✅ PUT /api/livraisons/{id}/statut
- ✅ GET /api/itineraires/{id}
- ✅ GET /api/itineraires/pharmacie

---

## 🎊 RÉSUMÉ

✅ Collection complète prête à importer  
✅ Token automatiquement géré  
✅ Variables d'environnement  
✅ Toutes les requêtes du livreur  
✅ Documentation intégrée  

**Besoin d'aide?** Consultez le guide complet: [GUIDE_AUTHENTIFICATION_LIVREUR.md](GUIDE_AUTHENTIFICATION_LIVREUR.md)

---

**Généré**: 15 décembre 2025 | Status: ✅ PRÊT À IMPORTER
