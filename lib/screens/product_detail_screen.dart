import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../models/review.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  ProductDetailScreen({required this.product});

  @override
  _ProductDetailScreenState createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _commentController = TextEditingController();
  int _rating = 5;

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final favProvider = Provider.of<FavoritesProvider>(context, listen: false);
    final isFav = Provider.of<FavoritesProvider>(
      context,
    ).isFavorite(widget.product);
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && cartProvider.userId != user.uid) {
      cartProvider.userId = user.uid;
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.product.title)),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ==== Үндсэн мэдээлэл ====
            Image.network(widget.product.image, height: 250, fit: BoxFit.cover),
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                widget.product.description,
                style: TextStyle(fontSize: 16),
              ),
            ),
            SizedBox(height: 10),
            Text(
              "\$${widget.product.price}",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            SizedBox(height: 20),

            // ==== Cart болон Favorites ====
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: Icon(Icons.shopping_cart),
                  onPressed: () async {
                    if (user == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Please login to add to cart")),
                      );
                      return;
                    }
                    await cartProvider.addToCart(widget.product);
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text("Added to Cart")));
                  },
                ),
                IconButton(
                  icon: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.red : null,
                  ),
                  onPressed: () {
                    favProvider.toggleFavorite(widget.product);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isFav
                              ? "Removed from Favorites"
                              : "Added to Favorites",
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),

            Divider(),

            // ==== Reviews хэсэг ====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Reviews",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),

                  // StreamBuilder ашиглан review-г live харуулах
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('products')
                        .doc(widget.product.id.toString())
                        .collection('reviews')
                        .orderBy('timestamp', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return CircularProgressIndicator();
                      final reviews = snapshot.data!.docs
                          .map(
                            (doc) => Review.fromJson(
                              doc.id,
                              doc.data() as Map<String, dynamic>,
                            ),
                          )
                          .toList();

                      return Column(
                        children: reviews.map((review) {
                          return ListTile(
                            title: Text(review.username),
                            subtitle: Text(review.comment),
                            trailing: Text("${review.rating}/5"),
                          );
                        }).toList(),
                      );
                    },
                  ),

                  SizedBox(height: 20),

                  // Login хийсэн бол comment бичих хэсэг
                  if (user != null)
                    Column(
                      children: [
                        TextField(
                          controller: _commentController,
                          decoration: InputDecoration(
                            labelText: "Write a comment",
                          ),
                        ),
                        SizedBox(height: 5),
                        Row(
                          children: [
                            Text("Rating:"),
                            DropdownButton<int>(
                              value: _rating,
                              items: [1, 2, 3, 4, 5]
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text("$e"),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                setState(() {
                                  _rating = value!;
                                });
                              },
                            ),
                            Spacer(),
                            ElevatedButton(
                              child: Text("Submit"),
                              onPressed: () async {
                                if (_commentController.text.isEmpty) return;
                                final review = Review(
                                  id: '',
                                  userId: user.uid,
                                  username: user.email ?? 'User',
                                  comment: _commentController.text,
                                  rating: _rating,
                                );
                                await FirebaseFirestore.instance
                                    .collection('products')
                                    .doc(widget.product.id.toString())
                                    .collection('reviews')
                                    .add({
                                      ...review.toJson(),
                                      'timestamp': FieldValue.serverTimestamp(),
                                    });
                                _commentController.clear();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
