import { Injectable } from '@angular/core';
import { BehaviorSubject } from 'rxjs';

export interface CartItem {
  id: number;
  nom: string;
  prix: number;
  quantite: number;
  image?: string;
  stock: number;
}

@Injectable({
  providedIn: 'root'
})
export class CartService {
  private items: CartItem[] = [];
  private cartSubject = new BehaviorSubject<CartItem[]>([]);
  public cart$ = this.cartSubject.asObservable();

  constructor() {
    this.loadCart();
  }

  private loadCart() {
    const stored = localStorage.getItem('cart');
    if (stored) {
      this.items = JSON.parse(stored);
      this.cartSubject.next(this.items);
    }
  }

  private saveCart() {
    localStorage.setItem('cart', JSON.stringify(this.items));
    this.cartSubject.next(this.items);
  }

  addToCart(product: any, quantite: number = 1) {
    const existing = this.items.find(item => item.id === product.id);
    
    if (existing) {
      const newQty = existing.quantite + quantite;
      if (newQty <= product.stock) {
        existing.quantite = newQty;
      }
    } else {
      this.items.push({
        id: product.id,
        nom: product.nom,
        prix: product.prix,
        quantite: quantite,
        image: product.image,
        stock: product.stock
      });
    }
    this.saveCart();
  }

  removeFromCart(productId: number) {
    this.items = this.items.filter(item => item.id !== productId);
    this.saveCart();
  }

  updateQuantity(productId: number, quantite: number) {
    const item = this.items.find(i => i.id === productId);
    if (item && quantite > 0 && quantite <= item.stock) {
      item.quantite = quantite;
      this.saveCart();
    }
  }

  getTotal(): number {
    return this.items.reduce((sum, item) => sum + (item.prix * item.quantite), 0);
  }

  getItemCount(): number {
    return this.items.reduce((count, item) => count + item.quantite, 0);
  }

  getItems(): CartItem[] {
    return [...this.items];
  }

  clearCart() {
    this.items = [];
    localStorage.removeItem('cart');
    this.cartSubject.next([]);
  }

  isInCart(productId: number): boolean {
    return this.items.some(item => item.id === productId);
  }
}
