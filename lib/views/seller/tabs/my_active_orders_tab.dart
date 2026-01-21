import 'package:flutter/material.dart';
import '../../../models/models.dart';
import '../../../services/mock_service.dart';
import '../components/order_card.dart';

class MyActiveOrdersTab extends StatelessWidget {
  final String entregadorId;
  const MyActiveOrdersTab({super.key, required this.entregadorId});

  @override
  Widget build(BuildContext context) {
    final MockService service = MockService();

    return StreamBuilder<List<Order>>(
      stream: service.ordersStream,
      initialData: service.obterTodosPedidosParaAdmin(),
      builder: (context, snapshot) {
        final allOrders = snapshot.data ?? [];

        // Filtra apenas pedidos vinculados a este entregador que ainda não foram finalizados
        final myOrders = allOrders
            .where(
              (o) =>
                  (o.status == OrderStatus.waitingAdminDoc ||
                      o.status == OrderStatus.inTransit) &&
                  o.sellerId == entregadorId,
            )
            .toList();

        if (myOrders.isEmpty) {
          return const Center(
            child: Text(
              "Você não tem entregas ativas.",
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: myOrders.length,
          itemBuilder: (context, index) {
            final order = myOrders[index];

            bool canFinalize = order.status == OrderStatus.inTransit;

            return OrderCard(
              order: order,
              buttonLabel: canFinalize
                  ? "CONFIRMAR ENTREGA"
                  : "AGUARDANDO LIBERAÇÃO",
              isLocked: !canFinalize,
              onAction: canFinalize
                  ? () => service.finalizarPedido(order.id, false)
                  : () {},
            );
          },
        );
      },
    );
  }
}
