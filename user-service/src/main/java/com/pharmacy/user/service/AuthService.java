package com.pharmacy.user.service;

import com.pharmacy.user.dto.AuthResponse;
import com.pharmacy.user.dto.LoginRequest;
import com.pharmacy.user.dto.RegisterRequest;
import com.pharmacy.user.dto.LivreurRegisterRequest;
import com.pharmacy.user.entity.Role;
import com.pharmacy.user.entity.User;
import com.pharmacy.user.entity.Livreur;
import com.pharmacy.user.repository.UserRepository;
import com.pharmacy.user.security.JwtService;
import com.pharmacy.user.service.LivreurService;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
public class AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final AuthenticationManager authenticationManager;
    private final LivreurService livreurService;

    public AuthService(UserRepository userRepository, PasswordEncoder passwordEncoder, 
                       JwtService jwtService, AuthenticationManager authenticationManager,
                       LivreurService livreurService) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
        this.authenticationManager = authenticationManager;
        this.livreurService = livreurService;
    }

    public AuthResponse register(RegisterRequest request) {
        if (userRepository.existsByEmail(request.getEmail())) {
            return AuthResponse.builder()
                    .message("Cet email est déjà utilisé")
                    .build();
        }

        // Determiner le rôle: si fourni dans la requête, sinon USER par défaut
        Role userRole = Role.USER;
        if (request.getRole() != null && !request.getRole().isEmpty()) {
            try {
                userRole = Role.valueOf(request.getRole().toUpperCase());
            } catch (IllegalArgumentException e) {
                userRole = Role.USER;
            }
        }

        User user = User.builder()
                .prenom(request.getPrenom())
                .nom(request.getNom())
                .email(request.getEmail())
                .password(passwordEncoder.encode(request.getPassword()))
                .telephone(request.getTelephone())
                .role(userRole)
                .enabled(true)
                .build();

        userRepository.save(user);

        String token = jwtService.generateToken(user);

        return AuthResponse.builder()
                .token(token)
                .type("Bearer")
                .id(user.getId())
                .email(user.getEmail())
                .prenom(user.getPrenom())
                .nom(user.getNom())
                .role(user.getRole().name())
                .message("Inscription réussie")
                .build();
    }

    public AuthResponse login(LoginRequest request) {
        try {
            authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(
                            request.getEmail(),
                            request.getPassword()
                    )
            );

            User user = userRepository.findByEmail(request.getEmail())
                    .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé"));

            String token = jwtService.generateToken(user);

            return AuthResponse.builder()
                    .token(token)
                    .type("Bearer")
                    .id(user.getId())
                    .email(user.getEmail())
                    .prenom(user.getPrenom())
                    .nom(user.getNom())
                    .role(user.getRole().name())
                    .message("Connexion réussie")
                    .build();

        } catch (Exception e) {
            return AuthResponse.builder()
                    .message("Email ou mot de passe incorrect")
                    .build();
        }
    }

    public AuthResponse registerLivreur(RegisterRequest request) {
        if (userRepository.existsByEmail(request.getEmail())) {
            return AuthResponse.builder()
                    .message("Cet email est déjà utilisé")
                    .build();
        }

        try {
            // 1. Créer l'utilisateur avec rôle LIVREUR
            User user = User.builder()
                    .prenom(request.getPrenom())
                    .nom(request.getNom())
                    .email(request.getEmail())
                    .password(passwordEncoder.encode(request.getPassword()))
                    .telephone(request.getTelephone())
                    .role(Role.LIVREUR)
                    .enabled(true)
                    .build();

            userRepository.save(user);

            // 2. Créer le profil Livreur IMPORTANT !
            LivreurRegisterRequest livreurReq = new LivreurRegisterRequest();
            livreurReq.setPrenom(request.getPrenom());
            livreurReq.setNom(request.getNom());
            livreurReq.setEmail(request.getEmail());
            livreurReq.setPassword(request.getPassword());
            livreurReq.setTelephone(request.getTelephone());
            livreurReq.setVehicule("Non spécifié"); // Valeur par défaut
            livreurReq.setNumeroImmatriculation("Non spécifié"); // Valeur par défaut

            livreurService.enregistrerLivreur(livreurReq);

            // 3. Générer le token
            String token = jwtService.generateToken(user);

            return AuthResponse.builder()
                    .token(token)
                    .type("Bearer")
                    .id(user.getId())
                    .email(user.getEmail())
                    .prenom(user.getPrenom())
                    .nom(user.getNom())
                    .role(user.getRole().name())
                    .message("Livreur créé avec succès")
                    .build();
                    
        } catch (Exception e) {
            return AuthResponse.builder()
                    .message("Erreur lors de la création du livreur: " + e.getMessage())
                    .build();
        }
    }
}
