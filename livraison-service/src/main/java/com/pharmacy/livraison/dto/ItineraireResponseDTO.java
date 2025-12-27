package com.pharmacy.livraison.dto;

import com.pharmacy.livraison.entity.Livraison;

public class ItineraireResponseDTO {

    private Livraison livraison;

    private Double pharmacieLatitude;
    private Double pharmacieLongitude;
    private String pharmacieAdresse;

    private Double clientLatitude;
    private Double clientLongitude;
    private String clientAdresse;

    private Double distance;  // Distance en km
    private Double dureeEstimee;  // Durée estimée en minutes (distance / vitesse moyenne)

    private String livreurNom;
    private Double livreurLatitude;
    private Double livreurLongitude;

    public ItineraireResponseDTO() {}

    public ItineraireResponseDTO(Livraison livraison,
                        Double pharmacieLatitude, Double pharmacieLongitude, String pharmacieAdresse,
                        Double distance, String livreurNom,
                        Double livreurLatitude, Double livreurLongitude) {
        this.livraison = livraison;
        this.pharmacieLatitude = pharmacieLatitude;
        this.pharmacieLongitude = pharmacieLongitude;
        this.pharmacieAdresse = pharmacieAdresse;
        this.clientLatitude = livraison.getLatitude();
        this.clientLongitude = livraison.getLongitude();
        this.clientAdresse = livraison.getAdresse();
        this.distance = distance;
        this.dureeEstimee = distance != null ? (distance / 40.0) * 60 : null;  // Vitesse moyenne: 40 km/h
        this.livreurNom = livreurNom;
        this.livreurLatitude = livreurLatitude;
        this.livreurLongitude = livreurLongitude;
    }

    // Getters and Setters
    public Livraison getLivraison() { return livraison; }
    public void setLivraison(Livraison livraison) { this.livraison = livraison; }

    public Double getPharmacieLatitude() { return pharmacieLatitude; }
    public void setPharmacieLatitude(Double pharmacieLatitude) { this.pharmacieLatitude = pharmacieLatitude; }

    public Double getPharmacieLongitude() { return pharmacieLongitude; }
    public void setPharmacieLongitude(Double pharmacieLongitude) { this.pharmacieLongitude = pharmacieLongitude; }

    public String getPharmacieAdresse() { return pharmacieAdresse; }
    public void setPharmacieAdresse(String pharmacieAdresse) { this.pharmacieAdresse = pharmacieAdresse; }

    public Double getClientLatitude() { return clientLatitude; }
    public void setClientLatitude(Double clientLatitude) { this.clientLatitude = clientLatitude; }

    public Double getClientLongitude() { return clientLongitude; }
    public void setClientLongitude(Double clientLongitude) { this.clientLongitude = clientLongitude; }

    public String getClientAdresse() { return clientAdresse; }
    public void setClientAdresse(String clientAdresse) { this.clientAdresse = clientAdresse; }

    public Double getDistance() { return distance; }
    public void setDistance(Double distance) { this.distance = distance; }

    public Double getDureeEstimee() { return dureeEstimee; }
    public void setDureeEstimee(Double dureeEstimee) { this.dureeEstimee = dureeEstimee; }

    public String getLivreurNom() { return livreurNom; }
    public void setLivreurNom(String livreurNom) { this.livreurNom = livreurNom; }

    public Double getLivreurLatitude() { return livreurLatitude; }
    public void setLivreurLatitude(Double livreurLatitude) { this.livreurLatitude = livreurLatitude; }

    public Double getLivreurLongitude() { return livreurLongitude; }
    public void setLivreurLongitude(Double livreurLongitude) { this.livreurLongitude = livreurLongitude; }
}

