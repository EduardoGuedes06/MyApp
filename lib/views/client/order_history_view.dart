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
                order.status.index < OrderStatus.delivered.index;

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
    final bool passouDoPrazo = DateTime.now().isAfter(order.estimatedDelivery);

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
                      "ID: #${order.id.split('-').last.substring(0, 5)}",
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    _buildStatusChip(order.status, gold),
                  ],
                ),
                const SizedBox(height: 20),

                if (order.status != OrderStatus.waitingAdmin &&
                    order.status != OrderStatus.pendingPix)
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "CÓDIGO DE SEGURANÇA",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              order.securityCode,
                              style: TextStyle(
                                color: gold,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            "PREVISÃO",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "${order.estimatedDelivery.hour}:${order.estimatedDelivery.minute.toString().padLeft(2, '0')}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                const Divider(color: Colors.white10, height: 32),

                ...order.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      "${item.quantity}x ${item.product.disguisedName}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _buildStatusDescription(order, isFeatured: true),

                const SizedBox(height: 20),
                if (passouDoPrazo && order.status != OrderStatus.delivered)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.help_outline, size: 18),
                        label: const Text("ESTÁ DEMORANDO? PEDIR AJUDA"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (order.status.index >= 5 && order.status.index <= 6)
                  _buildConfirmButton(service, order, gold),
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
    bool mostrarBotao =
        order.status == OrderStatus.arrived ||
        order.status == OrderStatus.waitingCustomerConfirmation;

    if (!mostrarBotao) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      height: 55,
      margin: const EdgeInsets.only(top: 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Text(
            "DESLIZE PARA CONFIRMAR RECEBIMENTO",
            style: TextStyle(
              color: Colors.white30,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          Positioned(
            left: 0,
            child: Dismissible(
              key: Key("confirm_user_${order.id}"),
              direction: DismissDirection.startToEnd,
              confirmDismiss: (direction) async {
                service.finalizarPedido(order.id, true);
                return true;
              },
              child: Container(
                width: 65,
                height: 55,
                decoration: BoxDecoration(
                  color: gold,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: gold.withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.black,
                  size: 28,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(OrderStatus status, Color gold) {
    Color color = gold;
    String label = "";

    switch (status) {
      case OrderStatus.pendingPix:
        label = "AGUARDANDO PIX";
        color = Colors.orange;
        break;
      case OrderStatus.waitingAdmin:
        label = "EM ANÁLISE";
        color = Colors.blue;
        break;
      case OrderStatus.waitingSeller:
        label = "PREPARANDO";
        color = Colors.green;
        break;
      case OrderStatus.waitingAdminDoc:
        label = "COLETA CENTRAL";
        color = Colors.purple;
        break;
      case OrderStatus.inTransit:
        label = "EM ROTA";
        color = Colors.cyan;
        break;
      case OrderStatus.arrived:
        label = "NA SUA PORTA";
        color = Colors.limeAccent;
        break;
      case OrderStatus.waitingCustomerConfirmation:
        label = "AGUARDANDO VOCÊ";
        color = gold;
        break;
      case OrderStatus.delivered:
        label = "CONCLUÍDO";
        color = Colors.grey;
        break;
      case OrderStatus.rejected:
        label = "CANCELADO";
        color = Colors.red;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 8,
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
        desc = "Pagamento recebido. Estamos validando seu pedido.";
        icon = Icons.timer_outlined;
        break;
      case OrderStatus.waitingSeller:
        desc = "Seu pedido está na fila de preparação.";
        icon = Icons.inventory_2_outlined;
        break;
      case OrderStatus.waitingAdminDoc:
        desc = "O entregador está coletando o pacote na nossa central.";
        icon = Icons.hail_outlined;
        break;
      case OrderStatus.inTransit:
        desc = "O entregador está a caminho do seu endereço.";
        icon = Icons.moped_outlined;
        break;
      case OrderStatus.arrived:
        desc = "O entregador chegou! Prepare o código de segurança.";
        icon = Icons.pin_drop;
        break;
      case OrderStatus.waitingCustomerConfirmation:
        desc =
            "Entrega realizada! Por favor, deslize o botão abaixo para confirmar.";
        icon = Icons.front_hand_outlined;
        break;
      case OrderStatus.delivered:
        desc = "Pedido finalizado com sucesso. Obrigado!";
        icon = Icons.check_circle_outline;
        break;
      case OrderStatus.rejected:
        desc = "Este pedido foi cancelado ou devolvido.";
        icon = Icons.cancel_outlined;
        break;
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
