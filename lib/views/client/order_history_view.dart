import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/mock_service.dart';

class OrderHistoryView extends StatelessWidget {
  const OrderHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final MockService service = MockService();
    const Color primaryGold = Color(0xFFD4AF37);
    const Color surfaceDark = Color(0xFF1E1E1E);

    // REMOVIDO SCAFFOLD E APPBAR
    return StreamBuilder<List<Order>>(
      stream: service.ordersStream,
      initialData: service.obterMeusPedidos(),
      builder: (context, snapshot) {
        final allOrders = snapshot.data ?? [];
        final myOrders = allOrders
            .where((o) => o.userId == service.usuarioLogadoId)
            .toList();

        if (myOrders.isEmpty) {
          return const Center(
            child: Text(
              "Você ainda não realizou pedidos.",
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        final orders = myOrders.reversed.toList();

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            bool isOrderActive =
                order.status != OrderStatus.delivered &&
                order.status != OrderStatus.rejected;

            if (index == 0 && isOrderActive) {
              return _buildFeaturedOrderCard(
                context,
                order,
                service,
                primaryGold,
                surfaceDark,
              );
            }

            return _buildOrderCard(
              context,
              order,
              service,
              primaryGold,
              surfaceDark,
            );
          },
        );
      },
    );
  }

  Widget _buildFeaturedOrderCard(
    BuildContext context,
    Order order,
    MockService service,
    Color gold,
    Color surface,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold, width: 2),
        boxShadow: [
          BoxShadow(
            color: gold.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            decoration: BoxDecoration(
              color: gold,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(17),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bolt, size: 16, color: Colors.black),
                SizedBox(width: 8),
                Text(
                  "PEDIDO EM ANDAMENTO",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "ID: #${order.id.split('-').last}",
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    _buildStatusChip(order.status, gold),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  order.product.disguisedName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildStatusDescription(order, isFeatured: true),
                const Divider(color: Colors.white10, height: 32),
                if (order.status == OrderStatus.inTransit &&
                    !order.userConfirmed)
                  _buildConfirmButton(service, order, gold),
                if (order.userConfirmed && !order.sellerConfirmed)
                  const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFFD4AF37),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(
    BuildContext context,
    Order order,
    MockService service,
    Color gold,
    Color surface,
  ) {
    return Card(
      color: surface,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: Colors.white.withOpacity(0.05)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          order.product.disguisedName,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(
            "Finalizado em ${order.createdAt.day}/${order.createdAt.month}",
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ),
        trailing: _buildStatusChip(order.status, gold),
      ),
    );
  }

  Widget _buildConfirmButton(MockService service, Order order, Color gold) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () => service.finalizarPedido(order.id, true),
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          "CONFIRMAR RECEBIMENTO",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildStatusChip(OrderStatus status, Color gold) {
    Color color = gold;
    String label = "";
    switch (status) {
      case OrderStatus.pendingPix:
        label = "PIX PENDENTE";
        color = Colors.orange;
        break;
      case OrderStatus.waitingAdmin:
        label = "ANÁLISE";
        color = Colors.blue;
        break;
      case OrderStatus.waitingSeller:
        label = "APROVADO";
        color = Colors.green;
        break;
      case OrderStatus.waitingAdminDoc:
        label = "REPASSE";
        color = Colors.purple;
        break;
      case OrderStatus.inTransit:
        label = "A CAMINHO";
        color = Colors.cyan;
        break;
      case OrderStatus.delivered:
        label = "ENTREGUE";
        color = Colors.grey;
        break;
      case OrderStatus.rejected:
        label = "NEGADO";
        color = Colors.red;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStatusDescription(Order order, {bool isFeatured = false}) {
    String desc = "";
    IconData icon = Icons.info_outline;
    switch (order.status) {
      case OrderStatus.waitingAdmin:
        desc = "Aguardando Admin validar pagamento.";
        icon = Icons.timer;
        break;
      case OrderStatus.waitingSeller:
        desc = "Buscando entregador disponível...";
        icon = Icons.moped;
        break;
      case OrderStatus.waitingAdminDoc:
        desc = "Entregador aceitou! Liberando saída.";
        icon = Icons.vpn_key;
        break;
      case OrderStatus.inTransit:
        desc = "O produto está em rota de entrega.";
        icon = Icons.map;
        break;
      case OrderStatus.delivered:
        desc = "Pedido concluído.";
        icon = Icons.check;
        break;
      default:
        desc = "Verificando status...";
    }
    return Row(
      children: [
        Icon(
          icon,
          color: isFeatured ? const Color(0xFFD4AF37) : Colors.white54,
          size: 18,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            desc,
            style: TextStyle(
              color: isFeatured ? Colors.white : Colors.white54,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}
