package com.pharmacy.user.controller;

import com.pharmacy.user.dto.AuthResponse;
import com.pharmacy.user.dto.LoginRequest;
import com.pharmacy.user.dto.RegisterRequest;
import com.pharmacy.user.dto.LivreurRegisterRequest;
import com.pharmacy.user.entity.Livreur;
import com.pharmacy.user.service.AuthService;
import com.pharmacy.user.service.LivreurService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@CrossOrigin(origins = {"http://localhost:4200", "http://localhost:8080"})
public class AuthController {

    private final AuthService authService;
    private final LivreurService livreurService;

    public AuthController(AuthService authService, LivreurService livreurService) {
        this.authService = authService;
        this.livreurService = livreurService;
    }

    @PostMapping("/register")
    public ResponseEntity<AuthResponse> register(@Valid @RequestBody RegisterRequest request) {
        AuthResponse response = authService.register(request);
        if (response.getToken() == null) {
            return ResponseEntity.badRequest().body(response);
        }
        return ResponseEntity.ok(response);
    }

    @PostMapping("/register-livreur")
    public ResponseEntity<AuthResponse> registerLivreur(@Valid @RequestBody RegisterRequest request) {
        AuthResponse response = authService.registerLivreur(request);
        if (response.getToken() == null) {
            return ResponseEntity.badRequest().body(response);
        }
        return ResponseEntity.ok(response);
    }

    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(@Valid @RequestBody LoginRequest request) {
        AuthResponse response = authService.login(request);
        if (response.getToken() == null) {
            return ResponseEntity.badRequest().body(response);
        }
        return ResponseEntity.ok(response);
    }

    @GetMapping("/test")
    public ResponseEntity<String> test() {
        return ResponseEntity.ok("Auth service is running!");
    }

    @GetMapping("/create-livreur-demo")
    public ResponseEntity<?> createLivreurDemo() {
        try {
            LivreurRegisterRequest req = new LivreurRegisterRequest();
            req.setPrenom("Demo");
            req.setNom("Livreur");
            req.setEmail("demo.livreur@example.com");
            req.setPassword("demo1234");
            req.setTelephone("0600000002");
            req.setVehicule("Moto");
            req.setNumeroImmatriculation("DEMO-01");

            Livreur livreur = livreurService.enregistrerLivreur(req);
            return ResponseEntity.status(201).body(livreur);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Erreur: " + e.getMessage());
        }
    }
}
