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
                  o.status.index >= 3 &&
                  o.status.index <= 6,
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

            String label = "VER DETALHES";
            bool isLocked = false;
            Color? cardColor;

            switch (order.status) {
              case OrderStatus.waitingAdminDoc:
                label = "AGUARDANDO LIBERAÇÃO";
                isLocked = true;
                break;
              case OrderStatus.inTransit:
                label = "EM ROTA (MARCAR CHEGADA)";
                isLocked = false;
                break;
              case OrderStatus.arrived:
                label = "NO LOCAL (VALIDAR CÓDIGO)";
                isLocked = false;
                cardColor = Colors.orange.withOpacity(0.05);
                break;
              case OrderStatus.waitingCustomerConfirmation:
                label = "AGUARDANDO CLIENTE";
                isLocked = true;
                cardColor = Colors.blue.withOpacity(0.05);
                break;
              default:
                break;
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
