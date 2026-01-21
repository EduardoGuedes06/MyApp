import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/mock_service.dart';

class SellerDashboard extends StatelessWidget {
  final MockService _service = MockService();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Painel Logístico"),
          backgroundColor: Colors.blueGrey.shade900,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => Navigator.pop(context),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: "PEDIDOS ATIVOS", icon: Icon(Icons.delivery_dining)),
              Tab(text: "HISTÓRICO", icon: Icon(Icons.history)),
            ],
            indicatorColor: Colors.amber,
            labelColor: Colors.amber,
          ),
        ),
        body: TabBarView(children: [_buildActiveOrders(), _buildHistory()]),
      ),
    );
  }

  Widget _buildActiveOrders() {
    return StreamBuilder<List<Order>>(
      stream: _service.ordersStream,
      builder: (context, snapshot) {
        final actives =
            snapshot.data
                ?.where((o) => o.status == OrderStatus.pending)
                .toList() ??
            [];

        if (actives.isEmpty) {
          return const Center(
            child: Text("Nenhuma requisição pendente no radar"),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: actives.length,
          itemBuilder: (context, index) {
            final order = actives[index];
            return OrderCard(
              order: order,
              onAccept: () => _service.acceptOrder(order.id),
            );
          },
        );
      },
    );
  }

  Widget _buildHistory() {
    return StreamBuilder<List<Order>>(
      stream: _service.ordersStream,
      builder: (context, snapshot) {
        final history =
            snapshot.data
                ?.where((o) => o.status == OrderStatus.accepted)
                .toList() ??
            [];

        if (history.isEmpty) {
          return const Center(child: Text("Nenhuma venda realizada hoje"));
        }

        return ListView.builder(
          itemCount: history.length,
          itemBuilder: (context, index) {
            final h = history[index];
            return ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.green),
              title: Text(h.product.realName), // Vendedor vê nome real
              subtitle: Text(
                "${h.createdAt.hour}:${h.createdAt.minute.toString().padLeft(2, '0')}",
              ),
              trailing: Text(
                "R\$ ${h.product.price.toStringAsFixed(2)}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            );
          },
        );
      },
    );
  }
}

class OrderCard extends StatefulWidget {
  final Order order;
  final VoidCallback onAccept;

  const OrderCard({required this.order, required this.onAccept});

  @override
  _OrderCardState createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  late Timer _timer;
  Duration _timeLeft = const Duration(minutes: 30);

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    final deadline = widget.order.createdAt.add(const Duration(minutes: 30));
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      final now = DateTime.now();
      setState(() {
        _timeLeft = deadline.difference(now);
      });

      if (_timeLeft.isNegative) {
        _timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.order.product.realName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "${_timeLeft.inMinutes}:${(_timeLeft.inSeconds % 60).toString().padLeft(2, '0')}",
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Row(
              children: [
                Icon(Icons.location_on, size: 16, color: Colors.grey),
                Text(
                  " Sudoeste - A 1.2km",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: widget.onAccept,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey.shade800,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text(
                  "ACEITAR ENTREGA",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
