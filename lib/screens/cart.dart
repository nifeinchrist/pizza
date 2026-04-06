import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class CartScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  const CartScreen({super.key, required this.cartItems});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late List<Map<String, dynamic>> cart;

  @override
  void initState() {
    super.initState();
    cart = List.from(widget.cartItems);

    for (var item in cart) {
      item["qty"] ??= 1;
    }
  }

  double get totalPrice {
    return cart.fold(0, (sum, item) => sum + (item["price"] * item["qty"]));
  }

  void removeItem(int index) {
    setState(() {
      cart.removeAt(index);
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Item removed")));
  }

  void increaseQty(int index) {
    setState(() {
      cart[index]["qty"]++;
    });
  }

  void decreaseQty(int index) {
    setState(() {
      if (cart[index]["qty"] > 1) {
        cart[index]["qty"]--;
      } else {
        cart.removeAt(index);
      }
    });
  }

  Widget buildIcon(IconData icon, VoidCallback onTap, {Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: color ?? Colors.black),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Your Cart 🛒"),
        backgroundColor: Colors.red,
      ),

      body: cart.isEmpty
          ? const Center(child: Text("Your cart is empty"))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final item = cart[index];

                      return ListTile(
                        leading: Image.asset(item["image"], width: 50),
                        title: Text(item["name"]),
                        subtitle: Text("₦${item["price"].toStringAsFixed(2)}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            buildIcon(Icons.remove, () => decreaseQty(index)),

                            Text(
                              item["qty"].toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            buildIcon(Icons.add, () => increaseQty(index)),

                            buildIcon(
                              Icons.delete,
                              () => removeItem(index),
                              color: Colors.red,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        "Total: ₦${totalPrice.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          // 🔥 FIXED: GO TO PAYMENT SCREEN
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              '/payment',
                              arguments: {"cart": cart, "total": totalPrice,
                              "onConfirm": () async {
                                try {
                                  print("Order confirmed!");
                                  await FirebaseFirestore.instance.collection('orders').add({
                                    'items': cart,
                                    'totalPrice': totalPrice,
                                    'createdAt': Timestamp.now(),
                                  });

                                  // Show the notification AFTER saving to Firebase
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Order saved successfully! ✅")),
                                    );
                                    
                                    // Take the user back to the home screen
                                    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text("Failed to save order: $e")),
                                    );
                                  }
                                }
                              }
                              },
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          child: const Text("Proceed to Payment"),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
