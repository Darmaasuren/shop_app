// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import '../models/product.dart';

// class FirestoreService {
//   final _db = FirebaseFirestore.instance;
//   final _user = FirebaseAuth.instance.currentUser!;

//   void addToCart(Product p) {
//     _db
//         .collection('users')
//         .doc(_user.uid)
//         .collection('cart')
//         .doc(p.id.toString())
//         .set({'title': p.title, 'price': p.price, 'quantity': 1});
//   }

//   void addFavorite(Product p) {
//     _db
//         .collection('users')
//         .doc(_user.uid)
//         .collection('favorites')
//         .doc(p.id.toString())
//         .set({'title': p.title, 'image': p.image});
//   }

//   void addComment(Product p, String text) {
//     _db.collection('products').doc(p.id.toString()).collection('comments').add({
//       'email': _user.email,
//       'text': text,
//       'createdAt': Timestamp.now(),
//     });
//   }
// }
