package com.pharmacy.user.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public class LivreurRegisterRequest {

    @NotBlank(message = "Le prénom est obligatoire")
    private String prenom;

    @NotBlank(message = "Le nom est obligatoire")
    private String nom;

    @NotBlank(message = "L'email est obligatoire")
    @Email(message = "L'email doit être valide")
    private String email;

    @NotBlank(message = "Le mot de passe est obligatoire")
    @Size(min = 6, message = "Le mot de passe doit contenir au moins 6 caractères")
    private String password;

    @NotBlank(message = "Le numéro de téléphone est obligatoire")
    private String telephone;

    @NotBlank(message = "Le type de véhicule est obligatoire")
    private String vehicule;  // Type de véhicule (moto, voiture, vélo, etc.)

    @NotBlank(message = "Le numéro d'immatriculation est obligatoire")
    private String numeroImmatriculation;  // Plaque d'immatriculation

    private Double latitudeActuelle;  // Position GPS actuelle

    private Double longitudeActuelle;  // Position GPS actuelle

    public LivreurRegisterRequest() {}

    public LivreurRegisterRequest(String prenom, String nom, String email, String password,
                                   String telephone, String vehicule, String numeroImmatriculation) {
        this.prenom = prenom;
        this.nom = nom;
        this.email = email;
        this.password = password;
        this.telephone = telephone;
        this.vehicule = vehicule;
        this.numeroImmatriculation = numeroImmatriculation;
    }

    // Getters and Setters
    public String getPrenom() { return prenom; }
    public void setPrenom(String prenom) { this.prenom = prenom; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getTelephone() { return telephone; }
    public void setTelephone(String telephone) { this.telephone = telephone; }

    public String getVehicule() { return vehicule; }
    public void setVehicule(String vehicule) { this.vehicule = vehicule; }

    public String getNumeroImmatriculation() { return numeroImmatriculation; }
    public void setNumeroImmatriculation(String numeroImmatriculation) {
        this.numeroImmatriculation = numeroImmatriculation;
    }

    public Double getLatitudeActuelle() { return latitudeActuelle; }
    public void setLatitudeActuelle(Double latitudeActuelle) { this.latitudeActuelle = latitudeActuelle; }

    public Double getLongitudeActuelle() { return longitudeActuelle; }
    public void setLongitudeActuelle(Double longitudeActuelle) { this.longitudeActuelle = longitudeActuelle; }
}

