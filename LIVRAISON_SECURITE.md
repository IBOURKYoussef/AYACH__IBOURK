# Sécurité des Services de Livraison

## Vue d'ensemble

Les services de livraison (livraison-service et itineraireController) sont maintenant entièrement sécurisés avec:
- **JWT Bearer Token Authentication** via JwtAuthenticationFilter
- **Role-Based Access Control** avec @PreAuthorize
- **Method-Level Security** pour chaque endpoint

---

## 🔐 Architecture de Sécurité

### 1. **JwtAuthenticationFilter (livraison-service)**

Filtre qui s'exécute sur CHAQUE requête:

```java
@Component
public class JwtAuthenticationFilter extends OncePerRequestFilter {
    // Extrait le token du header: Authorization: Bearer {token}
    // Parse le JWT et extrait username + role
    // Définit l'authentification dans SecurityContext
    // @PreAuthorize peut alors évaluer les droits
}
```

**Flux:**
1. Client envoie: `Authorization: Bearer eyJhb...`
2. Filter extrait le token après "Bearer "
3. JwtService.extractAllClaims() parse le JWT
4. JwtService.extractRole(token) récupère le rôle
5. UsernamePasswordAuthenticationToken créé avec autorités
6. SecurityContext.setAuthentication() exécuté
7. @PreAuthorize évalue hasRole() ou hasAnyRole()

### 2. **SecurityConfig (livraison-service)**

Configuration Spring Security:

```java
@Configuration
@EnableWebSecurity
@EnableMethodSecurity(prePostEnabled = true)  // ← Active @PreAuthorize
public class SecurityConfig {
    
    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) {
        http
            .csrf().disable()
            .authorizeHttpRequests()
                .requestMatchers("/api/itineraires/pharmacie").permitAll()  // ← Endpoint public
                .requestMatchers("/actuator/**", "/health").permitAll()
                .anyRequest().authenticated()  // ← Tous les autres endpoints REQUIRENT auth
            .and()
            .addFilterBefore(jwtAuthenticationFilter, UsernamePasswordAuthenticationFilter.class)  // ← JWT filter
            .sessionManagement().sessionCreationPolicy(SessionCreationPolicy.STATELESS);  // ← Sans session
        return http.build();
    }
}
```

---

## 🛡️ Endpoints Sécurisés

### **LivraisonController (livraison-service:8083)**

#### GET `/api/livraisons`
```
Autorisé: PHARMACIST, ADMIN
Bloqué: USER, LIVREUR
Statut non-autorisé: 403 Forbidden
```
- **Cas d'usage:** Pharmacist/Admin voient TOUTES les livraisons
- **@PreAuthorize:** `hasAnyRole('PHARMACIST', 'ADMIN')`

#### GET `/api/livraisons/{id}`
```
Autorisé: LIVREUR, PHARMACIST, ADMIN
Bloqué: USER
Statut non-autorisé: 403 Forbidden
```
- **Cas d'usage:** Livreur voir ses livraisons, Pharmacist/Admin voir toutes
- **@PreAuthorize:** `hasAnyRole('LIVREUR', 'PHARMACIST', 'ADMIN')`

#### GET `/api/livraisons/commande/{commandeId}`
```
Autorisé: USER, LIVREUR, PHARMACIST, ADMIN
Bloqué: Aucun (si token valide)
Statut non-autorisé: 403 Forbidden
```
- **Cas d'usage:** Client suive sa livraison
- **@PreAuthorize:** `hasAnyRole('USER', 'LIVREUR', 'PHARMACIST', 'ADMIN')`

#### GET `/api/livraisons/suivi/{numero}`
```
Autorisé: USER, LIVREUR, PHARMACIST, ADMIN
Bloqué: Aucun (si token valide)
Statut non-autorisé: 403 Forbidden
```
- **Cas d'usage:** Suivi public avec numéro de livraison
- **@PreAuthorize:** `hasAnyRole('USER', 'LIVREUR', 'PHARMACIST', 'ADMIN')`

#### POST `/api/livraisons`
```
Autorisé: USER, PHARMACIST, ADMIN
Bloqué: LIVREUR
Statut non-autorisé: 403 Forbidden
```
- **Cas d'usage:** Créer une nouvelle livraison
- **@PreAuthorize:** `hasAnyRole('USER', 'PHARMACIST', 'ADMIN')`

#### PUT `/api/livraisons/{id}/statut`
```
Autorisé: PHARMACIST, ADMIN
Bloqué: USER, LIVREUR
Statut non-autorisé: 403 Forbidden
```
- **Cas d'usage:** Changer statut (EN_ATTENTE → EN_TRANSIT → LIVREE)
- **@PreAuthorize:** `hasAnyRole('PHARMACIST', 'ADMIN')`

#### PUT `/api/livraisons/{id}/livreur`
```
Autorisé: PHARMACIST, ADMIN
Bloqué: USER, LIVREUR
Statut non-autorisé: 403 Forbidden
```
- **Cas d'usage:** Assigner un livreur
- **@PreAuthorize:** `hasAnyRole('PHARMACIST', 'ADMIN')`

---

### **ItineraireController (livraison-service:8083)**

#### GET `/api/itineraires/{livraisonId}`
```
Autorisé: LIVREUR, PHARMACIST, ADMIN
Bloqué: USER
Statut non-autorisé: 403 Forbidden
```
- **Cas d'usage:** Calculer itinéraire livraison
- **@PreAuthorize:** `hasAnyRole('LIVREUR', 'PHARMACIST', 'ADMIN')`
- **Paramètres:** ?livreurLat=33.57&livreurLon=-7.59

#### GET `/api/itineraires/map/{livraisonId}`
```
Autorisé: LIVREUR, PHARMACIST, ADMIN
Bloqué: USER
Statut non-autorisé: 403 Forbidden
```
- **Cas d'usage:** Afficher sur carte
- **@PreAuthorize:** `hasAnyRole('LIVREUR', 'PHARMACIST', 'ADMIN')`

#### GET `/api/itineraires/pharmacie`
```
Autorisé: ANYONE (pas besoin de token)
```
- **Cas d'usage:** Position de la pharmacie (données publiques)
- **@PreAuthorize:** `permitAll()`
- **Pas besoin:** Header Authorization

---

## ⚠️ Codes d'Erreur HTTP

| Code | Signification | Cause |
|------|---------------|-------|
| **200 OK** | Succès | Token valide + droits OK |
| **401 Unauthorized** | Non authentifié | Token manquant ou invalide |
| **403 Forbidden** | Authentifié mais sans droits | Token valide mais role insuffisant |
| **404 Not Found** | Ressource inexistante | ID livraison inexistant |
| **500 Internal Server Error** | Erreur serveur | Exception non gérée |

### Exemples:

```bash
# ✓ Succès - PHARMACIST accède à GET /api/livraisons
curl -H "Authorization: Bearer {token_pharmacist}" \
     http://localhost:8083/api/livraisons
→ 200 OK + Liste des livraisons

# ✗ 401 Unauthorized - Pas de token
curl http://localhost:8083/api/livraisons
→ 401 Unauthorized

# ✗ 403 Forbidden - USER essaie GET /api/livraisons
curl -H "Authorization: Bearer {token_user}" \
     http://localhost:8083/api/livraisons
→ 403 Forbidden (USER n'a pas le role PHARMACIST/ADMIN)

# ✓ Succès - Endpoint public
curl http://localhost:8083/api/itineraires/pharmacie
→ 200 OK + Position pharmacie (pas besoin de token)
```

---

## 🔑 Configuration JWT

**Fichier:** `/livraison-service/src/main/resources/application.properties`

```properties
# JWT Configuration
jwt.secret=PharmacySecretKey2024VeryLongSecretKeyForJWTTokenGenerationMustBeAtLeast256Bits
jwt.expiration=86400000  # 24 heures en millisecondes

# Server
server.port=8083
```

**⚠️ IMPORTANT:** 
- `jwt.secret` DOIT être identique sur tous les services
- Sinon, tokens générés par user-service ne seront pas validés par livraison-service

---

## 🧪 Tests de Sécurité (Postman)

### Étape 1: Créer les Utilisateurs

```bash
POST http://localhost:8084/api/auth/register
{
  "prenom": "Pierre",
  "nom": "Courier",
  "email": "livreur@example.com",
  "password": "Test@1234",
  "telephone": "0603000001"
}
# Réponse: User créé avec role=LIVREUR
```

### Étape 2: Se Connecter et Récupérer Token

```bash
POST http://localhost:8084/api/auth/login
{
  "email": "livreur@example.com",
  "password": "Test@1234"
}
# Réponse:
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "role": "LIVREUR"
}
# ← Copier ce token dans la variable token_livreur
```

### Étape 3: Tester les Endpoints

#### Test 1: ✓ Succès - LIVREUR accède son endpoint

```bash
GET http://localhost:8083/api/livraisons/1
Headers:
  Authorization: Bearer {token_livreur}

Résultat: 200 OK
```

#### Test 2: ✗ 403 Forbidden - LIVREUR essaie accéder aux ALL livraisons

```bash
GET http://localhost:8083/api/livraisons
Headers:
  Authorization: Bearer {token_livreur}

Résultat: 403 Forbidden
Message: "Access Denied: LIVREUR n'a pas le role PHARMACIST ou ADMIN"
```

#### Test 3: ✓ Succès - Public endpoint

```bash
GET http://localhost:8083/api/itineraires/pharmacie
(PAS de header Authorization)

Résultat: 200 OK
```

---

## 🛠️ Dépannage

### Problème 1: "401 Unauthorized" sur tous les endpoints

**Cause:** Token invalide ou expiré

**Solutions:**
1. Vérifier que le token n'est pas vide
2. Vérifier qu'il commence par "Bearer "
3. Vérifier qu'il ne date pas de plus de 24h
4. Refaire un login pour obtenir un nouveau token

### Problème 2: "403 Forbidden" sur endpoint autorisé

**Cause:** Role insuffisant pour l'endpoint

**Solutions:**
1. Vérifier le role du token: decoder le JWT sur https://jwt.io
2. Vérifier que c'est un role autorisé pour cet endpoint (voir table plus haut)
3. Si besoin, créer un compte avec le bon role (PHARMACIST vs LIVREUR)

### Problème 3: "500 Internal Server Error"

**Cause:** Exception dans le code

**Solutions:**
1. Regarder les logs du livraison-service
2. Vérifier que jwt.secret est identique sur user-service et livraison-service
3. Vérifier que la base de données H2 a les données (id existant, etc.)

### Problème 4: Endpoint public retourne 401

**Cause:** Pas configuré comme public dans SecurityConfig

**Solution:**
```java
.requestMatchers("/api/itineraires/pharmacie").permitAll()
```
- Vérifier cette ligne existe dans SecurityConfig
- Sinon l'ajouter et recompiler

---

## 📊 Matrice de Sécurité

```
                    USER  LIVREUR  PHARMACIST  ADMIN
GET /livraisons      ✗      ✗         ✓         ✓
GET /livraisons/{id} ✗      ✓         ✓         ✓
GET /commande/{id}   ✓      ✓         ✓         ✓
GET /suivi/{num}     ✓      ✓         ✓         ✓
POST /livraisons     ✓      ✗         ✓         ✓
PUT /statut          ✗      ✗         ✓         ✓
PUT /livreur         ✗      ✗         ✓         ✓
GET /itineraires/*   ✗      ✓         ✓         ✓
GET /pharmacie       ✓      ✓         ✓         ✓  (public)
```

✓ = Autorisé (200 OK)
✗ = Bloqué (403 Forbidden)

---

## 🔄 Flux Complet

```
1. Client -> POST /api/auth/login avec email/password
   ↓
2. user-service valide credentials
   ↓
3. JwtService.generateToken() crée JWT avec role en claim
   ↓
4. Client reçoit token: "eyJ..." + role: "LIVREUR"
   ↓
5. Client -> GET /api/livraisons/1 + Authorization: Bearer eyJ...
   ↓
6. livraison-service reçoit requête
   ↓
7. JwtAuthenticationFilter s'exécute:
   a) Extrait token de header
   b) JwtService.extractAllClaims() parse JWT
   c) JwtService.extractRole() récupère "LIVREUR"
   d) UsernamePasswordAuthenticationToken créé
   e) SecurityContext.setAuthentication() appelé
   ↓
8. @PreAuthorize("hasAnyRole('LIVREUR', 'PHARMACIST', 'ADMIN')") évalue
   - User role = LIVREUR
   - Autorisé = LIVREUR ∈ [LIVREUR, PHARMACIST, ADMIN]
   - ✓ ALLOWED
   ↓
9. Méthode exécutée → 200 OK
```

---

## 📝 Fichiers Modifiés

| Fichier | Modification |
|---------|--------------|
| `LivraisonController.java` | @PreAuthorize sur tous endpoints |
| `ItineraireController.java` | @PreAuthorize + permitAll pour pharmacie |
| `SecurityConfig.java` | JwtAuthenticationFilter + method security |
| `JwtService.java` | extractRole() + extractAllClaims() |
| `JwtAuthenticationFilter.java` | Parse JWT + set authentication |
| `application.properties` | jwt.secret + jwt.expiration |
| `pom.xml` | Spring Security + JJWT dépendances |

---

## ✅ Checklist de Vérification

- [ ] user-service compile sans erreur: `mvn clean compile`
- [ ] livraison-service compile sans erreur: `mvn clean compile`
- [ ] jwt.secret identique sur user-service ET livraison-service
- [ ] JwtAuthenticationFilter ajouté au filtre chain
- [ ] @EnableMethodSecurity(prePostEnabled = true) présent
- [ ] @PreAuthorize sur tous les endpoints sensibles
- [ ] Endpoint /api/itineraires/pharmacie configuré comme public
- [ ] Tests Postman: Login USER → Token → GET /livraisons → 403

---

## 🚀 Prochaines Étapes

1. **Tester avec Postman Collection:** Pharmacy_Auth_Testing.postman_collection.json
2. **Vérifier chaque role:** USER, LIVREUR, PHARMACIST, ADMIN
3. **Valider les codes d'erreur:** 200, 401, 403
4. **Monitorer les logs:** Voir authentifications réussies/échouées
5. **Documenter les APIs:** Swagger/OpenAPI avec @PreAuthorize

---

**Dernière mise à jour:** 15 Décembre 2024
**Statut:** ✅ Implémentation complète
