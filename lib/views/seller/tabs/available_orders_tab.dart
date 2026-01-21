import 'package:flutter/material.dart';
import '../../../models/models.dart';
import '../../../services/mock_service.dart';
import '../components/order_card.dart';

class AvailableOrdersTab extends StatelessWidget {
  final String entregadorId;
  const AvailableOrdersTab({super.key, required this.entregadorId});

  @override
  Widget build(BuildContext context) {
    final MockService service = MockService();

    return StreamBuilder<List<Order>>(
      stream: service.ordersStream,
      initialData: service
          .obterTodosPedidosParaAdmin(), // Carrega dados imediatos
      builder: (context, snapshot) {
        final allOrders = snapshot.data ?? [];
        final available = allOrders
            .where((o) => o.status == OrderStatus.waitingSeller)
            .toList();

        // LOG DE DEPURAÇÃO
        debugPrint(
          "ENTREGADOR: Disponíveis: ${available.length} | Total no Banco: ${allOrders.length}",
        );

        if (available.isEmpty) {
          return _buildEmptyState(
            "Nenhum pedido aguardando entregador.",
            allOrders.length,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: available.length,
          itemBuilder: (context, index) {
            final order = available[index];
            return OrderCard(
              order: order,
              buttonLabel: "ACEITAR ENTREGA",
              onAction: () =>
                  service.entregadorSolicitaEntrega(order.id, entregadorId),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(String text, int total) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.radar, size: 50, color: Colors.white10),
          const SizedBox(height: 10),
          Text(text, style: const TextStyle(color: Colors.grey)),
          if (total > 0)
            Text(
              "\nExistem $total pedidos com outros status.",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white10, fontSize: 10),
            ),
        ],
      ),
    );
  }
}
