# Test d'Authentification par Rôle - Documentation

## 📋 Résumé

Ce document fournit une vue d'ensemble complète du système d'authentification et d'autorisation par rôle pour l'application Online Pharmacy.

## 🔐 Rôles Disponibles

```
┌─────────────┬──────────────────────────────┐
│ Rôle        │ Description                  │
├─────────────┼──────────────────────────────┤
│ USER        │ Client standard              │
│ LIVREUR     │ Livreur/Coursier            │
│ PHARMACIST  │ Pharmacien/Préparateur      │
│ ADMIN       │ Administrateur système      │
└─────────────┴──────────────────────────────┘
```

## 🔍 État Actuel de la Sécurité

### ✅ Ce qui est implémenté

1. **Authentification JWT**
   - Token JWT généré à la connexion
   - Bearer token utilisé dans les en-têtes Authorization
   - Validation du token sur les requêtes protégées

2. **Enregistrement par rôle**
   - Rôle USER : `/api/auth/register`
   - Rôle LIVREUR : `/api/auth/register-livreur`
   - Autres rôles : création manuelle par ADMIN (non encore implémentée)

3. **Gestion des utilisateurs**
   - Stockage sécurisé du mot de passe (BCrypt)
   - Vérification de l'email unique
   - Validation des données à l'enregistrement

4. **Endpoints publics**
   - `/api/auth/**` : Toutes les routes publiques
   - Pas de limite de débit (à implémenter)

### ❌ Ce qui manque

1. **Contrôle d'accès granulaire**
   - Pas d'annotation `@PreAuthorize` ou `@Secured` sur les endpoints
   - Tous les endpoints sont actuellement accessibles avec un token valide
   - Pas de vérification de rôle au niveau du contrôleur

2. **Permissions par endpoint**
   - Les restrictions de rôle ne sont pas implémentées
   - Les livreurs peuvent accéder aux endpoints admin
   - Les utilisateurs standard peuvent voir toutes les commandes

3. **Audit et logging**
   - Pas de log des tentatives d'accès refusées
   - Pas d'historique des modifications par rôle

4. **Rate limiting**
   - Pas de protection contre les attaques par force brute
   - Pas de limite de requêtes par utilisateur

5. **Rôles additionnels**
   - PHARMACIST et ADMIN ne peuvent pas être créés via le frontend
   - Pas de système de gestion des rôles par ADMIN

## 📊 Matrice de Permissions Recommandée

### USER (Client)
```
✓ Créer son compte
✓ Se connecter
✓ Consulter ses propres commandes
✓ Consulter l'historique de ses livraisons
✓ Suivre ses livraisons en cours
✓ Créer une commande
✓ Consulter les produits disponibles

✗ Voir les commandes des autres
✗ Assigner des livreurs
✗ Modifier le statut d'une commande
✗ Accéder à l'admin
```

### LIVREUR (Coursier)
```
✓ Se connecter
✓ Consulter ses livraisons assignées
✓ Mettre à jour sa position GPS
✓ Changer son statut (disponible/occupé)
✓ Consulter l'itinéraire détaillé
✓ Récupérer les coordonnées des clients

✗ Créer des commandes
✗ Consulter les commandes des autres
✗ Assigner d'autres livreurs
✗ Voir les données financières
```

### PHARMACIST (Pharmacien)
```
✓ Se connecter
✓ Consulter toutes les commandes
✓ Changer le statut des commandes
✓ Consulter tous les livreurs disponibles
✓ Assigner des livreurs aux commandes
✓ Consulter les stocks de produits
✓ Voir les rapports de livraison

✗ Créer/modifier les produits
✗ Modifier les tarifs
✗ Gérer les utilisateurs
✗ Accéder à l'admin système
```

### ADMIN (Administrateur)
```
✓ Accès complet à tous les endpoints
✓ Créer/modifier/supprimer des utilisateurs
✓ Gérer les rôles et permissions
✓ Consulter les logs et statistiques
✓ Configurer le système
✓ Voir les rapports financiers
```

## 🚀 Plan d'Implémentation des Contrôles d'Accès

### Phase 1 : Sécurisation des endpoints principaux

1. Ajouter la dépendance Spring Security (déjà présente)
2. Activer `@PreAuthorize` dans `SecurityConfig`
3. Ajouter les annotations sur les contrôleurs principaux :

```java
@PreAuthorize("hasRole('ADMIN')")
@GetMapping("/api/users")
public List<User> getAllUsers() { }

@PreAuthorize("hasRole('USER') or hasRole('PHARMACIST') or hasRole('ADMIN')")
@PostMapping("/api/commandes")
public Commande createCommande(@RequestBody CommandeRequest request) { }

@PreAuthorize("hasRole('LIVREUR') or hasRole('ADMIN')")
@PutMapping("/api/livreurs/{id}/position")
public Livreur updatePosition(@PathVariable Long id, ...) { }
```

### Phase 2 : Validation métier

1. Ajouter des services d'autorisation personnalisés
2. Implémenter les vérifications métier :
   - Un USER ne peut consulter que ses propres commandes
   - Un LIVREUR ne peut consulter que ses livraisons assignées
   - Un PHARMACIST peut assigner des livreurs

```java
@Service
public class AuthorizationService {
    public boolean canAccessCommande(Long userId, Long commandeId) {
        // Logique métier
    }
    
    public boolean canAssignLivreur(Long pharmacistId, Long livraisonId) {
        // Logique métier
    }
}
```

### Phase 3 : Audit et logging

1. Implémenter un intercepteur pour logger les tentatives d'accès
2. Enregistrer les modifications importantes par rôle
3. Créer un endpoint ADMIN pour voir les logs

### Phase 4 : Protection supplémentaire

1. Ajouter rate limiting avec Spring Cloud CircuitBreaker
2. Implémenter CSRF protection si nécessaire
3. Ajouter des en-têtes de sécurité (CSP, X-Frame-Options, etc.)

## 🧪 Tests d'Authentification

### Scripts Fournis

1. **test-authentication-roles.ps1**
   - Crée des utilisateurs pour chaque rôle
   - Teste la connexion (login)
   - Vérifie l'accès aux endpoints

   Exécution :
   ```powershell
   .\test-authentication-roles.ps1
   ```

2. **test-authorization-matrix.ps1**
   - Affiche la matrice de permissions
   - Affiche la matrice d'endpoints
   - Donne des recommandations de sécurité

   Exécution :
   ```powershell
   .\test-authorization-matrix.ps1
   ```

### Test Manuel d'une Route

```powershell
# 1. S'enregistrer
$registerBody = @{
    prenom    = "Test"
    nom       = "User"
    email     = "test@example.com"
    password  = "Test@1234"
    telephone = "0600000000"
} | ConvertTo-Json

$registerResult = Invoke-RestMethod -Uri "http://localhost:8084/api/auth/register" `
    -Method Post `
    -Headers @{'Content-Type' = 'application/json'} `
    -Body $registerBody

$token = $registerResult.token

# 2. Accéder à un endpoint protégé
Invoke-RestMethod -Uri "http://localhost:8082/api/livraisons" `
    -Method Get `
    -Headers @{'Authorization' = "Bearer $token"}
```

## 📝 Configuration Spring Security

La configuration actuelle dans `SecurityConfig.java` :

```java
@Configuration
@EnableWebSecurity
public class SecurityConfig {
    
    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
            .csrf(AbstractHttpConfigurer::disable)
            .cors(cors -> cors.configurationSource(corsConfigurationSource()))
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/api/auth/**").permitAll()
                .requestMatchers("/h2-console/**").permitAll()
                .requestMatchers("/actuator/**").permitAll()
                .anyRequest().permitAll()  // ⚠️ ATTENTION: Trop permissif!
            )
            .sessionManagement(session -> session
                .sessionCreationPolicy(SessionCreationPolicy.STATELESS)
            )
            .authenticationProvider(authenticationProvider());
        
        return http.build();
    }
}
```

### ⚠️ Problème : `.anyRequest().permitAll()` 

Cela permet à **tous** les utilisateurs (authentifiés ou non) d'accéder à **tous** les endpoints.

### Correction Recommandée :

```java
.authorizeHttpRequests(auth -> auth
    .requestMatchers("/api/auth/**").permitAll()
    .requestMatchers("/h2-console/**").permitAll()
    .requestMatchers("/actuator/**").permitAll()
    
    // Endpoints publics
    .requestMatchers(HttpMethod.GET, "/api/produits/**").permitAll()
    
    // USER
    .requestMatchers(HttpMethod.POST, "/api/commandes").hasRole("USER")
    .requestMatchers(HttpMethod.GET, "/api/commandes/*/livraisons").hasRole("USER")
    
    // LIVREUR
    .requestMatchers(HttpMethod.PUT, "/api/livreurs/*/position").hasRole("LIVREUR")
    .requestMatchers(HttpMethod.PUT, "/api/livreurs/*/statut").hasRole("LIVREUR")
    
    // PHARMACIST
    .requestMatchers(HttpMethod.PUT, "/api/commandes/*/statut").hasRole("PHARMACIST")
    .requestMatchers(HttpMethod.PUT, "/api/livraisons/*/livreur").hasRole("PHARMACIST")
    
    // ADMIN
    .requestMatchers("/api/admin/**").hasRole("ADMIN")
    
    // Tout le reste nécessite une authentification
    .anyRequest().authenticated()
)
```

## 📞 Endpoints de Test par Rôle

### Authentification (PUBLIC)
```
POST   /api/auth/register           - Créer un compte USER
POST   /api/auth/register-livreur   - Créer un compte LIVREUR  
POST   /api/auth/login              - Se connecter
GET    /api/auth/test               - Vérifier le service
```

### Livreurs
```
GET    /api/livreurs/available      - Lister les livreurs dispo (PHARMACIST, ADMIN)
POST   /api/livreurs/register       - Enregistrer un livreur (ADMIN)
GET    /api/livreurs/user/{userId}  - Récupérer le profil livreur (LIVREUR, ADMIN)
GET    /api/livreurs/check/{userId} - Vérifier si c'est un livreur (LIVREUR, ADMIN)
PUT    /api/livreurs/{id}/position  - Mettre à jour GPS (LIVREUR, ADMIN)
PUT    /api/livreurs/{id}/statut    - Changer le statut (LIVREUR, ADMIN)
```

### Commandes
```
POST   /api/commandes               - Créer une commande (USER, PHARMACIST, ADMIN)
GET    /api/commandes               - Lister toutes les commandes (PHARMACIST, ADMIN)
GET    /api/commandes/{id}          - Récupérer une commande (USER, PHARMACIST, ADMIN)
GET    /api/commandes/numero/{num}  - Chercher par numéro (USER, PHARMACIST, ADMIN)
GET    /api/commandes/client/{email}- Commandes d'un client (USER*, PHARMACIST, ADMIN)
PUT    /api/commandes/{id}/statut   - Changer le statut (PHARMACIST, ADMIN)
```

### Livraisons
```
GET    /api/livraisons              - Lister toutes (PHARMACIST, ADMIN)
GET    /api/livraisons/{id}         - Récupérer une (LIVREUR, PHARMACIST, ADMIN)
GET    /api/livraisons/suivi/{num}  - Suivre par numéro (USER, LIVREUR, PHARMACIST, ADMIN)
GET    /api/livraisons/commande/{id}- Par commande (USER, LIVREUR, PHARMACIST, ADMIN)
POST   /api/livraisons              - Créer une (PHARMACIST, ADMIN)
PUT    /api/livraisons/{id}/statut  - Changer statut (PHARMACIST, ADMIN)
PUT    /api/livraisons/{id}/livreur - Assigner un livreur (PHARMACIST, ADMIN)
```

### Itinéraires
```
GET    /api/itineraires/{id}        - Obtenir l'itinéraire (LIVREUR, PHARMACIST, ADMIN)
GET    /api/itineraires/map/{id}    - Données pour carte (LIVREUR, PHARMACIST, ADMIN)
GET    /api/itineraires/pharmacie   - Position pharmacie (PUBLIC)
```

## ✅ Checklist d'Implémentation

- [ ] Activer `@PreAuthorize` dans SecurityConfig
- [ ] Ajouter les annotations de sécurité sur tous les endpoints
- [ ] Créer un service d'autorisation pour les vérifications métier
- [ ] Implémenter les tests unitaires pour chaque rôle/endpoint
- [ ] Ajouter le logging des tentatives d'accès refusées
- [ ] Implémenter rate limiting
- [ ] Créer les rôles PHARMACIST et ADMIN via une interface d'administration
- [ ] Documenter les erreurs HTTP de sécurité (401, 403)
- [ ] Tester avec les scripts fournis
- [ ] Déployer en production avec les contrôles en place

## 🔗 Ressources

- [Spring Security Documentation](https://spring.io/projects/spring-security)
- [JWT Best Practices](https://tools.ietf.org/html/rfc8949)
- [OWASP Authorization Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html)
