import { Component, OnInit } from "@angular/core";
import { Livraison } from "../../models/livraison.model";
import { LivraisonService } from "../../services/livraison.service";

@Component({
  selector: "app-livraison-list",
  templateUrl: "./livraison-list.component.html",
})
export class LivraisonListComponent implements OnInit {
  livraisons: Livraison[] = [];
  loading = false;

  constructor(private livraisonService: LivraisonService) {}

  ngOnInit(): void {
    this.load();
  }

  load() {
    this.loading = true;
    this.livraisonService.getAll().subscribe({
      next: (data) => {
        this.livraisons = data || [];
        this.loading = false;
      },
      error: (err) => {
        console.error(err);
        this.loading = false;
      },
    });
  }
}
