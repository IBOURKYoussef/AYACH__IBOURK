package com.pharmacy.commande.client;

public class LivreurInfo {
    private Long id;
    private Long userId;
    private String email;
    private String prenom;
    private String nom;
    private String statut;
    private Double latitudeActuelle;
    private Double longitudeActuelle;

    public LivreurInfo() {}

    // Getters / Setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getPrenom() { return prenom; }
    public void setPrenom(String prenom) { this.prenom = prenom; }
    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }
    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }
    public Double getLatitudeActuelle() { return latitudeActuelle; }
    public void setLatitudeActuelle(Double latitudeActuelle) { this.latitudeActuelle = latitudeActuelle; }
    public Double getLongitudeActuelle() { return longitudeActuelle; }
    public void setLongitudeActuelle(Double longitudeActuelle) { this.longitudeActuelle = longitudeActuelle; }
}
