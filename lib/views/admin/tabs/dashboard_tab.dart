import 'package:flutter/material.dart';
import '../../../services/mock_service.dart';
import '../../../models/models.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final MockService service = MockService();
    const Color primaryGold = Color(0xFFD4AF37);

    return StreamBuilder<List<Order>>(
      stream: service.ordersStream,
      builder: (context, snapshot) {
        final orders = snapshot.data ?? [];

        final entregues = orders
            .where((o) => o.status == OrderStatus.delivered)
            .toList();
        final emAndamento = orders
            .where((o) => o.status.index < OrderStatus.delivered.index)
            .toList();

        final rejeitados = orders
            .where((o) => o.status == OrderStatus.rejected)
            .toList();

        final faturamento = entregues.fold(
          0.0,
          (sum, o) => sum + o.totalAmount,
        );

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _StatCard(
              "FATURAMENTO TOTAL",
              "R\$ ${faturamento.toStringAsFixed(2)}",
              Icons.monetization_on,
              primaryGold,
            ),
            const SizedBox(height: 16),
            _StatCard(
              "PEDIDOS ENTREGUES",
              "${entregues.length}",
              Icons.check_circle,
              primaryGold,
            ),
            const SizedBox(height: 16),
            _StatCard(
              "PEDIDOS EM ANDAMENTO",
              "${emAndamento.length}",
              Icons.pending_actions,
              primaryGold,
            ),
            const SizedBox(height: 16),
            _StatCard(
              "PEDIDOS REJEITADOS",
              "${rejeitados.length}",
              Icons.cancel,
              Colors.redAccent,
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color gold;
  const _StatCard(this.title, this.value, this.icon, this.gold);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, color: gold, size: 40),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.grey, fontSize: 10),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
