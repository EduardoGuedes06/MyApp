import 'package:flutter/material.dart';
import '../../../models/models.dart';
import '../../../services/mock_service.dart';
import '../components/order_card.dart';

class MyActiveOrdersTab extends StatelessWidget {
  final String entregadorId;
  final Function(Order) onPedidoSelecionado;

  const MyActiveOrdersTab({
    super.key,
    required this.entregadorId,
    required this.onPedidoSelecionado,
  });

  @override
  Widget build(BuildContext context) {
    final MockService service = MockService();

    return StreamBuilder<List<Order>>(
      stream: service.ordersStream,
      initialData: service.obterTodosPedidosParaAdmin(),
      builder: (context, snapshot) {
        final allOrders = snapshot.data ?? [];

        final myOrders = allOrders
            .where(
              (o) =>
                  o.sellerId == entregadorId &&
                  o.userConfirmed == false &&
                  (o.status == OrderStatus.waitingAdminDoc ||
                      o.status == OrderStatus.inTransit ||
                      o.status == OrderStatus.delivered),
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

            String label = "AGUARDANDO LIBERAÇÃO";
            bool isLocked = true;
            Color? cardColor;

            if (order.status == OrderStatus.delivered) {
              label = "AGUARDANDO CLIENTE";
              isLocked = true;
              cardColor = Colors.blue.withOpacity(0.05);
            } else if (order.status == OrderStatus.inTransit) {
              label = "CONFIRMAR ENTREGA";
              isLocked = false;
            }

            return GestureDetector(
              onTap: () => onPedidoSelecionado(order),
              child: OrderCard(
                order: order,
                buttonLabel: label,
                isLocked: isLocked,
                onAction: () => onPedidoSelecionado(order),
              ),
            );
          },
        );
      },
    );
  }
}
