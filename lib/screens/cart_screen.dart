import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';

class CartScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);

    // Loading spinner
    if (cartProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text("Cart")),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final cartItems = cartProvider.items;

    return Scaffold(
      appBar: AppBar(
        title: Text("Cart (${cartProvider.totalItems})"),
        actions: [
          if (cartItems.isNotEmpty)
            IconButton(
              icon: Icon(Icons.delete_forever),
              onPressed: () async {
                await cartProvider.clearCart();
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text("Cart cleared")));
              },
            ),
        ],
      ),
      body: cartItems.isEmpty
          ? Center(child: Text("Your cart is empty"))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cartItems.length,
                    itemBuilder: (_, index) {
                      final product = cartItems.keys.elementAt(index);
                      final quantity = cartItems[product]!;

                      return ListTile(
                        leading: Image.network(
                          product.image,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        ),
                        title: Text(product.title),
                        subtitle: Text(
                          "\$${product.price} x $quantity = \$${(product.price * quantity).toStringAsFixed(2)}",
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.remove_circle_outline),
                              onPressed: () async {
                                await cartProvider.decreaseQuantity(product);
                              },
                            ),
                            Text("$quantity"),
                            IconButton(
                              icon: Icon(Icons.add_circle_outline),
                              onPressed: () async {
                                await cartProvider.addToCart(product);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total:",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "\$${cartProvider.totalPrice.toStringAsFixed(2)}",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      child: Text("Buy All"),
                      onPressed: () async {
                        await cartProvider.clearCart();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Buy successful")),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
