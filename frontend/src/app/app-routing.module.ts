import { NgModule } from "@angular/core";
import { RouterModule, Routes } from "@angular/router";
import { HomeComponent } from "./components/home/home.component";
import { AuthComponent } from "./components/auth/auth.component";
import { ProduitListComponent } from "./components/produit-list/produit-list.component";
import { CommandeListComponent } from "./components/commande-list/commande-list.component";
import { LivraisonListComponent } from "./components/livraison-list/livraison-list.component";
import { CartComponent } from "./components/cart/cart.component";
import { CheckoutComponent } from "./components/checkout/checkout.component";
import { AdminComponent } from "./components/admin/admin.component";
import { CommandeTrackingComponent } from "./components/commande-tracking/commande-tracking.component";
import { AdminCommandesComponent } from "./components/admin-commandes/admin-commandes.component";
import { LivreurDashboardComponent } from './components/livreur-dashboard/livreur-dashboard.component';
import { LivreurMapComponent } from './components/livreur-map/livreur-map.component';
import { AuthGuard } from './guards/auth.guard'; // À créer si absent

const routes: Routes = [
  { path: "", component: HomeComponent },
  { path: "login", component: AuthComponent },
  { path: "produits", component: ProduitListComponent },
  { path: "commandes", component: CommandeListComponent },
  { path: "tracking/:id", component: CommandeTrackingComponent },
  { path: "livraisons", component: LivraisonListComponent },
  { path: "panier", component: CartComponent },
  { path: "checkout", component: CheckoutComponent },
  { path: "admin", component: AdminComponent },
  { path: "admin/commandes", component: AdminCommandesComponent },
  {
    path: 'livreur',
    component: LivreurDashboardComponent,
    canActivate: [AuthGuard]
  },
  {
    path: 'livreur/map/:id',
    component: LivreurMapComponent,
    canActivate: [AuthGuard]
  },
  { path: "**", redirectTo: "" },
];

@NgModule({
  imports: [RouterModule.forRoot(routes)],
  exports: [RouterModule],
})
export class AppRoutingModule {}
