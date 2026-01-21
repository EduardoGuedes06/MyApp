import 'package:flutter/material.dart';
import '../../../services/mock_service.dart';
import '../../../models/models.dart';

class ReportsTab extends StatelessWidget {
  const ReportsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final MockService service = MockService();
    const Color primaryGold = Color(0xFFD4AF37);

    return StreamBuilder<List<Order>>(
      stream: service.ordersStream,
      builder: (context, snapshot) {
        final orders = snapshot.data ?? [];
        if (orders.isEmpty)
          return const Center(
            child: Text(
              "Nenhum registro encontrado.",
              style: TextStyle(color: Colors.grey),
            ),
          );

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final o = orders[index];
            return Card(
              color: const Color(0xFF1E1E1E),
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(
                  o.items
                      .map((i) => "${i.quantity}x ${i.product.realName}")
                      .join(", "),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  "Status: ${o.status.name.toUpperCase()} | ${o.createdAt.day}/${o.createdAt.month}",
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
                trailing: Text(
                  "R\$ ${o.totalAmount.toStringAsFixed(2)}",
                  style: const TextStyle(
                    color: primaryGold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
