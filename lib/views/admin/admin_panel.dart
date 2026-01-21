import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/mock_service.dart';
import '../../models/models.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  final MockService _service = MockService();

  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkBg = const Color(0xFF121212);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _service.atualizarStreamAdmin();
      _service.confirmarTodosPagamentosPendentes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: darkBg,
        appBar: AppBar(
          title: Text(
            "CENTRAL DE CONTROLE",
            style: TextStyle(
              color: primaryGold,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          backgroundColor: surfaceDark,
          elevation: 0,
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(Icons.logout, color: primaryGold),
              onPressed: () => Navigator.pushReplacementNamed(context, '/'),
            ),
          ],
          bottom: TabBar(
            indicatorColor: primaryGold,
            labelColor: primaryGold,
            unselectedLabelColor: Colors.grey,
            tabs: const [
              Tab(text: "ACESSOS", icon: Icon(Icons.person_add_alt)),
              Tab(text: "PEDIDOS", icon: Icon(Icons.shopping_basket_outlined)),
            ],
          ),
        ),
        body: TabBarView(children: [_buildAcessosTab(), _buildPedidosTab()]),
      ),
    );
  }

  // --- ABA 1: TRIAGEM DE NOVOS USUÁRIOS (Seu código original ajustado) ---
  Widget _buildAcessosTab() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _service.solicitacoesStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildEmptyState("Nenhum novo cadastro para análise.");
        }
        final lista = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: lista.length,
          itemBuilder: (context, index) {
            final s = lista[index];
            return _buildAdminCard(
              title: s['nome'] ?? "Sem nome",
              subtitle: "CPF: ${s['cpf']}\nEmail: ${s['email']}",
              buttonLabel: "APROVAR ACESSO",
              onPressed: () {
                String codigo = _service.aprovarEGerarConvite(s['id']);
                _mostrarCodigoGerado(context, codigo, s['nome']);
              },
            );
          },
        );
      },
    );
  }

  // --- ABA 2: GESTÃO DE PEDIDOS (FLUXO NOVO) ---
  Widget _buildPedidosTab() {
    return StreamBuilder<List<Order>>(
      stream: _service.ordersStream,
      builder: (context, snapshot) {
        // Filtramos os pedidos que aguardam o Admin
        final pedidosParaAcao =
            snapshot.data
                ?.where(
                  (o) =>
                      o.status == OrderStatus.waitingAdmin ||
                      o.status == OrderStatus.waitingAdminDoc,
                )
                .toList() ??
            [];

        if (pedidosParaAcao.isEmpty) {
          return _buildEmptyState("Nenhum pedido pendente no radar.");
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: pedidosParaAcao.length,
          itemBuilder: (context, index) {
            final order = pedidosParaAcao[index];
            bool isFinalApproval = order.status == OrderStatus.waitingAdminDoc;

            return _buildAdminCard(
              // Mostra o nome real para o Admin saber o que está saindo
              title: "ITEM: ${order.product.realName}",
              subtitle:
                  "📍 LOCALIZAÇÃO: ${order.userLocation}\n"
                  "💰 STATUS: ${isFinalApproval ? 'LIBERAÇÃO PÓS-ACEITE' : 'PAGAMENTO EM ANÁLISE'}\n"
                  "⏰ HORA: ${order.createdAt.hour}:${order.createdAt.minute.toString().padLeft(2, '0')}",
              buttonLabel: isFinalApproval
                  ? "AUTORIZAR SAÍDA"
                  : "APROVAR PAGAMENTO",
              color: isFinalApproval ? Colors.purpleAccent : primaryGold,
              onPressed: () {
                if (isFinalApproval) {
                  _service.aprovacaoFinalAdmin(order.id);
                  _notificar(context, "Entrega em curso!");
                } else {
                  _service.triagemAdminPedido(order.id, true);
                  _notificar(
                    context,
                    "Pagamento aprovado. Aguardando entregador.",
                  );
                }
              },
              onReject: () {
                _service.triagemAdminPedido(order.id, false);
                _notificar(context, "Pedido rejeitado.");
              },
            );
          },
        );
      },
    );
  }

  // --- COMPONENTES DE UI REUTILIZÁVEIS ---
  void _notificar(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: primaryGold,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildAdminCard({
    required String title,
    required String subtitle,
    required String buttonLabel,
    required VoidCallback onPressed,
    VoidCallback? onReject,
    Color? color,
  }) {
    return Card(
      color: surfaceDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: primaryGold.withOpacity(0.1)),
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
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (onReject != null) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onReject,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.redAccent),
                        foregroundColor: Colors.redAccent,
                      ),
                      child: const Text("REJEITAR"),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: ElevatedButton(
                    onPressed: onPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color ?? primaryGold,
                      foregroundColor: Colors.black,
                    ),
                    child: Text(
                      buttonLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Text(msg, style: TextStyle(color: Colors.grey.shade600)),
    );
  }

  void _mostrarCodigoGerado(BuildContext context, String codigo, String nome) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: surfaceDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: primaryGold),
        ),
        title: Text("CONVITE GERADO", style: TextStyle(color: primaryGold)),
        content: SelectableText(
          codigo,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: primaryGold,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: codigo));
              Navigator.pop(context);
            },
            child: Text(
              "COPIAR E FECHAR",
              style: TextStyle(color: primaryGold),
            ),
          ),
        ],
      ),
    );
  }
}
