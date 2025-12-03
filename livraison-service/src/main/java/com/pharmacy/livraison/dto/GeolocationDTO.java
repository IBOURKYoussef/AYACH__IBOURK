package com.pharmacy.livraison.dto;

import lombok.Data;
import com.fasterxml.jackson.annotation.JsonProperty;

@Data
public class GeolocationDTO {

    @JsonProperty("lat")
    private String latitude;

    @JsonProperty("lon")
    private String longitude;

    @JsonProperty("display_name")
    private String displayName;

    private AddressDetails address;

    @Data
    public static class AddressDetails {
        private String city;
        private String town;
        private String village;
        private String postcode;
        private String country;

        public String getCity() {
            if (city != null) return city;
            if (town != null) return town;
            return village;
        }
    }
}
