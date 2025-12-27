# 🔧 Guide de Persistance des Données

## ✅ Configuration Effectuée

Tous les services ont été configurés pour utiliser H2 en mode **file-based** au lieu de **in-memory** :

```properties
# AVANT (in-memory - données perdues au redémarrage)
spring.datasource.url=jdbc:h2:mem:commandedb

# APRÈS (file-based - données persistées)
spring.datasource.url=jdbc:h2:file:./data/commandedb
```

## 📝 Changements par Service

| Service | Configuration |
|---------|---------------|
| `commande-service` | `jdbc:h2:file:./data/commandedb` |
| `user-service` | `jdbc:h2:file:./data/userdb` + `ddl-auto=update` |
| `produit-service` | `jdbc:h2:file:./data/produitdb` |
| `livraison-service` | `jdbc:h2:file:./data/livraisondb` |

## ⚠️ IMPORTANT : Redémarrage Requis

Pour que les changements prennent effet, vous **DEVEZ** :

### 1. Arrêter TOUS les services en cours

```bash
# Arrêter tous les processus Java
pkill -f "spring-boot"
# OU arrêter manuellement chaque terminal
```

### 2. Recompiler les services modifiés

```bash
cd commande-service && mvn clean compile
cd ../user-service && mvn clean compile
cd ../produit-service && mvn clean compile
cd ../livraison-service && mvn clean compile
```

### 3. Redémarrer dans l'ordre

```bash
# Terminal 1 - Eureka
cd eureka-server && mvn spring-boot:run

# Attendre que Eureka démarre (http://localhost:8761)

# Terminal 2 - User Service
cd user-service && mvn spring-boot:run

# Terminal 3 - Produit Service
cd produit-service && mvn spring-boot:run

# Terminal 4 - Commande Service
cd commande-service && mvn spring-boot:run

# Terminal 5 - Livraison Service
cd livraison-service && mvn spring-boot:run

# Terminal 6 - API Gateway
cd api-gateway && mvn spring-boot:run
```

## 🧪 Test de Persistance

### Étape 1 : Créer des commandes

```bash
# Créer une commande test
curl -X POST http://localhost:8080/api/commandes \
  -H "Content-Type: application/json" \
  -d '{
    "clientNom": "Client Test",
    "clientEmail": "user@pharmacy.com",
    "clientTelephone": "0611111111",
    "adresseLivraison": "123 Rue de Test, 75001 Paris",
    "lignes": [{
      "produitId": 1,
      "produitNom": "Paracétamol 500mg",
      "quantite": 2,
      "prixUnitaire": 5.5
    }],
    "montantTotal": 11.0,
    "statut": "EN_ATTENTE",
    "modeLivraison": "STANDARD",
    "fraisLivraison": 0.0
  }'
```

### Étape 2 : Vérifier les données

```bash
curl http://localhost:8080/api/commandes/client/user@pharmacy.com
```

### Étape 3 : Redémarrer commande-service

```bash
# Arrêter le service (Ctrl+C dans le terminal)
# Relancer
cd commande-service && mvn spring-boot:run
```

### Étape 4 : Revérifier les données

```bash
# Les commandes doivent toujours être là !
curl http://localhost:8080/api/commandes/client/user@pharmacy.com
```

## 📂 Structure des Fichiers

```
online-pharmacy/
├── data/                    # ← Dossier créé automatiquement
│   ├── commandedb.mv.db    # Base H2 des commandes
│   ├── userdb.mv.db        # Base H2 des utilisateurs
│   ├── produitdb.mv.db     # Base H2 des produits
│   └── livraisondb.mv.db   # Base H2 des livraisons
```

## 🔍 Vérification Rapide

```bash
# Vérifier que les fichiers DB existent et grandissent
ls -lh data/

# Si vous voyez des fichiers .mv.db, c'est bon ! ✅
```

## 🚨 Résolution de Problèmes

### Les données disparaissent toujours ?

1. **Vérifier la configuration** :
   ```bash
   grep "spring.datasource.url" */src/main/resources/application.properties
   ```
   Doit afficher `file:./data/` et NON `mem:`

2. **Vérifier que les fichiers existent** :
   ```bash
   ls -la data/
   ```

3. **S'assurer que les services sont bien redémarrés** :
   - Arrêter TOUS les services
   - Recompiler avec `mvn clean compile`
   - Relancer

### Les fichiers .mv.db n'existent pas ?

Le dossier `data/` sera créé automatiquement au **premier démarrage** après modification de la configuration.

## 💡 Conseils

1. **Toujours recompiler** après modification de `application.properties`
2. **Redémarrer complètement** les services (pas de hot-reload pour ces configs)
3. **Vérifier les logs** au démarrage pour voir l'URL de connexion H2
4. **Sauvegarder** le dossier `data/` régulièrement

---

**Date** : 10 décembre 2025  
**Statut** : ✅ Configuration appliquée - **Redémarrage requis**
