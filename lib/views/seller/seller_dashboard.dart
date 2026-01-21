import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/mock_service.dart';

class SellerDashboard extends StatelessWidget {
  final MockService _service = MockService();

  // Identidade Visual
  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkBg = const Color(0xFF121212);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  SellerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: darkBg,
        appBar: AppBar(
          backgroundColor: surfaceDark,
          elevation: 0,
          title: Text(
            "CENTRAL DE ENTREGAS",
            style: TextStyle(
              color: primaryGold,
              letterSpacing: 2,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.logout, color: primaryGold),
            onPressed: () => Navigator.pushReplacementNamed(context, '/'),
          ),
          bottom: TabBar(
            indicatorColor: primaryGold,
            labelColor: primaryGold,
            unselectedLabelColor: Colors.grey,
            tabs: const [
              Tab(text: "PEDIDOS", icon: Icon(Icons.radar)),
              Tab(text: "HISTÓRICO", icon: Icon(Icons.checklist_rtl)),
            ],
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
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.nights_stay_outlined,
                  size: 60,
                  color: Colors.grey.shade800,
                ),
                const SizedBox(height: 16),
                Text(
                  "Nenhum pedido no radar no momento",
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: actives.length,
          itemBuilder: (context, index) {
            return OrderCard(
              order: actives[index],
              primaryGold: primaryGold,
              surfaceDark: surfaceDark,
              onAccept: () => _service.acceptOrder(actives[index].id),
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
          return Center(
            child: Text(
              "Histórico vazio hoje.",
              style: TextStyle(color: Colors.grey.shade700),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: history.length,
          separatorBuilder: (_, __) => const Divider(color: Colors.white10),
          itemBuilder: (context, index) {
            final h = history[index];
            return ListTile(
              leading: Icon(Icons.check_circle_outline, color: primaryGold),
              title: Text(
                h.product.realName,
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                "Entregue às ${h.createdAt.hour}:${h.createdAt.minute}",
                style: const TextStyle(color: Colors.grey),
              ),
              trailing: Text(
                "R\$ ${h.product.price.toStringAsFixed(2)}",
                style: TextStyle(
                  color: primaryGold,
                  fontWeight: FontWeight.bold,
                ),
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
  final Color primaryGold;
  final Color surfaceDark;
  final VoidCallback onAccept;

  const OrderCard({
    super.key,
    required this.order,
    required this.primaryGold,
    required this.surfaceDark,
    required this.onAccept,
  });

  @override
  State<OrderCard> createState() => _OrderCardState();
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
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      final deadline = widget.order.createdAt.add(const Duration(minutes: 30));
      setState(() {
        _timeLeft = deadline.difference(DateTime.now());
      });
      if (_timeLeft.isNegative) _timer.cancel();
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
      color: widget.surfaceDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: widget.primaryGold.withOpacity(0.2)),
      ),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "ITEM DO PEDIDO",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 10,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      widget.order.product.realName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                _buildTimerDisplay(),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Icon(Icons.near_me, size: 16, color: widget.primaryGold),
                const Text(
                  " Setor Sudoeste - 0.8km",
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: widget.onAccept,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.primaryGold,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "ACEITAR E NOTIFICAR CLIENTE",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerDisplay() {
    final bool isUrgent = _timeLeft.inMinutes < 5;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isUrgent ? Colors.red.withOpacity(0.2) : Colors.black,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isUrgent ? Colors.red : widget.primaryGold,
          width: 1,
        ),
      ),
      child: Text(
        "${_timeLeft.inMinutes.abs().toString().padLeft(2, '0')}:${(_timeLeft.inSeconds.abs() % 60).toString().padLeft(2, '0')}",
        style: TextStyle(
          color: isUrgent ? Colors.red : widget.primaryGold,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          fontFamily: 'Courier',
        ),
      ),
    );
  }
}
