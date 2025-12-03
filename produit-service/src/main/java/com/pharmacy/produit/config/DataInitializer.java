package com.pharmacy.produit.config;

import com.pharmacy.produit.entity.Produit;
import com.pharmacy.produit.repository.ProduitRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.time.LocalDate;

@Configuration
public class DataInitializer {

    @Bean
    CommandLineRunner initDatabase(ProduitRepository repository) {
        return args -> {
            repository.save(new Produit(null, "Paracétamol 500mg",
                    "Antalgique et antipyrétique", 5.50, 100,
                    "Antalgiques", "PharmaCorp",
                    LocalDate.now().plusYears(2), false,
                    "paracetamol.jpg", true));

            repository.save(new Produit(null, "Ibuprofène 400mg",
                    "Anti-inflammatoire non stéroïdien", 7.20, 80,
                    "Anti-inflammatoires", "MediLab",
                    LocalDate.now().plusYears(1), false,
                    "ibuprofene.jpg", true));

            repository.save(new Produit(null, "Amoxicilline 1g",
                    "Antibiotique à large spectre", 12.50, 50,
                    "Antibiotiques", "BioPharma",
                    LocalDate.now().plusMonths(18), true,
                    "amoxicilline.jpg", true));

            repository.save(new Produit(null, "Doliprane 1000mg",
                    "Paracétamol pour douleurs modérées", 6.80, 150,
                    "Antalgiques", "Sanofi",
                    LocalDate.now().plusYears(3), false,
                    "doliprane.jpg", true));

            repository.save(new Produit(null, "Aspirine 100mg",
                    "Antiagrégant plaquettaire", 4.50, 200,
                    "Cardiovasculaires", "Bayer",
                    LocalDate.now().plusYears(2), false,
                    "aspirine.jpg", true));

            System.out.println("✓ Base de données initialisée avec " +
                    repository.count() + " produits");
        };
    }
}

