import 'package:flutter/material.dart';
import '../../../../services/mock_service.dart';
import '../../../../models/models.dart';

class OrderAnalysisPage extends StatelessWidget {
  final String orderId;

  const OrderAnalysisPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final MockService service = MockService();
    final Color primaryGold = const Color(0xFFD4AF37);
    final Color surfaceDark = const Color(0xFF1E1E1E);

    return StreamBuilder<List<Order>>(
      stream: service.ordersStream,
      builder: (context, snapshot) {
        final allOrders = snapshot.data ?? service.obterTodosPedidosParaAdmin();
        final order = allOrders.firstWhere((o) => o.id == orderId);
        final userData = service.obterDadosCompletosUsuario(order.userId);

        return Scaffold(
          backgroundColor: const Color(0xFF121212),
          appBar: AppBar(
            backgroundColor: surfaceDark,
            title: Text(
              "ANÁLISE DE PEDIDO",
              style: TextStyle(
                color: primaryGold,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            centerTitle: true,
            elevation: 0,
            iconTheme: IconThemeData(color: primaryGold),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatusBanner(order.status, primaryGold),
                const SizedBox(height: 25),
                _buildSectionTitle("DADOS DO CLIENTE"),
                _buildUserCard(userData, primaryGold, surfaceDark),
                const SizedBox(height: 25),
                _buildSectionTitle("ITENS DO PEDIDO"),
                _buildItemsList(order.items, surfaceDark),
                const SizedBox(height: 25),
                _buildSectionTitle("LOGÍSTICA E ENTREGA"),
                _buildLogisticsCard(order, surfaceDark),
                const SizedBox(height: 40),
                _buildActionButtons(context, service, order, primaryGold),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusBanner(OrderStatus status, Color gold) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: gold.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: gold.withOpacity(0.3)),
      ),
      child: Text(
        "STATUS ATUAL: ${status.name.toUpperCase()}",
        textAlign: TextAlign.center,
        style: TextStyle(
          color: gold,
          fontWeight: FontWeight.bold,
          fontSize: 12,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> data, Color gold, Color bg) {
    final stats = data['estatisticas'];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: gold,
            radius: 25,
            child: const Icon(Icons.person, color: Colors.black),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['id'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Confiabilidade: ${stats['confiabilidade']}",
                  style: TextStyle(color: gold, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "${stats['entregues']} / ${stats['total']}",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                "ENTREGAS",
                style: TextStyle(color: Colors.grey, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList(List<OrderItem> items, Color bg) {
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, __) =>
            const Divider(color: Colors.white10, height: 1),
        itemBuilder: (context, index) {
          final item = items[index];
          return ListTile(
            title: Text(
              item.product.realName,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            subtitle: Text(
              "Qtd: ${item.quantity}",
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            trailing: Text(
              "R\$ ${item.total.toStringAsFixed(2)}",
              style: const TextStyle(color: Colors.white70),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLogisticsCard(Order order, Color bg) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(Icons.location_on, "LOCALIZAÇÃO", order.userLocation),
          const SizedBox(height: 12),
          _buildInfoRow(
            Icons.calendar_today,
            "DATA DO PEDIDO",
            "${order.createdAt.day}/${order.createdAt.month} - ${order.createdAt.hour}:${order.createdAt.minute}",
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFFD4AF37)),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 10),
            ),
            Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    MockService service,
    Order order,
    Color gold,
  ) {
    if (order.status.index >= 4) return const SizedBox.shrink();

    final bool isDocApproval = order.status == OrderStatus.waitingAdminDoc;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => _confirmarFinal(
              context,
              "REJEITAR PEDIDO",
              "Deseja cancelar ou barrar este pedido agora?",
              Colors.red,
              () {
                service.triagemAdminPedido(order.id, false);
                Navigator.pop(context);
              },
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.red),
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            child: const Text(
              "REJEITAR",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: ElevatedButton(
            onPressed: () => _confirmarFinal(
              context,
              isDocApproval ? "LIBERAR SAÍDA" : "APROVAR PAGAMENTO",
              isDocApproval
                  ? "Confirma que o entregador coletou os documentos e pode sair?"
                  : "Confirmar recebimento do Pix e enviar para a fila de preparo?",
              gold,
              () {
                if (isDocApproval) {
                  service.aprovacaoFinalAdmin(order.id);
                } else {
                  service.triagemAdminPedido(order.id, true);
                }
                Navigator.pop(context);
              },
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDocApproval ? Colors.purpleAccent : gold,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            child: Text(
              isDocApproval ? "LIBERAR SAÍDA" : "APROVAR",
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _confirmarFinal(
    BuildContext context,
    String titulo,
    String msg,
    Color cor,
    VoidCallback onConfirm,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: cor.withOpacity(0.5)),
        ),
        title: Text(
          titulo,
          style: TextStyle(
            color: cor,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          msg,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("VOLTAR", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: cor),
            onPressed: () {
              onConfirm();
              Navigator.pop(ctx);
            },
            child: const Text(
              "CONFIRMAR AÇÃO",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white54,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}
