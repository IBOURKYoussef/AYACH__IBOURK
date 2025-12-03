package com.pharmacy.user.dto;

public class AuthResponse {
    private String token;
    private String type = "Bearer";
    private Long id;
    private String email;
    private String prenom;
    private String nom;
    private String role;
    private String message;

    public AuthResponse() {}

    public static AuthResponseBuilder builder() {
        return new AuthResponseBuilder();
    }

    public String getToken() { return token; }
    public void setToken(String token) { this.token = token; }
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getPrenom() { return prenom; }
    public void setPrenom(String prenom) { this.prenom = prenom; }
    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }
    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }
    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }

    public static class AuthResponseBuilder {
        private final AuthResponse response = new AuthResponse();

        public AuthResponseBuilder token(String token) { response.token = token; return this; }
        public AuthResponseBuilder type(String type) { response.type = type; return this; }
        public AuthResponseBuilder id(Long id) { response.id = id; return this; }
        public AuthResponseBuilder email(String email) { response.email = email; return this; }
        public AuthResponseBuilder prenom(String prenom) { response.prenom = prenom; return this; }
        public AuthResponseBuilder nom(String nom) { response.nom = nom; return this; }
        public AuthResponseBuilder role(String role) { response.role = role; return this; }
        public AuthResponseBuilder message(String message) { response.message = message; return this; }
        public AuthResponse build() { return response; }
    }
}
