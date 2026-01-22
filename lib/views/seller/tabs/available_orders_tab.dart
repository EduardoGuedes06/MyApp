import 'package:flutter/material.dart';
import '../../../models/models.dart';
import '../../../services/mock_service.dart';
import '../components/order_card.dart';

class AvailableOrdersTab extends StatelessWidget {
  final String entregadorId;
  final Function(Order) onPedidoAceito;

  const AvailableOrdersTab({
    super.key,
    required this.entregadorId,
    required this.onPedidoAceito,
  });

  void _confirmarAceite(
    BuildContext context,
    Order order,
    MockService service,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text(
          "ACEITAR ENTREGA?",
          style: TextStyle(
            color: Color(0xFFD4AF37),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          "Ao aceitar, você se compromete a realizar a entrega para ${order.userId}.",
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("CANCELAR", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD4AF37),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              service.entregadorSolicitaEntrega(order.id, entregadorId);
              onPedidoAceito(order);
            },
            child: const Text(
              "ACEITAR AGORA",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MockService service = MockService();

    return StreamBuilder<List<Order>>(
      stream: service.ordersStream,
      initialData: service.obterTodosPedidosParaAdmin(),
      builder: (context, snapshot) {
        final allOrders = snapshot.data ?? [];
        final available = allOrders
            .where((o) => o.status == OrderStatus.waitingSeller)
            .toList();

        if (available.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: available.length,
          itemBuilder: (context, index) {
            final order = available[index];
            return OrderCard(
              order: order,
              buttonLabel: "ACEITAR ENTREGA",
              onAction: () => _confirmarAceite(context, order, service),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.radar, size: 50, color: Colors.white10),
          SizedBox(height: 10),
          Text(
            "Nenhum pedido disponível.",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
