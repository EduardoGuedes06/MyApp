import 'package:flutter/material.dart';
import '../../../services/mock_service.dart';
import '../../../models/models.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final MockService service = MockService();
    const Color primaryGold = Color(0xFFD4AF37);

    return StreamBuilder<void>(
      stream: service.userDataStream,
      builder: (context, snapshot) {
        final orders = service.obterTodosPedidosParaAdmin();
        final relatorioMisto = service.obterRelatorioMisto();

        final entregues =
            orders.where((o) => o.status == OrderStatus.delivered).toList();
        final emAndamento = orders
            .where((o) =>
                o.status.index < OrderStatus.delivered.index &&
                o.status != OrderStatus.rejected)
            .toList();
        final rejeitados =
            orders.where((o) => o.status == OrderStatus.rejected).toList();

        final double faturamento =
            entregues.fold(0.0, (sum, o) => sum + o.totalAmount);

        final acessosLiberados =
            relatorioMisto.where((e) => e['tipo'] == 'ACESSO').length;
        final acessosPendentes = service.obterContadoresAdmin()['acessos'] ?? 0;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const _SectionHeader(title: "FINANCEIRO E LOGÍSTICA"),
            _StatCard(
              "FATURAMENTO TOTAL",
              "R\$ ${faturamento.toStringAsFixed(2)}",
              Icons.monetization_on,
              primaryGold,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    "ENTREGUES",
                    "$entregues",
                    Icons.check_circle,
                    Colors.green,
                    isSmall: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    "REJEITADOS",
                    "$rejeitados",
                    Icons.cancel,
                    Colors.redAccent,
                    isSmall: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _StatCard(
              "PEDIDOS EM CURSO",
              "${emAndamento.length}",
              Icons.pending_actions,
              Colors.blueAccent,
            ),
            const SizedBox(height: 32),
            const _SectionHeader(title: "CONTROLE DE ACESSOS"),
            _StatCard(
              "ACESSOS LIBERADOS",
              "$acessosLiberados",
              Icons.vpn_key,
              primaryGold,
            ),
            const SizedBox(height: 12),
            _StatCard(
              "SOLICITAÇÕES PENDENTES",
              "$acessosPendentes",
              Icons.person_add_alt_1,
              Colors.orangeAccent,
            ),
            const SizedBox(height: 12),
            const Text(
              "* Acessos recusados não geram histórico por padrão de segurança.",
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white24,
                  fontSize: 9,
                  fontStyle: FontStyle.italic),
            )
          ],
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white38,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color;
  final bool isSmall;

  const _StatCard(this.title, this.value, this.icon, this.color,
      {this.isSmall = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isSmall ? 15 : 20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.1), width: 0.5),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: isSmall ? 24 : 32),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 9,
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isSmall ? 16 : 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
