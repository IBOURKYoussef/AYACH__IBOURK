package com.pharmacy.commande.service;

import com.pharmacy.commande.entity.Commande;
import com.pharmacy.commande.entity.LigneCommande;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;
import java.text.NumberFormat;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

@Service
public class EmailService {

    @Autowired
    private JavaMailSender mailSender;

    @Value("${spring.mail.username:noreply@pharmacy.com}")
    private String fromEmail;

    @Async
    public void envoyerConfirmationCommande(Commande commande) {
        try {
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");

            helper.setFrom(fromEmail);
            helper.setTo(commande.getClientEmail());
            helper.setSubject("Confirmation de votre commande #" + commande.getNumeroCommande());
            helper.setText(construireEmailHtml(commande), true);

            mailSender.send(message);
            System.out.println("Email de confirmation envoyé à: " + commande.getClientEmail());
        } catch (MessagingException e) {
            System.err.println("Erreur lors de l'envoi de l'email: " + e.getMessage());
        }
    }

    private String construireEmailHtml(Commande commande) {
        NumberFormat currencyFormat = NumberFormat.getCurrencyInstance(Locale.FRANCE);
        DateTimeFormatter dateFormat = DateTimeFormatter.ofPattern("dd/MM/yyyy à HH:mm");

        StringBuilder lignesHtml = new StringBuilder();
        for (LigneCommande ligne : commande.getLignes()) {
            lignesHtml.append(String.format("""
                <tr>
                    <td style="padding: 12px; border-bottom: 1px solid #eee;">%s</td>
                    <td style="padding: 12px; border-bottom: 1px solid #eee; text-align: center;">%d</td>
                    <td style="padding: 12px; border-bottom: 1px solid #eee; text-align: right;">%.2f DH</td>
                    <td style="padding: 12px; border-bottom: 1px solid #eee; text-align: right;">%.2f DH</td>
                </tr>
                """,
                ligne.getProduitNom(),
                ligne.getQuantite(),
                ligne.getPrixUnitaire(),
                ligne.getSousTotal()
            ));
        }

        return String.format("""
            <!DOCTYPE html>
            <html>
            <head>
                <meta charset="UTF-8">
                <style>
                    body { font-family: 'Segoe UI', Arial, sans-serif; line-height: 1.6; color: #333; }
                    .container { max-width: 600px; margin: 0 auto; padding: 20px; }
                    .header { background: linear-gradient(135deg, #1a5744 0%%, #2d7a5f 100%%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0; }
                    .header h1 { margin: 0; font-size: 24px; }
                    .content { background: #fff; padding: 30px; border: 1px solid #e0e0e0; }
                    .order-info { background: #f8f9fa; padding: 20px; border-radius: 8px; margin: 20px 0; }
                    .order-number { font-size: 20px; color: #1a5744; font-weight: bold; }
                    table { width: 100%%; border-collapse: collapse; margin: 20px 0; }
                    th { background: #1a5744; color: white; padding: 12px; text-align: left; }
                    .total-row { background: #f8f9fa; font-weight: bold; }
                    .footer { background: #f8f9fa; padding: 20px; text-align: center; border-radius: 0 0 10px 10px; border: 1px solid #e0e0e0; border-top: none; }
                    .btn { display: inline-block; background: #E5B433; color: #1a5744; padding: 12px 30px; text-decoration: none; border-radius: 25px; font-weight: bold; margin-top: 15px; }
                </style>
            </head>
            <body>
                <div class="container">
                    <div class="header">
                        <h1>Pharmacy</h1>
                        <p>Confirmation de commande</p>
                    </div>
                    <div class="content">
                        <p>Bonjour <strong>%s</strong>,</p>
                        <p>Nous avons bien reçu votre commande et nous vous en remercions !</p>
                        
                        <div class="order-info">
                            <p class="order-number">Commande %s</p>
                            <p>📅 Date: %s</p>
                            <p>📍 Livraison: %s</p>
                            <p>📞 Téléphone: %s</p>
                        </div>
                        
                        <h3>Détails de votre commande</h3>
                        <table>
                            <thead>
                                <tr>
                                    <th>Produit</th>
                                    <th style="text-align: center;">Qté</th>
                                    <th style="text-align: right;">Prix unit.</th>
                                    <th style="text-align: right;">Total</th>
                                </tr>
                            </thead>
                            <tbody>
                                %s
                                <tr class="total-row">
                                    <td colspan="3" style="padding: 15px; text-align: right; font-size: 18px;">Total:</td>
                                    <td style="padding: 15px; text-align: right; font-size: 18px; color: #1a5744;">%.2f DH</td>
                                </tr>
                            </tbody>
                        </table>
                        
                        <p>Vous pouvez suivre l'état de votre commande depuis votre espace client.</p>
                    </div>
                    <div class="footer">
                        <p>Merci pour votre confiance !</p>
                        <p style="color: #666; font-size: 12px;">Pharmacy - Votre santé, notre priorité</p>
                    </div>
                </div>
            </body>
            </html>
            """,
            commande.getClientNom(),
            commande.getNumeroCommande(),
            commande.getDateCommande().format(dateFormat),
            commande.getAdresseLivraison(),
            commande.getClientTelephone(),
            lignesHtml.toString(),
            commande.getMontantTotal()
        );
    }
}
