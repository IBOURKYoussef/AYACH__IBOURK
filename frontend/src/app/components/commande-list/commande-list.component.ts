import { Component, OnInit } from "@angular/core";
import { Commande } from "../../models/commande.model";
import { CommandeService } from "../../services/commande.service";
import { AuthService } from "../../services/auth.service";

@Component({
  selector: "app-commande-list",
  templateUrl: "./commande-list.component.html",
  styleUrls: ["./commande-list.component.css"],
})
export class CommandeListComponent implements OnInit {
  commandes: Commande[] = [];
  loading = false;

  constructor(
    private commandeService: CommandeService,
    private authService: AuthService
  ) {}

  ngOnInit(): void {
    this.load();
  }

  load() {
    this.loading = true;
    const currentUser = this.authService.getCurrentUser();
    
    if (currentUser && currentUser.email) {
      // Charger uniquement les commandes de l'utilisateur connecté
      this.commandeService.getByClientEmail(currentUser.email).subscribe({
        next: (data) => {
          this.commandes = data || [];
          this.loading = false;
        },
        error: (err) => {
          console.error(err);
          this.commandes = [];
          this.loading = false;
        },
      });
    } else {
      // Pas d'utilisateur connecté
      this.commandes = [];
      this.loading = false;
    }
  }

  getStatusLabel(statut: string): string {
    const labels: { [key: string]: string } = {
      'EN_ATTENTE': 'En attente',
      'CONFIRMEE': 'Confirmée',
      'EN_PREPARATION': 'En préparation',
      'EXPEDIEE': 'Expédiée',
      'LIVREE': 'Livrée',
      'ANNULEE': 'Annulée'
    };
    return labels[statut] || statut;
  }
}
