# FLOW D'AUTHENTIFICATION - Diagrammes Visuels

## 1️⃣ FLUX D'AUTHENTIFICATION - USER LOGIN

```
┌─────────────────────────────────────────────────────────────────┐
│                     USER LOGIN FLOW                              │
└─────────────────────────────────────────────────────────────────┘

┌─────────┐                                                 ┌──────────┐
│ CLIENT  │                                                 │  SERVER  │
│(Postman)│                                                 │(8084)    │
└────┬────┘                                                 └────┬─────┘
     │                                                            │
     │  1. POST /api/auth/register                                │
     │     {email, password, prenom, nom, telephone}             │
     │───────────────────────────────────────────────────→       │
     │                                                            │ Creer User
     │                                                            │ Hasher pwd
     │                                                            │ Assigner role
     │                                                            │ Generer JWT
     │  2. Response 201 Created                                   │
     │     {                                                      │
     │      "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...", │
     │      "id": 1,                                              │
     │      "email": "user@example.com",                          │
     │      "role": "USER"                                        │
     │     }                                                      │
     │←──────────────────────────────────────────────────         │
     │                                                            │
     ├─ Copier le token                                           │
     │                                                            │
     │  3. GET /api/livraisons/commande/1                         │
     │     Header: Authorization: Bearer <TOKEN>                  │
     │───────────────────────────────────────────────────→       │
     │                                                            │ Verifier JWT
     │                                                            │ Extraire role
     │                                                            │ Verifier access
     │  4. Response 200 OK                                        │
     │     {...livraison...}                                      │
     │←──────────────────────────────────────────────────         │
     │                                                            │
     │  5. GET /api/livreurs/available (ACCES REFUSE)             │
     │     Header: Authorization: Bearer <TOKEN>                  │
     │───────────────────────────────────────────────────→       │
     │                                                            │ Role USER ≠ PHARMACIST
     │                                                            │ Acces refuse
     │  6. Response 403 Forbidden                                 │
     │     {error: "Access Denied"}                               │
     │←──────────────────────────────────────────────────         │
```

---

## 2️⃣ ARCHITECTURE DE SECURITE - 2 LAYERS

```
┌──────────────────────────────────────────────────────────────────┐
│                   REQUEST ENTRANT                                 │
│        GET /api/commandes (Header: Bearer TOKEN)                  │
└────────────────────────┬─────────────────────────────────────────┘
                         │
                         ↓
        ┌────────────────────────────────────┐
        │   LAYER 1: SecurityFilterChain      │ (user-service)
        │   ├─ Verifier le token JWT         │
        │   ├─ Extraire le role              │
        │   ├─ Verifier URL permissions      │
        │   │   .requestMatchers("/api/commandes")
        │   │   .hasAnyRole("PHARMACIST", "ADMIN")
        │   └─ Role USER ? → 403 Forbidden   │
        └────────────────────────────────────┘
                         │
                    ✓ AUTORISE
                    (Role OK)
                         │
                         ↓
        ┌────────────────────────────────────┐
        │   LAYER 2: @PreAuthorize           │ (Controller)
        │   @PreAuthorize("hasAnyRole(...)")│
        │   public List<Commande> getAll()  │
        │   ├─ Double-verifier le role      │
        │   └─ Validation au niveau methode │
        └────────────────────────────────────┘
                         │
                    ✓ AUTORISE
                         │
                         ↓
        ┌────────────────────────────────────┐
        │   LAYER 3: Business Logic          │
        │   ├─ Repository query              │
        │   ├─ Database                      │
        │   └─ Return data                   │
        └────────────────────────────────────┘
                         │
                         ↓
                ┌─────────────────┐
                │   200 OK        │
                │  [commandes]    │
                └─────────────────┘
```

---

## 3️⃣ ROLES ET PERMISSIONS - TABLEAU COMPLET

```
┌─────────────┬──────────────────────────────────────────────────────────┐
│    ROLE     │                    PERMISSIONS                           │
├─────────────┼──────────────────────────────────────────────────────────┤
│             │                                                          │
│   USER      │  ✓ POST /commandes        - Creer sa commande          │
│  (Client)   │  ✓ GET /commandes/{id}    - Voir sa commande          │
│             │  ✓ GET /livraisons/commande/{id} - Voir livraison      │
│             │  ✗ GET /commandes        - NE PEUT PAS voir toutes   │
│             │  ✗ GET /livreurs/available - NE PEUT PAS             │
│             │                                                          │
├─────────────┼──────────────────────────────────────────────────────────┤
│             │                                                          │
│   LIVREUR   │  ✓ PUT /livreurs/{id}/position - Mettre a jour GPS    │
│  (Coursier) │  ✓ PUT /livreurs/{id}/statut - Changer statut         │
│             │  ✓ GET /livraisons/{id}   - Voir ses livraisons       │
│             │  ✓ GET /itineraires/{id}  - Voir itineraires          │
│             │  ✗ GET /commandes        - NE PEUT PAS voir          │
│             │  ✗ POST /commandes        - NE PEUT PAS creer         │
│             │                                                          │
├─────────────┼──────────────────────────────────────────────────────────┤
│             │                                                          │
│  PHARMACIST │  ✓ GET /commandes        - Voir TOUTES les commandes  │
│  (Pharmaien)│  ✓ PUT /commandes/{id}/statut - Changer statut        │
│             │  ✓ GET /livreurs/available - Voir livreurs dispo      │
│             │  ✓ PUT /livraisons/{id}/livreur - Assigner livreur     │
│             │  ✓ POST /commandes        - Creer commande            │
│             │  ✗ POST /livreurs/register - NE PEUT PAS creer roles │
│             │  ✗ /admin/**              - NE PEUT PAS acceder       │
│             │                                                          │
├─────────────┼──────────────────────────────────────────────────────────┤
│             │                                                          │
│   ADMIN     │  ✓ TOUS les endpoints                                  │
│  (Admin)    │  ✓ Gestion utilisateurs                                │
│             │  ✓ Gestion roles                                        │
│             │  ✓ Voir les logs                                        │
│             │                                                          │
└─────────────┴──────────────────────────────────────────────────────────┘
```

---

## 4️⃣ JWT TOKEN - STRUCTURE

```
┌──────────────────────────────────────────────────────────────┐
│ Exemple de Token JWT                                         │
└──────────────────────────────────────────────────────────────┘

Header (Algo)      Payload (Data)           Signature
┌──────┐          ┌──────────┐             ┌────────┐
│HS256 │          │  sub: 1  │             │ SECRET │
│      │          │  email   │             │ KEY    │
└──────┘          │  role    │             └────────┘
                  │  exp     │
                  └──────────┘
         
         ↓          ↓                          ↓
    
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.
eyJzdWIiOiIxIiwiZW1haWwiOiJ1c2VyQGV4YW1wbGUuY29tIiwicm9sZSI6IlVTRVIiLCJleHAiOjE3MDI2NzM2MDB9.
abcdef123456...xyz


Contenu decode:
{
  "alg": "HS256",
  "typ": "JWT"
}
.
{
  "sub": "1",
  "email": "user@example.com",
  "role": "USER",
  "iat": 1702584200,
  "exp": 1702673600
}
.
[SIGNATURE]
```

---

## 5️⃣ REQUEST/RESPONSE CYCLE - DETAIL

```
CLIENT REQUEST:
┌──────────────────────────────────────────────────────────┐
│ GET /api/commandes                                        │
│ Host: localhost:8081                                      │
│ Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6...     │
│ Content-Type: application/json                            │
│                                                           │
│ (pas de body pour GET)                                    │
└──────────────────────────────────────────────────────────┘
                         │
                         ↓
SERVER PROCESSING:
┌──────────────────────────────────────────────────────────┐
│ 1. Extraire token du header Authorization                │
│    → eyJhbGciOiJIUzI1NiIsInR5cCI6...                      │
│                                                           │
│ 2. Valider la signature JWT                              │
│    → Token valide? OUI                                    │
│                                                           │
│ 3. Decoder le payload                                    │
│    → {sub: 1, role: "USER", email: "user@example.com"}  │
│                                                           │
│ 4. Verifier l'expiration                                 │
│    → Token expire? NON                                    │
│                                                           │
│ 5. Checker SecurityFilterChain                           │
│    → Endpoint /api/commandes                             │
│    → RequiredRole: PHARMACIST, ADMIN                      │
│    → UserRole: USER                                       │
│    → USER != PHARMACIST/ADMIN ? → DENY                    │
│                                                           │
│ 6. Retourner 403 Forbidden                               │
└──────────────────────────────────────────────────────────┘
                         │
                         ↓
SERVER RESPONSE:
┌──────────────────────────────────────────────────────────┐
│ HTTP/1.1 403 Forbidden                                    │
│ Content-Type: application/json                            │
│ Content-Length: 123                                       │
│                                                           │
│ {                                                        │
│   "timestamp": "2025-12-15T20:30:45.123+00:00",         │
│   "status": 403,                                         │
│   "error": "Forbidden",                                  │
│   "message": "Access Denied"                             │
│ }                                                        │
└──────────────────────────────────────────────────────────┘
```

---

## 6️⃣ STATUTS HTTP - SIGNIFICATIONS

```
┌─────┬──────────────────────────┬────────────────────────────┐
│CODE │        STATUS            │      SIGNIFICATION         │
├─────┼──────────────────────────┼────────────────────────────┤
│ 200 │ OK                       │ Requete reussie            │
│ 201 │ Created                  │ Ressource creee            │
│ 204 │ No Content               │ Modification reussie       │
│ 400 │ Bad Request              │ Donnees invalides          │
│ 401 │ Unauthorized             │ PAS d'authentification     │
│ 403 │ Forbidden                │ Role insuffisant           │
│ 404 │ Not Found                │ Ressource inexistante      │
│ 500 │ Internal Server Error    │ Erreur serveur             │
└─────┴──────────────────────────┴────────────────────────────┘

ACTIONS PAR CODE:
  ✓ 200-204  → Succes, continuer
  ✗ 401      → Reconnecter (nouveau token)
  ✗ 403      → Changer d'utilisateur (autre role)
  ✗ 404      → Verifier l'ID ou URL
  ✗ 500      → Verifier les logs serveur
```

---

## 7️⃣ TESTS POSTMAN - WORKFLOW

```
START
  │
  ├─ [1. AUTHENTIFICATION]
  │   ├─ POST /api/auth/register (USER)      → 201 + token
  │   ├─ Copier token dans variables
  │   ├─ POST /api/auth/register (LIVREUR)   → 201 + token
  │   └─ Copier token dans variables
  │
  ├─ [2. TESTS REUSSIS]
  │   ├─ POST /commandes (USER)              → 200 ✓
  │   ├─ GET /livraisons/commande/1 (USER)   → 200 ✓
  │   ├─ PUT /livreurs/1/position (LIVREUR)  → 200 ✓
  │   └─ GET /itineraires/pharmacie (PUBLIC) → 200 ✓
  │
  ├─ [3. TESTS ERREURS]
  │   ├─ GET /commandes (USER)               → 403 ✓
  │   ├─ GET /livreurs/available (USER)      → 403 ✓
  │   ├─ POST /livreurs/register (USER)      → 403 ✓
  │   └─ GET /api/livreurs (no token)        → 401 ✓
  │
  ├─ [4. VERIFICATION]
  │   ├─ Tous les 200 = succes attendu? OUI
  │   ├─ Tous les 403 = refus attendu? OUI
  │   └─ Tous les 401 = pas d'auth? OUI
  │
  └─ END → ALL TESTS PASSED ✓
```

---

## 8️⃣ SEQUENCE DIAGRAM - OAUTH/JWT SIMPLIFIE

```
CLIENT                          SERVER
  │                               │
  ├─ 1. POST /auth/register ─────→│
  │       {email, password}        │
  │                                │
  │← 2. 201 Created + Token ───────┤
  │       {token, role, id}        │
  │                                │
  │ [Stocke le token localement]   │
  │                                │
  ├─ 3. GET /commandes ──────────→│
  │   Header: Authorization        │
  │   Value: Bearer {TOKEN}        │
  │                                │
  │                          4. Valide token
  │                          5. Extrait role
  │                          6. Verifier perms
  │                          7. Execute query
  │                                │
  │← 8. 200 OK + Data ────────────┤
  │       [commandes]              │
  │                                │
  │ [Affiche les donnees]          │
  │                                │
```

---

## 9️⃣ COMPARAISON - AVANT vs APRES

```
┌─────────────────────┬──────────────────┬──────────────────┐
│      CRITERE        │      AVANT       │      APRES       │
├─────────────────────┼──────────────────┼──────────────────┤
│  Authentification   │ Aucune           │ JWT requise      │
│  Autorisation       │ Aucune           │ Par role         │
│  Token              │ N/A              │ 24h valide       │
│  Controle acces     │ Tous perm. all   │ 2 layers         │
│  Securite           │ ❌ Tres faible   │ ✅ Forte         │
│  Test               │ Manuel           │ Postman auto     │
│  Production         │ ❌ Non pret      │ ✅ Pret          │
└─────────────────────┴──────────────────┴──────────────────┘
```

---

## 🔟 SOURCES D'ERREURS FREQUENTES

```
┌──────────────────────────────────────┬─────────────────┐
│         ERREUR                       │   CAUSE         │
├──────────────────────────────────────┼─────────────────┤
│ 401 Unauthorized                     │ Token missing   │
│                                      │ Token expire    │
│                                      │ Token invalid   │
├──────────────────────────────────────┼─────────────────┤
│ 403 Forbidden                        │ Role insuffisant│
│                                      │ Permission      │
│                                      │ denied          │
├──────────────────────────────────────┼─────────────────┤
│ 500 Internal Server Error            │ Bug serveur     │
│                                      │ DB error        │
│                                      │ Config error    │
└──────────────────────────────────────┴─────────────────┘
```

---

## Conclusion

Tous ces diagrams montrent comment le systeme d'authentification fonctionne:

1. **Token JWT** = Identite et role
2. **SecurityFilterChain** = Premiere barriere (URL)
3. **@PreAuthorize** = Deuxieme barriere (methode)
4. **Roles** = Donnent acces a certains endpoints

**Resultat:** Un systeme securise et testable avec Postman! 🎉
