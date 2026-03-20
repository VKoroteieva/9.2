import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/models/product.dart';
import 'package:flutter_application_1/models/cart_item.dart';
import 'package:flutter_application_1/services/cart_service.dart';

void main() {
  group('CartService Coverage Tests', () {
    late CartService cartService;
    late Product pizza;
    late Product soda;

    setUp(() {
      cartService = CartService();
      pizza = Product(id: 'p1', name: 'Pizza', price: 250.0);
      soda = Product(id: 'p2', name: 'Soda', price: 50.0);
    });

    test('Initial cart should be empty', () {
      expect(cartService.items.isEmpty, true);
    });

    test('Add product: should create a new CartItem', () {
      cartService.addToCart(pizza);
      expect(cartService.items.length, 1);
      expect(cartService.items[0].product.name, 'Pizza');
      expect(cartService.items[0].quantity, 1);
    });

    test(
        'Add same product: should increase quantity instead of adding new item',
        () {
      cartService.addToCart(pizza);
      cartService.addToCart(pizza);
      expect(cartService.items.length, 1);
      expect(cartService.items[0].quantity, 2);
    });

    test('Total Price: should calculate sum correctly', () {
      cartService.addToCart(pizza); // 250
      cartService.addToCart(soda); // 50
      cartService.addToCart(pizza); // +250
      // 250 + 50 + 250 = 550
      expect(cartService.totalPrice, 550.0);
    });

    test('Remove product: should remove item from list by ID', () {
      cartService.addToCart(pizza);
      cartService.addToCart(soda);
      cartService.removeFromCart('p1');
      expect(cartService.items.length, 1);
      expect(cartService.items[0].product.id, 'p2');
    });

    test('Clear cart: should remove all items', () {
      cartService.addToCart(pizza);
      cartService.addToCart(soda);
      cartService.clearCart();
      expect(cartService.items.isEmpty, true);
    });

    test('CartItem model check', () {
      final item = CartItem(product: soda, quantity: 5);
      expect(item.quantity, 5);
      expect(item.product.name, 'Soda');
    });
  });
}
