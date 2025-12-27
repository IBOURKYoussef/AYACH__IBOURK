# Diagramme de Classes - Online Pharmacy

## Vue d'ensemble Architecture Microservices

L'application est structurée en 4 microservices principaux :
- **User Service** : Gestion des utilisateurs et authentification
- **Produit Service** : Gestion du catalogue produits
- **Commande Service** : Gestion des commandes
- **Livraison Service** : Gestion des livraisons

---

## 📋 Diagramme de Classes UML

```mermaid
classDiagram
    %% ========================================
    %% USER SERVICE - Domaine Utilisateur
    %% ========================================
    
    class User {
        -Long id
        -String prenom
        -String nom
        -String email
        -String password
        -String telephone
        -Role role
        -LocalDateTime createdAt
        -LocalDateTime updatedAt
        -boolean enabled
        +getAuthorities() Collection~GrantedAuthority~
        +getUsername() String
        +isAccountNonExpired() boolean
        +isAccountNonLocked() boolean
        +isCredentialsNonExpired() boolean
        +isEnabled() boolean
    }
    
    class Role {
        <<enumeration>>
        USER
        PHARMACIST
        ADMIN
        LIVREUR
    }
    
    class Livreur {
        -Long id
        -Long userId
        -String vehicule
        -String numeroImmatriculation
        -Double latitudeActuelle
        -Double longitudeActuelle
        -StatutLivreur statut
        -LocalDateTime createdAt
        -LocalDateTime updatedAt
        -LocalDateTime derniereConnexion
    }
    
    class StatutLivreur {
        <<enumeration>>
        DISPONIBLE
        EN_LIVRAISON
        EN_PAUSE
        HORS_LIGNE
    }
    
    %% ========================================
    %% PRODUIT SERVICE - Domaine Produit
    %% ========================================
    
    class Produit {
        -Long id
        -String nom
        -String description
        -Double prix
        -Integer stock
        -String categorie
        -String laboratoire
        -LocalDate dateExpiration
        -Boolean prescriptionRequise
        -String imageUrl
        -Boolean disponible
    }
    
    %% ========================================
    %% COMMANDE SERVICE - Domaine Commande
    %% ========================================
    
    class Commande {
        -Long id
        -String numeroCommande
        -LocalDateTime dateCommande
        -String clientNom
        -String clientEmail
        -String clientTelephone
        -String adresseLivraison
        -List~LigneCommande~ lignes
        -Double montantTotal
        -StatutCommande statut
        -String commentaire
        -ModeLivraison modeLivraison
        -Double fraisLivraison
        -LocalDateTime dateLivraisonEstimee
        -String instructionsLivraison
        +addLigne(LigneCommande) void
        +removeLigne(LigneCommande) void
        +calculerTotal() Double
    }
    
    class LigneCommande {
        -Long id
        -Commande commande
        -Long produitId
        -String produitNom
        -Integer quantite
        -Double prixUnitaire
        -Double sousTotal
        +calculerSousTotal() Double
    }
    
    class StatutCommande {
        <<enumeration>>
        EN_ATTENTE
        CONFIRMEE
        EN_PREPARATION
        PRETE_POUR_EXPEDITION
        EXPEDIEE
        EN_COURS_DE_LIVRAISON
        LIVREE
        ANNULEE
    }
    
    class ModeLivraison {
        <<enumeration>>
        STANDARD
        EXPRESS
        URGENT
    }
    
    %% ========================================
    %% LIVRAISON SERVICE - Domaine Livraison
    %% ========================================
    
    class Livraison {
        -Long id
        -String numeroSuivi
        -Long commandeId
        -String numeroCommande
        -String adresse
        -String ville
        -String codePostal
        -String pays
        -Double latitude
        -Double longitude
        -LocalDateTime dateCreation
        -LocalDateTime dateExpedition
        -LocalDateTime dateLivraisonPrevue
        -LocalDateTime dateLivraisonReelle
        -StatutLivraison statut
        -String livreur
        -String telephoneLivreur
        -String commentaire
        -Double fraisLivraison
        +updateStatut(StatutLivraison) void
        +assignerLivreur(String, String) void
    }
    
    class StatutLivraison {
        <<enumeration>>
        EN_ATTENTE
        PREPAREE
        EN_TRANSIT
        EN_COURS_DE_LIVRAISON
        LIVREE
        ECHEC
        RETOURNEE
    }
    
    %% ========================================
    %% RELATIONS ENTRE ENTITÉS
    %% ========================================
    
    User "1" -- "1" Role : possède
    User "1" -- "0..1" Livreur : peut être
    Livreur "1" -- "1" StatutLivreur : a
    
    Commande "1" *-- "1..*" LigneCommande : contient
    Commande "1" -- "1" StatutCommande : a
    Commande "1" -- "1" ModeLivraison : utilise
    Commande "1" ..> "1" User : passée par (clientEmail)
    
    LigneCommande "1" ..> "1" Produit : référence (produitId)
    
    Livraison "1" ..> "1" Commande : correspond à (commandeId)
    Livraison "1" -- "1" StatutLivraison : a
    Livraison "1" ..> "0..1" Livreur : assignée à (livreur)
    
    %% Notes
    note for User "Implémente UserDetails\npour Spring Security"
    note for Commande "Agrégat racine pour\nles lignes de commande"
    note for Livraison "Utilise commandeId pour\ncommunication inter-services"
```

---

## 🔗 Relations et Associations

### Relations Intra-Service (Forte Cohésion)

#### User Service
- **User ↔ Role** : Association (Enum)
  - Un User a exactement un Role
  - Un Role peut être assigné à plusieurs Users
  
- **User ↔ Livreur** : Relation 1:0..1 (Optionnelle)
  - Un User peut être un Livreur (si role = LIVREUR)
  - Un Livreur est toujours lié à un User (via userId)

- **Livreur ↔ StatutLivreur** : Association (Enum)
  - Un Livreur a un statut à tout moment

#### Commande Service
- **Commande ↔ LigneCommande** : Composition (1:N)
  - Une Commande contient plusieurs LignesCommande
  - Une LigneCommande appartient à une seule Commande
  - Suppression en cascade (orphanRemoval = true)

- **Commande ↔ StatutCommande** : Association (Enum)
- **Commande ↔ ModeLivraison** : Association (Enum)

#### Livraison Service
- **Livraison ↔ StatutLivraison** : Association (Enum)

### Relations Inter-Services (Couplage Faible)

Ces relations utilisent des **IDs de référence** plutôt que des relations JPA directes :

- **Commande → User** : Référence via `clientEmail`
  - Une commande est passée par un utilisateur identifié par son email

- **LigneCommande → Produit** : Référence via `produitId`
  - Une ligne de commande référence un produit par son ID
  - Stockage dénormalisé : `produitNom` et `prixUnitaire` pour historique

- **Livraison → Commande** : Référence via `commandeId` et `numeroCommande`
  - Une livraison correspond à une commande spécifique
  - Duplication du numéro de commande pour traçabilité

- **Livraison → Livreur** : Référence via `livreur` (nom)
  - Une livraison peut être assignée à un livreur
  - Stockage du téléphone pour contact direct

---

## 📊 Cardinalités

| Relation | Cardinalité | Type | Notes |
|----------|-------------|------|-------|
| User - Role | 1:1 | Association | Obligatoire |
| User - Livreur | 1:0..1 | Composition | Optionnel, uniquement si role=LIVREUR |
| Commande - LigneCommande | 1:N | Composition | Minimum 1 ligne par commande |
| LigneCommande - Produit | N:1 | Référence | Via produitId |
| Livraison - Commande | 1:1 | Référence | Via commandeId |
| Livraison - Livreur | N:0..1 | Référence | Via nom du livreur |

---

## 🏗️ Patterns de Conception Utilisés

### 1. **Microservices Pattern**
- Séparation en domaines métier indépendants
- Communication via API REST et API Gateway
- Base de données par service (Database per Service)

### 2. **Aggregate Pattern (DDD)**
- **Commande** est un agrégat racine qui contrôle ses LignesCommande
- Les LignesCommande ne peuvent pas exister sans Commande

### 3. **Value Object Pattern**
- Les enums (Role, StatutCommande, etc.) sont des value objects
- Immuables et comparables par valeur

### 4. **Repository Pattern**
- Chaque entité a son repository pour l'accès aux données
- Abstraction de la couche de persistance

### 5. **Service Layer Pattern**
- Services métier (AuthService, LivreurService, etc.)
- Séparation de la logique métier et de l'accès aux données

### 6. **DTO Pattern**
- Utilisation de DTOs pour les communications inter-services
- Exemple : GeolocationDTO, RegisterRequest

### 7. **Gateway Pattern**
- API Gateway comme point d'entrée unique
- Routage et équilibrage de charge vers les microservices

---

## 🔐 Aspects Sécurité

### User Entity
- Implémente `UserDetails` de Spring Security
- Password encodé (BCrypt)
- Contrôle d'accès basé sur les rôles (RBAC)

### JWT Authentication
- Token généré à la connexion
- Contient : userId, email, role
- Validé par JwtAuthenticationFilter

### Autorisation par Rôle
- **USER** : Peut passer des commandes, consulter ses commandes
- **PHARMACIST** : Gère les produits, valide les commandes
- **LIVREUR** : Gère ses livraisons, met à jour sa position
- **ADMIN** : Accès complet à toutes les ressources

---

## 📦 Données Dénormalisées

Pour optimiser les performances et la résilience des microservices :

### Dans LigneCommande
- `produitNom` : Copie du nom du produit (évite appel au produit-service)
- `prixUnitaire` : Prix au moment de la commande (historique)

### Dans Livraison
- `numeroCommande` : Duplication pour traçabilité
- `livreur` et `telephoneLivreur` : Informations copiées pour accès rapide

### Dans Commande
- `clientNom`, `clientEmail`, `clientTelephone` : Copie des infos utilisateur

**Avantages** :
- ✅ Moins de dépendances entre services
- ✅ Meilleure performance (moins d'appels réseau)
- ✅ Historique préservé même si les données sources changent

**Inconvénients** :
- ⚠️ Duplication de données
- ⚠️ Risque d'incohérence si non synchronisé

---

## 🔄 Workflow Principal

### Processus de Commande Complet

```mermaid
sequenceDiagram
    participant U as User
    participant C as Commande
    participant P as Produit
    participant L as Livraison
    participant Li as Livreur
    
    U->>P: Consulter produits disponibles
    U->>C: Créer commande + lignes
    C->>P: Vérifier stock/prix
    C->>C: Calculer montant total
    C->>L: Créer livraison
    L->>Li: Assigner livreur disponible
    Li->>L: Accepter livraison
    Li->>L: Mettre à jour statut
    L->>C: Notifier progression
    C->>U: Notifier client
```

---

## 📈 Statistiques du Modèle

| Métrique | Valeur |
|----------|--------|
| **Nombre d'entités** | 6 |
| **Nombre d'enums** | 5 |
| **Nombre de services** | 4 |
| **Relations directes** | 7 |
| **Relations inter-services** | 4 |
| **Attributs totaux** | ~70 |

---

## 🎯 Points d'Extension Futurs

### Entités Potentielles
1. **Paiement** : Gérer les transactions financières
2. **Ordonnance** : Gérer les prescriptions médicales
3. **Avis** : Système de notation des produits
4. **Promotion** : Codes promo et réductions
5. **Stock** : Historique des mouvements de stock
6. **Itinéraire** : Optimisation des trajets de livraison

### Améliorations Possibles
- Ajout d'événements de domaine (Event Sourcing)
- Implémentation de CQRS pour les lectures
- Cache distribué (Redis)
- Message Queue pour communication asynchrone (RabbitMQ/Kafka)

---

## 📚 Technologies Utilisées

- **JPA/Hibernate** : ORM pour la persistance
- **Spring Data** : Repositories
- **Lombok** : Réduction du boilerplate
- **H2 Database** : Base de données en développement
- **Spring Security** : Authentification et autorisation
- **JWT** : Tokens d'authentification
- **Spring Cloud** : Gateway, Eureka, LoadBalancer

---

**Généré le** : 26 décembre 2025  
**Version** : 1.0  
**Auteur** : Online Pharmacy Development Team
