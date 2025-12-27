package com.pharmacy.user.config;

import com.pharmacy.user.entity.Role;
import com.pharmacy.user.entity.User;
import com.pharmacy.user.repository.UserRepository;
import com.pharmacy.user.service.LivreurService;
import com.pharmacy.user.dto.LivreurRegisterRequest;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

@Component
public class DataInitializer implements CommandLineRunner {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final LivreurService livreurService;

    public DataInitializer(UserRepository userRepository, PasswordEncoder passwordEncoder, LivreurService livreurService) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.livreurService = livreurService;
    }

    @Override
    public void run(String... args) {
        // Create admin if not exists
        if (!userRepository.existsByEmail("admin@pharmacy.com")) {
            User admin = User.builder()
                    .prenom("Admin")
                    .nom("Pharmacy")
                    .email("admin@pharmacy.com")
                    .password(passwordEncoder.encode("admin123"))
                    .telephone("0600000000")
                    .role(Role.ADMIN)
                    .enabled(true)
                    .build();
            userRepository.save(admin);
            System.out.println("Admin cree: admin@pharmacy.com / admin123");
        }

        // Create test user if not exists
        if (!userRepository.existsByEmail("user@pharmacy.com")) {
            User user = User.builder()
                    .prenom("Client")
                    .nom("Test")
                    .email("user@pharmacy.com")
                    .password(passwordEncoder.encode("user123"))
                    .telephone("0611111111")
                    .role(Role.USER)
                    .enabled(true)
                    .build();
            userRepository.save(user);
            System.out.println("User cree: user@pharmacy.com / user123");
        }

        // Create demo livreur if not exists
        if (!userRepository.existsByEmail("demo.livreur@example.com")) {
            try {
                LivreurRegisterRequest lr = new LivreurRegisterRequest();
                lr.setPrenom("Demo");
                lr.setNom("Livreur");
                lr.setEmail("demo.livreur@example.com");
                lr.setPassword("demo1234");
                lr.setTelephone("0600000002");
                lr.setVehicule("Moto");
                lr.setNumeroImmatriculation("DEMO-01");
                livreurService.enregistrerLivreur(lr);
                System.out.println("Livreur demo cree: demo.livreur@example.com / demo1234");
            } catch (Exception e) {
                System.err.println("Erreur creation livreur demo: " + e.getMessage());
            }
        }
    }
}
