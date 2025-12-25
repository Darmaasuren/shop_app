import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/providers/favorite_provider.dart';
import '../providers/favorite_provider.dart';
import 'product_detail_screen.dart';

class FavoriteScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final favProvider = Provider.of<FavoritesProvider>(context);
    final favs = favProvider.favorites;

    if (favs.isEmpty) return Center(child: Text("No favorites yet"));

    return ListView.builder(
      itemCount: favs.length,
      itemBuilder: (_, i) {
        final product = favs[i];
        return ListTile(
          leading: Image.network(
            product.image,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
          ),
          title: Text(product.title),
          trailing: IconButton(
            icon: Icon(Icons.remove_circle),
            onPressed: () {
              favProvider.toggleFavorite(product);
            },
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(product: product),
              ),
            );
          },
        );
      },
    );
  }
}
