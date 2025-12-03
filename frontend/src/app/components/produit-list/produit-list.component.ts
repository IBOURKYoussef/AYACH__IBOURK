import { Component, OnInit } from "@angular/core";
import { Produit } from "../../models/produit.model";
import { ProduitService } from "../../services/produit.service";
import { CartService } from "../../services/cart.service";
import { AuthService } from "../../services/auth.service";

@Component({
  selector: "app-produit-list",
  templateUrl: "./produit-list.component.html",
  styleUrls: ["./produit-list.component.css"],
})
export class ProduitListComponent implements OnInit {
  produits: Produit[] = [];
  filteredProduits: Produit[] = [];
  loading = false;
  addedToCart: { [key: number]: boolean } = {};
  
  // Search & Filter
  searchQuery = '';
  selectedCategory = 'all';
  categories: string[] = [];

  constructor(
    private produitService: ProduitService,
    private cartService: CartService,
    private authService: AuthService
  ) {}

  ngOnInit(): void {
    this.load();
  }

  load() {
    this.loading = true;
    this.produitService.getProduits().subscribe({
      next: (data) => {
        this.produits = data || [];
        this.filteredProduits = [...this.produits];
        this.extractCategories();
        this.loading = false;
      },
      error: (err) => {
        console.error(err);
        this.loading = false;
      },
    });
  }

  extractCategories() {
    const cats = new Set<string>();
    this.produits.forEach(p => {
      if (p.categorie) {
        cats.add(p.categorie);
      }
    });
    this.categories = Array.from(cats).sort();
  }

  onSearch() {
    this.applyFilters();
  }

  selectCategory(category: string) {
    this.selectedCategory = category;
    this.applyFilters();
  }

  applyFilters() {
    let result = [...this.produits];

    // Filter by category
    if (this.selectedCategory !== 'all') {
      result = result.filter(p => p.categorie === this.selectedCategory);
    }

    // Filter by search query
    if (this.searchQuery.trim()) {
      const query = this.searchQuery.toLowerCase().trim();
      result = result.filter(p => 
        p.nom?.toLowerCase().includes(query) ||
        p.description?.toLowerCase().includes(query) ||
        p.laboratoire?.toLowerCase().includes(query) ||
        p.categorie?.toLowerCase().includes(query)
      );
    }

    this.filteredProduits = result;
  }

  clearFilters() {
    this.searchQuery = '';
    this.selectedCategory = 'all';
    this.filteredProduits = [...this.produits];
  }

  getCategoryCount(category: string): number {
    return this.produits.filter(p => p.categorie === category).length;
  }

  addToCart(produit: Produit) {
    this.cartService.addToCart(produit, 1);
    this.addedToCart[produit.id] = true;
    
    setTimeout(() => {
      this.addedToCart[produit.id] = false;
    }, 2000);
  }

  isAdmin(): boolean {
    const user = this.authService.currentUserValue;
    return user?.role === 'ADMIN';
  }

  isLoggedIn(): boolean {
    return this.authService.currentUserValue !== null;
  }
}
