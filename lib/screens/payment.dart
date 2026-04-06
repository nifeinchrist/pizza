import 'package:flutter/material.dart';

class PaymentScreen extends StatelessWidget {
  final List<Map<String, dynamic>> cart;
  final double total;
  final VoidCallback onConfirm;

  const PaymentScreen({
    super.key,
    required this.cart,
    required this.total,
    required this.onConfirm,
  });

  // Safe price getter
  double getPrice(dynamic value) {
    if (value == null) return 0.0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    return double.tryParse(value.toString()) ?? 0.0;
  }

  // Safe quantity getter
  int getQty(dynamic value) {
    if (value == null) return 1;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Payment 💳"),
        backgroundColor: Colors.red,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Order Summary",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: cart.length,
                itemBuilder: (context, index) {
                  final item = cart[index];

                  // Get values safely
                  final name = item["name"]?.toString() ?? "Unknown";
                  final double price = getPrice(item["price"]);
                  final int qty = getQty(item["qty"]);

                  return ListTile(
                    title: Text(name),
                    subtitle: Text("Qty: $qty"),
                    trailing: Text("₦${(price * qty).toStringAsFixed(2)}"),
                  );
                },
              ),
            ),

            const Divider(),

            Text(
              "Total: ₦${getPrice(total).toStringAsFixed(2)}",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            const Text(
              "Pay via Bank Transfer",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            const Text("Bank: Access Bank"),
            const Text("Account Name: Your Name"),
            const Text("Account Number: 1234567890"),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  onConfirm(); // Save to Firebase

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Order saved! ✅")),
                  );
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text("I Have Paid ✅"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
