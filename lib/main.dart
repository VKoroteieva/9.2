import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/cart_service.dart';
import 'models/product.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => CartProvider(),
      child: const MyApp(),
    ),
  );
}

// Використовуємо ChangeNotifier для продуктивності
class CartProvider extends ChangeNotifier {
  final CartService _service = CartService();
  CartService get service => _service;

  void add(Product p) {
    _service.addToCart(p);
    notifyListeners();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key}); // Використання const

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ProductListScreen(),
    );
  }
}

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = [
      Product(id: '1', name: 'Product A', price: 100),
      Product(id: '2', name: 'Product B', price: 200),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Performance Shop')),
      body: ListView.builder(
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return ListTile(
            title: Text(product.name),
            trailing: IconButton(
              icon: const Icon(Icons.add_shopping_cart),
              onPressed: () {
                // Оптимізація: listen: false, щоб не перемальовувати весь список
                Provider.of<CartProvider>(context, listen: false).add(product);
              },
            ),
          );
        },
      ),
      // Використання Consumer для точкового оновлення тільки суми
      floatingActionButton: Consumer<CartProvider>(
        builder: (context, cart, child) => FloatingActionButton.extended(
          onPressed: () {},
          label: Text('Total: ${cart.service.totalPrice}'),
          icon: child, // Ця частина (іконка) не буде перемальовуватись
        ),
        child: const Icon(Icons.shopping_cart),
      ),
    );
  }
}
