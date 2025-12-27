package com.pharmacy.user.service;

import com.pharmacy.user.dto.LivreurRegisterRequest;
import com.pharmacy.user.entity.Livreur;
import com.pharmacy.user.entity.Role;
import com.pharmacy.user.entity.User;
import com.pharmacy.user.repository.LivreurRepository;
import com.pharmacy.user.repository.UserRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
public class LivreurService {

    private static final Logger logger = LoggerFactory.getLogger(LivreurService.class);

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private LivreurRepository livreurRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Transactional
    public Livreur enregistrerLivreur(LivreurRegisterRequest request) {
        // Chercher l'utilisateur existant ou le créer
        Optional<User> existingUser = userRepository.findByEmail(request.getEmail());
        
        User user;
        if (existingUser.isPresent()) {
            user = existingUser.get();
            logger.info("Utilisateur existant trouvé avec l'ID: {}", user.getId());
        } else {
            // Créer un nouvel utilisateur si absent
            if (userRepository.existsByEmail(request.getEmail())) {
                throw new RuntimeException("Cet email est déjà utilisé");
            }

            user = User.builder()
                    .prenom(request.getPrenom())
                    .nom(request.getNom())
                    .email(request.getEmail())
                    .password(passwordEncoder.encode(request.getPassword()))
                    .telephone(request.getTelephone())
                    .role(Role.LIVREUR)
                    .enabled(true)
                    .build();

            user = userRepository.save(user);
            logger.info("Utilisateur livreur créé avec l'ID: {}", user.getId());
        }

        // Créer le profil livreur
        Livreur livreur = new Livreur();
        livreur.setUserId(user.getId());
        livreur.setVehicule(request.getVehicule() != null ? request.getVehicule() : "Non spécifié");
        livreur.setNumeroImmatriculation(request.getNumeroImmatriculation() != null ? 
            request.getNumeroImmatriculation() : "Non spécifié");
        livreur.setLatitudeActuelle(request.getLatitudeActuelle());
        livreur.setLongitudeActuelle(request.getLongitudeActuelle());
        livreur.setStatut(Livreur.StatutLivreur.DISPONIBLE);
        livreur.setDerniereConnexion(LocalDateTime.now());

        Livreur savedLivreur = livreurRepository.save(livreur);
        logger.info("Profil livreur créé avec l'ID: {}", savedLivreur.getId());

        return savedLivreur;
    }

    public Livreur getLivreurByUserId(Long userId) {
        return livreurRepository.findByUserId(userId)
                .orElseThrow(() -> new RuntimeException("Livreur non trouvé pour l'utilisateur: " + userId));
    }

    @Transactional
    public Livreur updatePositionGPS(Long livreurId, Double latitude, Double longitude) {
        Livreur livreur = livreurRepository.findById(livreurId)
                .orElseThrow(() -> new RuntimeException("Livreur non trouvé"));

        livreur.setLatitudeActuelle(latitude);
        livreur.setLongitudeActuelle(longitude);
        livreur.setDerniereConnexion(LocalDateTime.now());

        return livreurRepository.save(livreur);
    }

    @Transactional
    public Livreur updateStatut(Long livreurId, Livreur.StatutLivreur statut) {
        Livreur livreur = livreurRepository.findById(livreurId)
                .orElseThrow(() -> new RuntimeException("Livreur non trouvé"));

        livreur.setStatut(statut);
        livreur.setDerniereConnexion(LocalDateTime.now());

        return livreurRepository.save(livreur);
    }

    public boolean isLivreur(Long userId) {
        return livreurRepository.existsByUserId(userId);
    }

    public List<Livreur> findByStatut(Livreur.StatutLivreur statutLivreur) {
        return livreurRepository.findByStatut(statutLivreur);
    }

    @PreAuthorize("hasRole('PHARMACIST') or hasRole('ADMIN')")
    @GetMapping("/api/livreurs/available")
    public List<Livreur> getAvailableLivreurs() {
        return livreurRepository.findByStatut(Livreur.StatutLivreur.DISPONIBLE);
    }
}

