import { Component, OnInit } from '@angular/core';
import { Router } from '@angular/router';
import { CartService, CartItem } from '../../services/cart.service';
import { AuthService } from '../../services/auth.service';

@Component({
  selector: 'app-cart',
  templateUrl: './cart.component.html',
  styleUrls: ['./cart.component.css']
})
export class CartComponent implements OnInit {
  cartItems: CartItem[] = [];
  
  constructor(
    private cartService: CartService,
    private authService: AuthService,
    private router: Router
  ) {}

  ngOnInit() {
    this.cartService.cart$.subscribe(items => {
      this.cartItems = items;
    });
  }

  updateQuantity(productId: number, event: any) {
    const qty = parseInt(event.target.value);
    if (qty > 0) {
      this.cartService.updateQuantity(productId, qty);
    }
  }

  incrementQty(item: CartItem) {
    if (item.quantite < item.stock) {
      this.cartService.updateQuantity(item.id, item.quantite + 1);
    }
  }

  decrementQty(item: CartItem) {
    if (item.quantite > 1) {
      this.cartService.updateQuantity(item.id, item.quantite - 1);
    }
  }

  removeItem(productId: number) {
    this.cartService.removeFromCart(productId);
  }

  getSubtotal(item: CartItem): number {
    return item.prix * item.quantite;
  }

  getTotal(): number {
    return this.cartService.getTotal();
  }

  clearCart() {
    this.cartService.clearCart();
  }

  proceedToCheckout() {
    if (!this.authService.isLoggedIn()) {
      this.router.navigate(['/login'], { queryParams: { returnUrl: '/checkout' } });
    } else {
      this.router.navigate(['/checkout']);
    }
  }
}
