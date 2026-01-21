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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 60, color: Colors.white10),
                SizedBox(height: 16),
                Text(
                  "Você ainda não realizou pedidos.",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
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
                  "ACOMPANHAMENTO ATIVO",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 1.2,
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
                // Lista todos os itens do pedido no card de destaque
                ...order.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      "${item.quantity}x ${item.product.disguisedName}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "TOTAL: R\$ ${order.totalAmount.toStringAsFixed(2)}",
                  style: TextStyle(
                    color: gold,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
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
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFFD4AF37),
                        ),
                        strokeWidth: 2,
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
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: Colors.white.withOpacity(0.05)),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        iconColor: gold,
        collapsedIconColor: Colors.grey,
        title: Text(
          "${order.items.length} itens - R\$ ${order.totalAmount.toStringAsFixed(2)}",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          "Pedido em ${order.createdAt.day}/${order.createdAt.month}",
          style: const TextStyle(color: Colors.grey, fontSize: 11),
        ),
        trailing: _buildStatusChip(order.status, gold),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              children: order.items
                  .map(
                    (item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${item.quantity}x ${item.product.disguisedName}",
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            "R\$ ${item.total.toStringAsFixed(2)}",
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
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
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: const Text(
          "CONFIRMAR RECEBIMENTO",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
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
        label = "EM ANÁLISE";
        color = Colors.blue;
        break;
      case OrderStatus.waitingSeller:
        label = "APROVADO";
        color = Colors.green;
        break;
      case OrderStatus.waitingAdminDoc:
        label = "PREPARANDO";
        color = Colors.purple;
        break;
      case OrderStatus.inTransit:
        label = "A CAMINHO";
        color = Colors.cyan;
        break;
      case OrderStatus.delivered:
        label = "CONCLUÍDO";
        color = Colors.grey;
        break;
      case OrderStatus.rejected:
        label = "NEGADO";
        color = Colors.red;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildStatusDescription(Order order, {bool isFeatured = false}) {
    String desc = "";
    IconData icon = Icons.info_outline;
    switch (order.status) {
      case OrderStatus.pendingPix:
        desc = "Aguardando o pagamento via Pix.";
        icon = Icons.pix;
        break;
      case OrderStatus.waitingAdmin:
        desc = "O administrador está validando seu pagamento.";
        icon = Icons.verified_user_outlined;
        break;
      case OrderStatus.waitingSeller:
        desc = "Buscando o melhor entregador para você.";
        icon = Icons.moped_outlined;
        break;
      case OrderStatus.waitingAdminDoc:
        desc = "Entregador aceitou! Seu pacote está sendo selado.";
        icon = Icons.inventory_2_outlined;
        break;
      case OrderStatus.inTransit:
        desc = "O produto já está na rua. Prepare-se para receber.";
        icon = Icons.local_shipping_outlined;
        break;
      case OrderStatus.delivered:
        desc = "Pedido entregue e finalizado.";
        icon = Icons.check_circle_outline;
        break;
      default:
        desc = "Processando informações do pedido...";
    }
    return Row(
      children: [
        Icon(
          icon,
          color: isFeatured ? const Color(0xFFD4AF37) : Colors.white54,
          size: 18,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            desc,
            style: TextStyle(
              color: isFeatured ? Colors.white : Colors.white54,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
