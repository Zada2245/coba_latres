// lib/views/cart/cart_page.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../controllers/api_controller.dart';
import '../../models/product_model.dart';
import '../home/detail_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<Product> _cartProducts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCartData();
  }

  // Logika: Ambil API -> Ambil ID dr SharedPrefs -> Filter Produk
  Future<void> _loadCartData() async {
    try {
      // 1. Ambil semua data produk dari API (lewat Controller)
      List<Product> allProducts = await ApiController.getProducts();

      // 2. Ambil daftar ID produk yang disimpan di Shared Preferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      List<String> savedIds = prefs.getStringList('cart') ?? [];

      // 3. Filter: Hanya ambil produk yang ID-nya ada di savedIds
      // (Ini dilakukan karena fakestoreapi tidak punya endpoint khusus cart user)
      setState(() {
        _cartProducts = allProducts
            .where((product) => savedIds.contains(product.id.toString()))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  // Fungsi Hapus Item dari Cart
  Future<void> _removeFromCart(String id) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> savedIds = prefs.getStringList('cart') ?? [];

    savedIds.remove(id); // Hapus ID dari list
    await prefs.setStringList('cart', savedIds); // Simpan lagi

    _loadCartData(); // Refresh tampilan
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Keranjang Saya")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _cartProducts.isEmpty
              ? const Center(child: Text("Keranjang masih kosong"))
              : ListView.builder(
                  // Menampilkan daftar produk [cite: 51]
                  itemCount: _cartProducts.length,
                  itemBuilder: (context, index) {
                    final product = _cartProducts[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      child: ListTile(
                        leading: Image.network(product.image, width: 50),
                        title: Text(product.title,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text("\$${product.price}",
                            style: const TextStyle(color: Colors.green)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () =>
                              _removeFromCart(product.id.toString()),
                        ),
                        onTap: () {
                          // Navigasi ke Detail saat diklik [cite: 52]
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (c) => DetailPage(product: product)),
                          ).then(
                              (_) => _loadCartData()); // Refresh saat kembali
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
