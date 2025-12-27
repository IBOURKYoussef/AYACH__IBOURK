# Diagrammes Use Case et Séquences - Online Pharmacy

## 📑 Table des Matières

1. [Vue d'ensemble des acteurs](#acteurs)
2. [Diagramme de cas d'utilisation global](#diagramme-global)
3. [Cas d'utilisation par acteur](#cas-par-acteur)
4. [Diagrammes de séquences détaillés](#diagrammes-sequences)

---

## 👥 Acteurs du Système {#acteurs}

| Acteur | Rôle | Responsabilités |
|--------|------|-----------------|
| **Client (USER)** | Utilisateur final | Consulter produits, passer commandes, suivre livraisons |
| **Pharmacien (PHARMACIST)** | Gestionnaire de la pharmacie | Gérer le catalogue, valider commandes avec prescription |
| **Livreur (LIVREUR)** | Coursier | Gérer ses livraisons, mettre à jour positions, confirmer livraisons |
| **Administrateur (ADMIN)** | Super utilisateur | Gérer tous les aspects du système |
| **Système** | Acteur technique | Notifications, calculs automatiques, vérifications |

---

## 🎯 Diagramme de Cas d'Utilisation Global {#diagramme-global}

```mermaid
graph TB
    subgraph "Système Online Pharmacy"
        
        subgraph "Gestion des Utilisateurs"
            UC1[Inscription]
            UC2[Connexion]
            UC3[Gérer Profil]
        end
        
        subgraph "Gestion des Produits"
            UC4[Consulter Catalogue]
            UC5[Rechercher Produits]
            UC6[Ajouter Produit]
            UC7[Modifier Produit]
            UC8[Supprimer Produit]
            UC9[Gérer Stock]
        end
        
        subgraph "Gestion des Commandes"
            UC10[Passer Commande]
            UC11[Consulter Mes Commandes]
            UC12[Annuler Commande]
            UC13[Valider Commande]
            UC14[Préparer Commande]
            UC15[Consulter Toutes Commandes]
        end
        
        subgraph "Gestion des Livraisons"
            UC16[Créer Livraison]
            UC17[Assigner Livreur]
            UC18[Accepter Livraison]
            UC19[Démarrer Livraison]
            UC20[Mettre à Jour Position]
            UC21[Confirmer Livraison]
            UC22[Suivre Livraison]
        end
        
        subgraph "Espace Livreur"
            UC23[S'inscrire comme Livreur]
            UC24[Voir Mes Livraisons]
            UC25[Gérer Disponibilité]
            UC26[Consulter Itinéraire]
        end
    end
    
    Client([Client<br/>USER])
    Pharmacien([Pharmacien<br/>PHARMACIST])
    Livreur([Livreur<br/>LIVREUR])
    Admin([Admin<br/>ADMIN])
    Systeme([Système])
    
    %% Relations Client
    Client --> UC1
    Client --> UC2
    Client --> UC3
    Client --> UC4
    Client --> UC5
    Client --> UC10
    Client --> UC11
    Client --> UC12
    Client --> UC22
    
    %% Relations Pharmacien
    Pharmacien --> UC2
    Pharmacien --> UC4
    Pharmacien --> UC6
    Pharmacien --> UC7
    Pharmacien --> UC8
    Pharmacien --> UC9
    Pharmacien --> UC13
    Pharmacien --> UC14
    Pharmacien --> UC15
    
    %% Relations Livreur
    Livreur --> UC2
    Livreur --> UC23
    Livreur --> UC18
    Livreur --> UC19
    Livreur --> UC20
    Livreur --> UC21
    Livreur --> UC24
    Livreur --> UC25
    Livreur --> UC26
    
    %% Relations Admin
    Admin --> UC15
    Admin --> UC17
    Admin -.-> UC6
    Admin -.-> UC7
    Admin -.-> UC8
    
    %% Relations Système
    Systeme --> UC16
    UC10 -.include.-> UC16
    UC13 -.extend.-> UC16
    
    style Client fill:#4A90E2
    style Pharmacien fill:#50C878
    style Livreur fill:#F4A460
    style Admin fill:#DC143C
    style Systeme fill:#9370DB
```

---

## 📋 Cas d'Utilisation Détaillés par Acteur {#cas-par-acteur}

### 🛒 Client (USER)

```mermaid
flowchart TB
    Client([Client])
    
    subgraph Auth["Authentification"]
        UC1[Inscription]
        UC2[Connexion]
        UC3[Gérer Profil]
    end
    
    subgraph Catalogue["Consultation Catalogue"]
        UC4[Consulter Catalogue]
        UC5[Rechercher Produits]
        UC6[Filtrer par Catégorie]
        UC7[Voir Détails Produit]
    end
    
    subgraph Commande["Gestion Commandes"]
        UC8[Ajouter au Panier]
        UC9[Passer Commande]
        UC10[Choisir Mode Livraison]
        UC11[Consulter Mes Commandes]
        UC12[Annuler Commande]
        UC13[Suivre Livraison]
    end
    
    Client --> Auth
    Client --> Catalogue
    Client --> Commande
    
    UC9 --> UC8
    UC9 --> UC10
    UC11 --> UC13
```

### 💊 Pharmacien (PHARMACIST)

```mermaid
flowchart TB
    Pharmacien([Pharmacien])
    
    subgraph Produits["Gestion Produits"]
        UC1[Ajouter Produit]
        UC2[Modifier Produit]
        UC3[Supprimer Produit]
        UC4[Gérer Stock]
        UC5[Définir Prix]
        UC6[Gérer Prescriptions]
    end
    
    subgraph Commandes["Gestion Commandes"]
        UC7[Consulter Commandes]
        UC8[Valider Commande]
        UC9[Vérifier Prescription]
        UC10[Préparer Commande]
        UC11[Marquer Prête]
    end
    
    subgraph Stats["Statistiques"]
        UC12[Voir Ventes]
        UC13[Analyser Stock]
        UC14[Rapport Mensuel]
    end
    
    Pharmacien --> Produits
    Pharmacien --> Commandes
    Pharmacien --> Stats
    
    UC8 --> UC9
    UC10 --> UC8
```

### 🚗 Livreur (LIVREUR)

```mermaid
flowchart TB
    Livreur([Livreur])
    
    subgraph Inscription["Inscription Livreur"]
        UC1[S'inscrire comme Livreur]
        UC2[Fournir Info Véhicule]
        UC3[Validation Admin]
    end
    
    subgraph Livraisons["Gestion Livraisons"]
        UC4[Voir Livraisons Disponibles]
        UC5[Accepter Livraison]
        UC6[Démarrer Livraison]
        UC7[Voir Itinéraire]
        UC8[Mettre à Jour Position]
        UC9[Confirmer Arrivée]
        UC10[Confirmer Livraison]
    end
    
    subgraph Statut["Gestion Statut"]
        UC11[Changer Disponibilité]
        UC12[Mettre en Pause]
        UC13[Se Déconnecter]
    end
    
    subgraph Historique["Historique"]
        UC14[Consulter Historique]
        UC15[Voir Statistiques]
    end
    
    Livreur --> Inscription
    Livreur --> Livraisons
    Livreur --> Statut
    Livreur --> Historique
    
    UC5 --> UC6
    UC6 --> UC7
    UC6 --> UC8
    UC8 --> UC9
    UC9 --> UC10
```

### 👨‍💼 Administrateur (ADMIN)

```mermaid
flowchart TB
    Admin([Administrateur])
    
    subgraph Users["Gestion Utilisateurs"]
        UC1[Voir Tous Utilisateurs]
        UC2[Modifier Rôles]
        UC3[Désactiver Compte]
        UC4[Valider Livreurs]
    end
    
    subgraph System["Gestion Système"]
        UC5[Configurer API Gateway]
        UC6[Voir Logs]
        UC7[Monitorer Services]
        UC8[Gérer Paramètres]
    end
    
    subgraph Business["Vue Business"]
        UC9[Tableau de Bord]
        UC10[Statistiques Globales]
        UC11[Rapports Financiers]
        UC12[Analyser Performances]
    end
    
    Admin --> Users
    Admin --> System
    Admin --> Business
```

---

## 🔄 Diagrammes de Séquences Détaillés {#diagrammes-sequences}

### 1. Inscription et Connexion d'un Utilisateur

```mermaid
sequenceDiagram
    actor Client
    participant Frontend
    participant Gateway as API Gateway
    participant UserService
    participant DB as Database
    participant JWT as JWT Service
    
    rect rgb(200, 220, 240)
        Note over Client,JWT: Processus d'Inscription
        Client->>Frontend: Remplir formulaire inscription
        Frontend->>Frontend: Valider données (email, mot de passe)
        Frontend->>Gateway: POST /api/auth/register
        Gateway->>UserService: Forward request
        
        UserService->>UserService: Valider données
        UserService->>DB: Vérifier email unique
        DB-->>UserService: Email disponible
        
        UserService->>UserService: Hasher mot de passe (BCrypt)
        UserService->>DB: Créer User(role=USER)
        DB-->>UserService: User créé (id, email, role)
        
        UserService->>JWT: Générer token JWT
        JWT-->>UserService: JWT token
        
        UserService-->>Gateway: 201 Created + {token, user}
        Gateway-->>Frontend: Response
        Frontend->>Frontend: Stocker token (localStorage)
        Frontend-->>Client: Redirection vers dashboard
    end
    
    rect rgb(240, 220, 200)
        Note over Client,JWT: Processus de Connexion
        Client->>Frontend: Saisir email/password
        Frontend->>Gateway: POST /api/auth/login
        Gateway->>UserService: Forward request
        
        UserService->>DB: Trouver user par email
        DB-->>UserService: User trouvé
        
        UserService->>UserService: Vérifier mot de passe
        alt Mot de passe correct
            UserService->>JWT: Générer token JWT
            JWT-->>UserService: JWT token
            UserService-->>Gateway: 200 OK + {token, user}
            Gateway-->>Frontend: Response
            Frontend->>Frontend: Stocker token
            Frontend-->>Client: Connexion réussie
        else Mot de passe incorrect
            UserService-->>Gateway: 401 Unauthorized
            Gateway-->>Frontend: Error
            Frontend-->>Client: Message d'erreur
        end
    end
```

---

### 2. Inscription d'un Livreur

```mermaid
sequenceDiagram
    actor Utilisateur
    participant Frontend
    participant Gateway as API Gateway
    participant UserService
    participant DB as User DB
    
    rect rgb(244, 164, 96)
        Note over Utilisateur,DB: Inscription Livreur
        
        Utilisateur->>Frontend: Accéder "Devenir Livreur"
        Frontend->>Utilisateur: Formulaire inscription livreur
        
        Utilisateur->>Frontend: Soumettre formulaire<br/>(véhicule, immatriculation)
        
        Frontend->>Gateway: POST /api/livreurs/register<br/>Headers: Authorization Bearer {token}
        Gateway->>Gateway: Extraire userId du JWT
        
        Gateway->>UserService: Forward + userId
        
        UserService->>DB: Vérifier role = LIVREUR
        alt User est déjà LIVREUR
            UserService->>DB: Vérifier si Livreur existe
            alt Livreur existe déjà
                UserService-->>Gateway: 409 Conflict
                Gateway-->>Frontend: Erreur "Déjà inscrit"
            else Livreur n'existe pas
                UserService->>DB: Créer Livreur(userId, véhicule, etc.)
                DB-->>UserService: Livreur créé
                UserService-->>Gateway: 201 Created + Livreur
            end
        else User n'est pas LIVREUR
            UserService->>DB: Mettre à jour role = LIVREUR
            UserService->>DB: Créer Livreur(userId, véhicule, etc.)
            DB-->>UserService: User et Livreur créés
            
            UserService->>UserService: Générer nouveau JWT avec role LIVREUR
            UserService-->>Gateway: 201 Created + {newToken, livreur}
        end
        
        Gateway-->>Frontend: Response
        
        alt Succès
            Frontend->>Frontend: Mettre à jour token si nécessaire
            Frontend-->>Utilisateur: "Inscription réussie"<br/>Redirection vers dashboard livreur
        else Erreur
            Frontend-->>Utilisateur: Message d'erreur
        end
    end
```

---

### 3. Consultation et Recherche de Produits

```mermaid
sequenceDiagram
    actor Client
    participant Frontend
    participant Gateway as API Gateway
    participant ProduitService
    participant DB as Produit DB
    participant Cache as Cache Redis
    
    rect rgb(144, 238, 144)
        Note over Client,Cache: Consultation Catalogue
        
        Client->>Frontend: Accéder page "Produits"
        Frontend->>Gateway: GET /api/produits?page=0&size=20
        Gateway->>ProduitService: Forward request
        
        ProduitService->>Cache: Vérifier cache
        alt Cache Hit
            Cache-->>ProduitService: Produits (cached)
            ProduitService-->>Gateway: 200 OK + Page<Produit>
        else Cache Miss
            ProduitService->>DB: SELECT * FROM produit<br/>WHERE disponible=true<br/>LIMIT 20
            DB-->>ProduitService: List<Produit>
            ProduitService->>Cache: Mettre en cache (TTL 5min)
            ProduitService-->>Gateway: 200 OK + Page<Produit>
        end
        
        Gateway-->>Frontend: Response
        Frontend->>Frontend: Afficher grille de produits
        Frontend-->>Client: Page produits visible
    end
    
    rect rgb(173, 216, 230)
        Note over Client,DB: Recherche de Produits
        
        Client->>Frontend: Saisir "paracétamol" dans recherche
        Frontend->>Gateway: GET /api/produits/search?q=paracétamol
        Gateway->>ProduitService: Forward request
        
        ProduitService->>DB: SELECT * FROM produit<br/>WHERE (nom LIKE '%paracétamol%'<br/>OR description LIKE '%paracétamol%')<br/>AND disponible=true
        DB-->>ProduitService: List<Produit> matching
        
        ProduitService-->>Gateway: 200 OK + List<Produit>
        Gateway-->>Frontend: Response
        Frontend-->>Client: Résultats filtrés
    end
    
    rect rgb(255, 218, 185)
        Note over Client,DB: Détails d'un Produit
        
        Client->>Frontend: Cliquer sur un produit
        Frontend->>Gateway: GET /api/produits/42
        Gateway->>ProduitService: Forward request
        
        ProduitService->>DB: SELECT * FROM produit WHERE id=42
        DB-->>ProduitService: Produit
        
        ProduitService-->>Gateway: 200 OK + Produit
        Gateway-->>Frontend: Response
        Frontend-->>Client: Page détail produit
    end
```

---

### 4. Passer une Commande (Processus Complet)

```mermaid
sequenceDiagram
    actor Client
    participant Frontend
    participant Gateway as API Gateway
    participant CommandeService
    participant ProduitService
    participant LivraisonService
    participant UserService
    participant DB as Commande DB
    participant Notification
    
    rect rgb(255, 240, 245)
        Note over Client,Notification: Création Commande
        
        Client->>Frontend: Valider panier
        Frontend->>Frontend: Vérifier token JWT valide
        
        Frontend->>Gateway: POST /api/commandes<br/>Headers: Authorization<br/>Body: {lignes, adresse, mode}
        
        Gateway->>Gateway: Extraire userId du JWT
        Gateway->>CommandeService: Forward + userId
        
        CommandeService->>CommandeService: Générer numéro commande
        
        par Vérifications parallèles
            CommandeService->>ProduitService: GET /produits/bulk?ids=[1,5,12]
            ProduitService-->>CommandeService: List<Produit>
            
            CommandeService->>UserService: GET /users/{userId}
            UserService-->>CommandeService: User info
        end
        
        CommandeService->>CommandeService: Valider disponibilité stock
        
        alt Stock insuffisant
            CommandeService-->>Gateway: 400 Bad Request<br/>"Stock insuffisant pour produit X"
            Gateway-->>Frontend: Error
            Frontend-->>Client: Message erreur
        else Stock OK
            CommandeService->>CommandeService: Calculer montant total
            CommandeService->>CommandeService: Calculer frais livraison
            
            CommandeService->>DB: BEGIN TRANSACTION
            CommandeService->>DB: INSERT INTO commande
            CommandeService->>DB: INSERT INTO ligne_commande (x N)
            
            CommandeService->>ProduitService: PUT /produits/stock/decrease<br/>{produitId: quantite}
            ProduitService-->>CommandeService: Stock mis à jour
            
            CommandeService->>DB: COMMIT
            DB-->>CommandeService: Commande créée (id, numero)
            
            CommandeService->>LivraisonService: POST /livraisons<br/>{commandeId, adresse}
            LivraisonService->>LivraisonService: Générer numéro suivi
            LivraisonService->>LivraisonService: Calculer date livraison estimée
            LivraisonService-->>CommandeService: Livraison créée
            
            CommandeService->>Notification: Envoyer email confirmation
            
            CommandeService-->>Gateway: 201 Created + Commande
            Gateway-->>Frontend: Response
            
            Frontend->>Frontend: Vider panier
            Frontend-->>Client: "Commande confirmée"<br/>Afficher numéro commande
        end
    end
```

---

### 5. Validation et Préparation Commande (Pharmacien)

```mermaid
sequenceDiagram
    actor Pharmacien
    participant Frontend
    participant Gateway as API Gateway
    participant CommandeService
    participant LivraisonService
    participant ProduitService
    participant DB as Commande DB
    participant Notification
    
    rect rgb(152, 251, 152)
        Note over Pharmacien,Notification: Validation Commande
        
        Pharmacien->>Frontend: Consulter commandes en attente
        Frontend->>Gateway: GET /api/commandes?statut=EN_ATTENTE
        Gateway->>CommandeService: Forward
        
        CommandeService->>DB: SELECT * FROM commande<br/>WHERE statut='EN_ATTENTE'
        DB-->>CommandeService: List<Commande>
        
        CommandeService-->>Gateway: 200 OK + List<Commande>
        Gateway-->>Frontend: Response
        Frontend-->>Pharmacien: Afficher liste commandes
        
        Pharmacien->>Frontend: Sélectionner commande #CMD-001
        Frontend->>Gateway: GET /api/commandes/CMD-001
        Gateway->>CommandeService: Forward
        
        CommandeService->>DB: SELECT * avec lignes
        DB-->>CommandeService: Commande détaillée
        
        CommandeService-->>Frontend: Commande + Lignes
        Frontend-->>Pharmacien: Détails commande
        
        alt Commande nécessite prescription
            Pharmacien->>Frontend: Vérifier prescription jointe
            alt Prescription valide
                Pharmacien->>Frontend: Valider commande
            else Prescription invalide/manquante
                Pharmacien->>Frontend: Refuser commande
                Frontend->>Gateway: PUT /api/commandes/CMD-001/annuler
                Gateway->>CommandeService: Forward
                CommandeService->>DB: UPDATE statut = ANNULEE
                CommandeService->>Notification: Email client (annulation)
                CommandeService-->>Frontend: 200 OK
                Frontend-->>Pharmacien: "Commande annulée"
            end
        end
        
        Pharmacien->>Frontend: Cliquer "Valider"
        Frontend->>Gateway: PUT /api/commandes/CMD-001/valider
        Gateway->>CommandeService: Forward
        
        CommandeService->>DB: UPDATE statut = CONFIRMEE
        DB-->>CommandeService: OK
        
        CommandeService->>Notification: Email client (confirmation)
        Notification-->>CommandeService: Email envoyé
        
        CommandeService-->>Gateway: 200 OK + Commande
        Gateway-->>Frontend: Response
        Frontend-->>Pharmacien: "Commande validée"
    end
    
    rect rgb(255, 228, 181)
        Note over Pharmacien,Notification: Préparation Commande
        
        Pharmacien->>Frontend: Démarrer préparation
        Frontend->>Gateway: PUT /api/commandes/CMD-001/preparer
        Gateway->>CommandeService: Forward
        
        CommandeService->>DB: UPDATE statut = EN_PREPARATION
        CommandeService-->>Frontend: 200 OK
        
        Pharmacien->>Pharmacien: Préparer physiquement commande
        
        Pharmacien->>Frontend: Marquer "Prête"
        Frontend->>Gateway: PUT /api/commandes/CMD-001/prete
        Gateway->>CommandeService: Forward
        
        CommandeService->>DB: UPDATE statut = PRETE_POUR_EXPEDITION
        
        CommandeService->>LivraisonService: PUT /livraisons/commande/CMD-001<br/>{statut: PREPAREE}
        LivraisonService-->>CommandeService: OK
        
        CommandeService->>Notification: Notifier livreurs disponibles
        
        CommandeService-->>Gateway: 200 OK
        Gateway-->>Frontend: Response
        Frontend-->>Pharmacien: "Prête pour expédition"
    end
```

---

### 6. Gestion Livraison par Livreur (Processus Complet)

```mermaid
sequenceDiagram
    actor Livreur
    participant Frontend
    participant Gateway as API Gateway
    participant LivraisonService
    participant CommandeService
    participant UserService
    participant DB as Livraison DB
    participant Maps as Service Cartographie
    participant Notification
    
    rect rgb(255, 222, 173)
        Note over Livreur,Notification: Acceptation Livraison
        
        Livreur->>Frontend: Consulter livraisons disponibles
        Frontend->>Gateway: GET /api/livraisons-livreur/disponibles<br/>Headers: Authorization
        
        Gateway->>Gateway: Extraire userId du JWT
        Gateway->>LivraisonService: Forward + userId
        
        LivraisonService->>UserService: GET /livreurs/user/{userId}
        UserService-->>LivraisonService: Livreur info
        
        LivraisonService->>DB: SELECT * FROM livraison<br/>WHERE statut='PREPAREE'<br/>ORDER BY dateCreation
        DB-->>LivraisonService: List<Livraison>
        
        LivraisonService->>LivraisonService: Calculer distance depuis position livreur
        LivraisonService-->>Gateway: 200 OK + List<Livraison> (triées par distance)
        Gateway-->>Frontend: Response
        Frontend-->>Livreur: Afficher livraisons proches
        
        Livreur->>Frontend: Accepter livraison LIV-001
        Frontend->>Gateway: POST /api/livraisons-livreur/LIV-001/accepter
        Gateway->>LivraisonService: Forward + userId
        
        LivraisonService->>UserService: GET /livreurs/user/{userId}
        UserService-->>LivraisonService: Livreur(id, nom, tel, statut)
        
        alt Livreur déjà en livraison
            LivraisonService-->>Gateway: 409 Conflict<br/>"Vous avez déjà une livraison en cours"
            Gateway-->>Frontend: Error
            Frontend-->>Livreur: Message erreur
        else Livreur disponible
            LivraisonService->>DB: BEGIN TRANSACTION
            LivraisonService->>DB: UPDATE livraison<br/>SET livreur = nom, telephoneLivreur = tel,<br/>statut = 'EN_TRANSIT'
            LivraisonService->>DB: COMMIT
            
            LivraisonService->>UserService: PUT /livreurs/{livreurId}/statut<br/>{statut: EN_LIVRAISON}
            UserService-->>LivraisonService: Statut mis à jour
            
            LivraisonService->>CommandeService: PUT /commandes/LIV-001/statut<br/>{statut: EXPEDIEE}
            CommandeService-->>LivraisonService: OK
            
            LivraisonService->>Notification: Notifier client (livraison en cours)
            
            LivraisonService-->>Gateway: 200 OK + Livraison
            Gateway-->>Frontend: Response
            Frontend-->>Livreur: "Livraison acceptée"
        end
    end
    
    rect rgb(176, 224, 230)
        Note over Livreur,Notification: Démarrage et Suivi Livraison
        
        Livreur->>Frontend: Démarrer livraison
        Frontend->>Gateway: POST /api/livraisons-livreur/LIV-001/demarrer
        Gateway->>LivraisonService: Forward
        
        LivraisonService->>DB: UPDATE statut = EN_COURS_DE_LIVRAISON<br/>dateExpedition = NOW()
        
        LivraisonService->>Maps: GET /itineraire<br/>{origine: position_livreur, destination: adresse}
        Maps-->>LivraisonService: Itinéraire + temps estimé
        
        LivraisonService->>DB: Sauvegarder itinéraire
        
        LivraisonService->>CommandeService: PUT /commandes/statut<br/>{statut: EN_COURS_DE_LIVRAISON}
        
        LivraisonService->>Notification: Notifier client (livreur en route + ETA)
        
        LivraisonService-->>Gateway: 200 OK + {livraison, itineraire}
        Gateway-->>Frontend: Response
        Frontend->>Frontend: Afficher carte + itinéraire
        Frontend-->>Livreur: Navigation active
        
        loop Toutes les 30 secondes
            Frontend->>Frontend: Obtenir position GPS
            Frontend->>Gateway: PUT /api/livraisons-livreur/LIV-001/position<br/>{lat, lng}
            Gateway->>LivraisonService: Forward
            
            LivraisonService->>DB: UPDATE livraison SET latitude, longitude
            LivraisonService->>UserService: PUT /livreurs/{id}/position
            
            LivraisonService->>LivraisonService: Vérifier proximité destination (< 100m)
            alt Proche de la destination
                LivraisonService->>Notification: Notifier client (livreur arrive)
            end
            
            LivraisonService-->>Gateway: 200 OK
        end
    end
    
    rect rgb(255, 192, 203)
        Note over Livreur,Notification: Confirmation Livraison
        
        Livreur->>Frontend: Arriver à destination
        Frontend-->>Livreur: "Confirmer arrivée"
        
        Livreur->>Frontend: Cliquer "Je suis arrivé"
        Frontend->>Gateway: POST /api/livraisons-livreur/LIV-001/arriver
        Gateway->>LivraisonService: Forward
        
        LivraisonService->>Notification: Notifier client (livreur arrivé)
        LivraisonService-->>Frontend: 200 OK
        
        Livreur->>Livreur: Remettre colis au client
        Livreur->>Frontend: Confirmer livraison
        
        Frontend-->>Livreur: Modal confirmation<br/>"Code de vérification ?"
        Livreur->>Frontend: Saisir code (optionnel)
        
        Frontend->>Gateway: POST /api/livraisons-livreur/LIV-001/confirmer<br/>{code, commentaire}
        Gateway->>LivraisonService: Forward
        
        LivraisonService->>DB: UPDATE livraison<br/>SET statut = LIVREE,<br/>dateLivraisonReelle = NOW()
        
        LivraisonService->>CommandeService: PUT /commandes/statut<br/>{statut: LIVREE}
        
        LivraisonService->>UserService: PUT /livreurs/{id}/statut<br/>{statut: DISPONIBLE}
        
        LivraisonService->>Notification: Email client (livraison confirmée)
        
        LivraisonService-->>Gateway: 200 OK + Livraison
        Gateway-->>Frontend: Response
        
        Frontend->>Frontend: Afficher animation succès
        Frontend-->>Livreur: "Livraison terminée ✓"<br/>+ Gains de la course
    end
```

---

### 7. Suivi de Livraison (Client)

```mermaid
sequenceDiagram
    actor Client
    participant Frontend
    participant Gateway as API Gateway
    participant LivraisonService
    participant CommandeService
    participant DB as Livraison DB
    participant WebSocket
    
    rect rgb(230, 230, 250)
        Note over Client,WebSocket: Suivi en Temps Réel
        
        Client->>Frontend: Cliquer "Suivre ma livraison"
        Frontend->>Gateway: GET /api/commandes/CMD-001
        Gateway->>CommandeService: Forward
        
        CommandeService->>DB: SELECT commande
        DB-->>CommandeService: Commande
        
        CommandeService-->>Gateway: 200 OK + Commande {commandeId}
        Gateway-->>Frontend: Response
        
        Frontend->>Gateway: GET /api/livraisons/commande/CMD-001
        Gateway->>LivraisonService: Forward
        
        LivraisonService->>DB: SELECT * FROM livraison<br/>WHERE commandeId = CMD-001
        DB-->>LivraisonService: Livraison
        
        LivraisonService-->>Gateway: 200 OK + Livraison
        Gateway-->>Frontend: Response
        
        Frontend->>Frontend: Afficher infos livraison
        Frontend-->>Client: Page suivi livraison
        
        alt Statut = EN_COURS_DE_LIVRAISON
            Frontend->>WebSocket: Connect WS<br/>/livraisons/LIV-001/track
            
            loop Toutes les 5 secondes
                LivraisonService->>DB: SELECT latitude, longitude<br/>FROM livraison WHERE id=LIV-001
                DB-->>LivraisonService: Position
                
                LivraisonService->>WebSocket: Broadcast position update
                WebSocket-->>Frontend: {lat, lng, eta}
                
                Frontend->>Frontend: Mettre à jour marqueur sur carte
                Frontend-->>Client: Position livreur mise à jour
            end
            
            alt Livreur proche (< 500m)
                LivraisonService->>WebSocket: Broadcast "Livreur arrive"
                WebSocket-->>Frontend: Alert proximity
                Frontend->>Frontend: Afficher notification
                Frontend-->>Client: "Votre livreur arrive dans 2 min"
            end
        else Statut = autre
            Frontend-->>Client: Afficher statut actuel<br/>(timeline visuelle)
        end
    end
```

---

## 📊 Matrice de Complexité des Use Cases

| Use Case | Acteurs | Complexité | Services Impliqués | Priorité |
|----------|---------|------------|-------------------|----------|
| Inscription/Connexion | Client, Pharmacien, Livreur, Admin | Moyenne | User Service | ⭐⭐⭐ Critique |
| Consulter Produits | Client, Pharmacien | Faible | Produit Service | ⭐⭐⭐ Critique |
| Passer Commande | Client | Élevée | Commande, Produit, Livraison, User | ⭐⭐⭐ Critique |
| Gérer Produits | Pharmacien, Admin | Moyenne | Produit Service | ⭐⭐ Importante |
| Valider Commande | Pharmacien | Moyenne | Commande, Notification | ⭐⭐⭐ Critique |
| S'inscrire Livreur | Utilisateur → Livreur | Moyenne | User Service | ⭐⭐ Importante |
| Gérer Livraison | Livreur | Élevée | Livraison, Commande, User, Maps | ⭐⭐⭐ Critique |
| Suivre Livraison | Client | Moyenne | Livraison, WebSocket | ⭐⭐ Importante |
| Annuler Commande | Client | Moyenne | Commande, Livraison, Produit | ⭐ Normale |
| Gérer Stock | Pharmacien | Faible | Produit Service | ⭐ Normale |

---

## 🎭 Scénarios d'Exception

### Scénario 1 : Stock Insuffisant lors de la Commande

```mermaid
sequenceDiagram
    actor Client
    participant Frontend
    participant CommandeService
    participant ProduitService
    
    Client->>Frontend: Passer commande (Produit A x 5)
    Frontend->>CommandeService: POST /commandes
    
    CommandeService->>ProduitService: Vérifier stock Produit A
    ProduitService-->>CommandeService: Stock actuel = 3
    
    CommandeService-->>Frontend: 400 Bad Request<br/>{error: "Stock insuffisant",<br/>disponible: 3, demandé: 5}
    
    Frontend-->>Client: "Désolé, seulement 3 unités disponibles"<br/>+ Proposition ajuster quantité
    
    Client->>Frontend: Ajuster à 3 unités
    Frontend->>CommandeService: POST /commandes (Produit A x 3)
    CommandeService-->>Frontend: 201 Created
```

### Scénario 2 : Livreur Indisponible pendant Livraison

```mermaid
sequenceDiagram
    actor Livreur
    participant Frontend
    participant LivraisonService
    participant Admin
    
    Note over Livreur,Admin: Problème pendant livraison
    
    Livreur->>Frontend: Signaler problème<br/>(panne, accident, client absent)
    
    Frontend->>LivraisonService: PUT /livraisons/LIV-001/probleme<br/>{type: "CLIENT_ABSENT", commentaire}
    
    LivraisonService->>LivraisonService: Mettre statut = ECHEC
    LivraisonService->>Admin: Notification problème
    
    Admin->>LivraisonService: Réassigner à autre livreur
    LivraisonService-->>Livreur: Libération livraison
```

### Scénario 3 : Token JWT Expiré

```mermaid
sequenceDiagram
    actor User
    participant Frontend
    participant Gateway
    participant UserService
    
    User->>Frontend: Action (ex: voir mes commandes)
    Frontend->>Gateway: GET /api/commandes<br/>Authorization: Bearer {expired_token}
    
    Gateway->>Gateway: Valider JWT
    Gateway-->>Frontend: 401 Unauthorized<br/>{error: "Token expired"}
    
    Frontend->>Frontend: Détecter 401
    Frontend->>Frontend: Supprimer token
    Frontend-->>User: Redirection vers /login<br/>"Session expirée, reconnectez-vous"
    
    User->>Frontend: Se reconnecter
    Frontend->>UserService: POST /auth/login
    UserService-->>Frontend: Nouveau token
    Frontend->>Frontend: Stocker nouveau token
    Frontend-->>User: Retour à la page demandée
```

---

## 🔄 Flux de Données Principal

```mermaid
flowchart LR
    A[Client se connecte] --> B[Consulte catalogue]
    B --> C[Ajoute produits au panier]
    C --> D[Passe commande]
    D --> E[Commande créée<br/>STATUT: EN_ATTENTE]
    E --> F[Pharmacien valide]
    F --> G[Pharmacien prépare<br/>STATUT: EN_PREPARATION]
    G --> H[Commande prête<br/>STATUT: PRETE_POUR_EXPEDITION]
    H --> I[Livraison créée<br/>STATUT: PREPAREE]
    I --> J[Livreur accepte<br/>STATUT: EN_TRANSIT]
    J --> K[Livreur démarre<br/>STATUT: EN_COURS_DE_LIVRAISON]
    K --> L[Client suit en temps réel]
    L --> M[Livreur arrive]
    M --> N[Livraison confirmée<br/>STATUT: LIVREE]
    N --> O[Client satisfait ✓]
    
    style A fill:#4A90E2
    style D fill:#FFA500
    style F fill:#50C878
    style J fill:#F4A460
    style N fill:#32CD32
    style O fill:#FFD700
```

---

## 📈 Métriques et KPIs

| Métrique | Description | Objectif |
|----------|-------------|----------|
| **Temps moyen commande** | De la création à la livraison | < 48h |
| **Taux de conversion** | Visiteurs → Commandes | > 5% |
| **Taux d'annulation** | Commandes annulées / Total | < 3% |
| **Satisfaction livreur** | Note moyenne livreurs | > 4.5/5 |
| **Temps moyen livraison** | De l'expédition à la livraison | < 2h |
| **Taux de disponibilité API** | Uptime des services | > 99.9% |

---

## 🛡️ Considérations de Sécurité

### Authentification et Autorisation

```mermaid
flowchart TD
    A[Request] --> B{Token présent ?}
    B -->|Non| C[401 Unauthorized]
    B -->|Oui| D{Token valide ?}
    D -->|Non| C
    D -->|Oui| E{Rôle autorisé ?}
    E -->|Non| F[403 Forbidden]
    E -->|Oui| G[Exécuter action]
    G --> H[200 OK / 201 Created]
    
    style C fill:#FF6B6B
    style F fill:#FFA500
    style H fill:#51CF66
```

### Matrice d'Autorisation

| Endpoint | USER | PHARMACIST | LIVREUR | ADMIN |
|----------|------|------------|---------|-------|
| GET /produits | ✅ | ✅ | ✅ | ✅ |
| POST /produits | ❌ | ✅ | ❌ | ✅ |
| POST /commandes | ✅ | ✅ | ❌ | ✅ |
| GET /commandes (toutes) | ❌ | ✅ | ❌ | ✅ |
| GET /commandes (mes) | ✅ | ✅ | ❌ | ✅ |
| PUT /commandes/valider | ❌ | ✅ | ❌ | ✅ |
| GET /livraisons-livreur/* | ❌ | ❌ | ✅ | ✅ |
| POST /livreurs/register | ✅ | ✅ | ✅ | ✅ |

---

**Généré le** : 26 décembre 2025  
**Version** : 1.0  
**Auteur** : Online Pharmacy Development Team
