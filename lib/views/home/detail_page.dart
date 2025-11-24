// lib/views/home/detail_page.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/product_model.dart';

class DetailPage extends StatefulWidget {
  final Product product;
  const DetailPage({super.key, required this.product});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool isInCart = false;

  @override
  void initState() {
    super.initState();
    _checkCart();
  }

  void _checkCart() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> cart = prefs.getStringList('cart') ?? [];
    setState(() {
      isInCart = cart.contains(widget.product.id.toString());
    });
  }

  void _toggleCart() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> cart = prefs.getStringList('cart') ?? [];
    String id = widget.product.id.toString();

    if (isInCart) {
      cart.remove(id);
    } else {
      cart.add(id);
    }

    await prefs.setStringList('cart', cart);
    setState(() => isInCart = !isInCart);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.product.title)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Image.network(widget.product.image, height: 200),
            const SizedBox(height: 20),
            Text(
              "\$${widget.product.price}",
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text(widget.product.description),
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isInCart ? Colors.red : Colors.blue,
              ),
              onPressed: _toggleCart,
              child: Text(
                isInCart ? "Remove" : "Add to Cart",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
