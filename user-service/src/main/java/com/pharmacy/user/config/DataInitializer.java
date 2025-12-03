package com.pharmacy.user.config;

import com.pharmacy.user.entity.Role;
import com.pharmacy.user.entity.User;
import com.pharmacy.user.repository.UserRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

@Component
public class DataInitializer implements CommandLineRunner {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    public DataInitializer(UserRepository userRepository, PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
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
    }
}
