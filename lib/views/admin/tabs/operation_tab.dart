import 'package:app/views/admin/pages/analise/access_analysis_page.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../services/mock_service.dart';
import '../../../../models/models.dart';
import '../pages/analise/order_analysis_page.dart';

class OperationTab extends StatefulWidget {
  const OperationTab({super.key});

  @override
  State<OperationTab> createState() => _OperationTabState();
}

class _OperationTabState extends State<OperationTab> {
  final MockService service = MockService();
  @override
  Widget build(BuildContext context) {
    final MockService service = MockService();
    const Color primaryGold = Color(0xFFD4AF37);

    return StreamBuilder<void>(
        stream: service.userDataStream,
        builder: (context, _) {
          final contadores = service.obterContadoresAdmin();

          return DefaultTabController(
            length: 2,
            child: Column(
              children: [
                TabBar(
                  indicatorColor: primaryGold,
                  labelColor: primaryGold,
                  unselectedLabelColor: Colors.grey,
                  tabs: [
                    Tab(
                        child: _TabBadge(
                            label: "ACESSOS",
                            count: contadores['acessos'] ?? 0)),
                    Tab(
                        child: _TabBadge(
                            label: "PEDIDOS",
                            count: contadores['pedidos'] ?? 0)),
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
        });
  }

  Widget _buildAcessosList(MockService service) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: service.solicitacoesStream,
      builder: (context, snapshot) {
        final lista = snapshot.data ?? [];
        if (lista.isEmpty) {
          return const Center(
            child:
                Text("Sem solicitações.", style: TextStyle(color: Colors.grey)),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: lista.length,
          itemBuilder: (context, index) {
            final s = lista[index];
            final String perfil = s['perfil'] ?? "CLIENTE";
            final bool isVendedor = perfil == "VENDEDOR";

            return _AdminCard(
              title: s['nome'],
              icon: isVendedor ? Icons.storefront : Icons.person_outline,
              subtitle:
                  "PERFIL: $perfil\nCPF: ${s['cpf']}\nEmail: ${s['email']}",
              buttonLabel: "APROVAR $perfil",
              color: isVendedor ? Colors.blueAccent : const Color(0xFFD4AF37),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AccessAnalysisPage(solicitacao: s),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _exibirPopupSucessoAcesso(
      BuildContext context, String nome, String codigo) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFD4AF37), width: 0.5)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 20),
            SizedBox(width: 10),
            Text("ACESSO LIBERADO",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(nome.toUpperCase(),
                style: const TextStyle(
                    color: Colors.grey, fontSize: 12, letterSpacing: 1.2)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white10)),
              child: Text(codigo,
                  style: const TextStyle(
                      color: Color(0xFFD4AF37),
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3)),
            ),
            const SizedBox(height: 20),
            const Text("Envie este código para o usuário finalizar o cadastro.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60, fontSize: 11)),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366)),
              onPressed: () {
                Share.share(
                    "Olá $nome! Seu acesso ao BIOHEARTH foi aprovado. Use o código: $codigo");
              },
              icon: const Icon(Icons.share, color: Colors.white, size: 16),
              label: const Text("COMPARTILHAR",
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("FECHAR",
                style: TextStyle(color: Colors.grey, fontSize: 11)),
          )
        ],
      ),
    );
  }

  Widget _buildPedidosList(MockService service) {
    return StreamBuilder<List<Order>>(
      stream: service.ordersStream,
      initialData: service.obterTodosPedidosParaAdmin(),
      builder: (context, snapshot) {
        final allOrders = snapshot.data ?? [];
        final pedidosParaAcao = allOrders
            .where((o) =>
                o.status == OrderStatus.waitingAdmin ||
                o.status == OrderStatus.waitingAdminDoc)
            .toList();

        if (pedidosParaAcao.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_outlined, color: Colors.grey, size: 40),
                SizedBox(height: 10),
                Text("Sem pedidos pendentes.",
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: pedidosParaAcao.length,
          itemBuilder: (context, index) {
            final order = pedidosParaAcao[index];

            final bool isDoc = order.status == OrderStatus.waitingAdminDoc;

            return _AdminCard(
              title: order.items
                  .map((i) => "${i.quantity}x ${i.product.realName}")
                  .join(", "),
              icon: isDoc ? Icons.assignment_ind : Icons.receipt_long,
              subtitle: "👤 USUÁRIO: ${order.userId}\n"
                  "💰 TOTAL: R\$ ${order.totalAmount.toStringAsFixed(2)}\n"
                  "📅 DATA: ${order.createdAt.day}/${order.createdAt.month} ${order.createdAt.hour}:${order.createdAt.minute.toString().padLeft(2, '0')}\n"
                  "📍 ETAPA: ${isDoc ? 'PORTARIA (LIBERAR SAÍDA)' : 'TRIAGEM (VALIDAR PIX)'}",
              buttonLabel: isDoc ? "LIBERAR ENTREGADOR" : "ANALISAR PAGAMENTO",
              color: isDoc ? Colors.purpleAccent : const Color(0xFFD4AF37),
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
      BuildContext context, String titulo, String msg, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text(titulo,
            style: const TextStyle(
                color: Color(0xFFD4AF37),
                fontSize: 14,
                fontWeight: FontWeight.bold)),
        content: Text(msg,
            style: const TextStyle(color: Colors.white70, fontSize: 13)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child:
                  const Text("CANCELAR", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37)),
            onPressed: () {
              Navigator.pop(ctx);
              onConfirm();
            },
            child: const Text("CONFIRMAR",
                style: TextStyle(
                    color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _TabBadge extends StatefulWidget {
  final String label;
  final int count;
  const _TabBadge({required this.label, required this.count});

  @override
  State<_TabBadge> createState() => _TabBadgeState();
}

class _TabBadgeState extends State<_TabBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        if (widget.count > 0) ...[
          const SizedBox(width: 8),
          FadeTransition(
            opacity: _controller,
            child: ScaleTransition(
              scale: Tween(begin: 0.9, end: 1.1).animate(_controller),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "+${widget.count}",
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ]
      ],
    );
  }
}

class _AdminCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onPressed;
  final Color? color;
  final IconData icon;

  const _AdminCard(
      {required this.title,
      required this.subtitle,
      required this.buttonLabel,
      required this.onPressed,
      required this.icon,
      this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(
              color: (color ?? const Color(0xFFD4AF37)).withOpacity(0.1))),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color ?? const Color(0xFFD4AF37), size: 18),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14))),
              ],
            ),
            const SizedBox(height: 12),
            Text(subtitle,
                style: const TextStyle(
                    color: Colors.grey, fontSize: 11, height: 1.5)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                    backgroundColor: color ?? const Color(0xFFD4AF37),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8))),
                child: Text(buttonLabel,
                    style: const TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
