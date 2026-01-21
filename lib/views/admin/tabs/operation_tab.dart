import 'package:flutter/material.dart';
import '../../../../services/mock_service.dart';
import '../../../../models/models.dart';
import '../order_analysis_page.dart';

class OperationTab extends StatelessWidget {
  const OperationTab({super.key});

  @override
  Widget build(BuildContext context) {
    final MockService service = MockService();
    final Color primaryGold = const Color(0xFFD4AF37);

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            indicatorColor: primaryGold,
            labelColor: primaryGold,
            unselectedLabelColor: Colors.grey,
            tabs: const [
              Tab(text: "ACESSOS"),
              Tab(text: "PEDIDOS"),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildAcessosList(service),
                _buildPedidosList(service),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAcessosList(MockService service) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: service.solicitacoesStream,
      builder: (context, snapshot) {
        final lista = snapshot.data ?? [];
        if (lista.isEmpty) {
          return const Center(
            child: Text(
              "Sem solicitações.",
              style: TextStyle(color: Colors.grey),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: lista.length,
          itemBuilder: (context, index) {
            final s = lista[index];
            return _AdminCard(
              title: s['nome'],
              subtitle: "CPF: ${s['cpf']}\nEmail: ${s['email']}",
              buttonLabel: "APROVAR CADASTRO",
              onPressed: () => _confirmarAcao(
                context,
                "APROVAR USUÁRIO",
                "Deseja gerar um convite para ${s['nome']}?",
                () => service.aprovarEGerarConvite(s['id']),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPedidosList(MockService service) {
    return StreamBuilder<List<Order>>(
      stream: service.ordersStream,
      initialData: service.obterTodosPedidosParaAdmin(),
      builder: (context, snapshot) {
        final allOrders = snapshot.data ?? [];
        final pedidosParaAcao = allOrders
            .where(
              (o) =>
                  o.status == OrderStatus.waitingAdmin ||
                  o.status == OrderStatus.waitingAdminDoc,
            )
            .toList();

        if (pedidosParaAcao.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Sem pedidos pendentes.",
                  style: TextStyle(color: Colors.grey),
                ),
                if (allOrders.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    "Total no sistema: ${allOrders.length}\nOcultos: ${allOrders.length - pedidosParaAcao.length}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white24, fontSize: 10),
                  ),
                ],
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: pedidosParaAcao.length,
          itemBuilder: (context, index) {
            final order = pedidosParaAcao[index];
            final bool isDocApproval =
                order.status == OrderStatus.waitingAdminDoc;

            return _AdminCard(
              title: order.items
                  .map((i) => "${i.quantity}x ${i.product.realName}")
                  .join(", "),
              subtitle:
                  "👤 CLIENTE: ${order.userId}\n💰 VALOR: R\$ ${order.totalAmount.toStringAsFixed(2)}\n📍 STATUS: ${order.status.name.toUpperCase()}",
              buttonLabel: isDocApproval
                  ? "LIBERAÇÃO FINAL"
                  : "ANALISAR PEDIDO",
              color: isDocApproval
                  ? Colors.purpleAccent
                  : const Color(0xFFD4AF37),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderAnalysisPage(orderId: order.id),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _confirmarAcao(
    BuildContext context,
    String titulo,
    String msg,
    VoidCallback onConfirm,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text(
          titulo,
          style: const TextStyle(
            color: Color(0xFFD4AF37),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          msg,
          style: const TextStyle(color: Colors.white70, fontSize: 13),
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
              onConfirm();
              Navigator.pop(ctx);
            },
            child: const Text(
              "CONFIRMAR",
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
}

class _AdminCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onPressed;
  final Color? color;

  const _AdminCard({
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(
          color: (color ?? const Color(0xFFD4AF37)).withOpacity(0.1),
        ),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 11,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: color ?? const Color(0xFFD4AF37),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  buttonLabel,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
