import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/mock_service.dart';
import '../login_view.dart'; // Importe para o logout funcionar

class SellerDashboard extends StatelessWidget {
  final MockService _service = MockService();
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
            "PAINEL LOGÍSTICO",
            style: TextStyle(
              color: primaryGold,
              letterSpacing: 2,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.logout, color: Colors.redAccent.withOpacity(0.8)),
            onPressed: () {
              // LOGOUT SEGURO
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginView()),
                (route) => false,
              );
            },
          ),
          bottom: TabBar(
            indicatorColor: primaryGold,
            labelColor: primaryGold,
            unselectedLabelColor: Colors.grey,
            tabs: const [
              Tab(text: "DISPONÍVEIS", icon: Icon(Icons.radar)),
              Tab(text: "MINHAS ATIVAS", icon: Icon(Icons.local_shipping)),
            ],
          ),
        ),
        body: TabBarView(
          children: [_buildAvailableOrders(), _buildMyActiveOrders()],
        ),
      ),
    );
  }

  Widget _buildAvailableOrders() {
    return StreamBuilder<List<Order>>(
      stream: _service.ordersStream,
      builder: (context, snapshot) {
        final available =
            snapshot.data
                ?.where((o) => o.status == OrderStatus.waitingSeller)
                .toList() ??
            [];

        if (available.isEmpty) {
          return _buildEmptyState("Nenhum pedido aguardando entregador.");
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: available.length,
          itemBuilder: (context, index) {
            return OrderCard(
              order: available[index],
              primaryGold: primaryGold,
              surfaceDark: surfaceDark,
              buttonLabel: "ACEITAR ENTREGA",
              onAction: () => _service.entregadorSolicitaEntrega(
                available[index].id,
                "ENTREGADOR_01", // Simulação de ID
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMyActiveOrders() {
    return StreamBuilder<List<Order>>(
      stream: _service.ordersStream,
      builder: (context, snapshot) {
        final myOrders =
            snapshot.data
                ?.where(
                  (o) =>
                      (o.status == OrderStatus.waitingAdminDoc ||
                          o.status == OrderStatus.inTransit) &&
                      o.sellerId == "ENTREGADOR_01",
                ) // Filtra pelo ID simulado
                .toList() ??
            [];

        if (myOrders.isEmpty) {
          return _buildEmptyState("Você não tem entregas ativas.");
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: myOrders.length,
          itemBuilder: (context, index) {
            final order = myOrders[index];
            bool canFinalize = order.status == OrderStatus.inTransit;

            return OrderCard(
              order: order,
              primaryGold: primaryGold,
              surfaceDark: surfaceDark,
              buttonLabel: canFinalize
                  ? "CONFIRMAR ENTREGA"
                  : "AGUARDANDO ADMIN",
              isLocked: !canFinalize,
              onAction: canFinalize
                  ? () => _service
                        .finalizarPedido(order.id, false) // false = Entregador
                  : () {},
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(String text) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 50, color: surfaceDark),
          const SizedBox(height: 10),
          Text(text, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

// MANTIVE SEU CARD COM CRONÔMETRO (ESTÁ ÓTIMO)
class OrderCard extends StatefulWidget {
  final Order order;
  final Color primaryGold;
  final Color surfaceDark;
  final String buttonLabel;
  final VoidCallback onAction;
  final bool isLocked;

  const OrderCard({
    super.key,
    required this.order,
    required this.primaryGold,
    required this.surfaceDark,
    required this.onAction,
    required this.buttonLabel,
    this.isLocked = false,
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "PEDIDO #${widget.order.id.split('-').last}",
                      style: const TextStyle(color: Colors.grey, fontSize: 10),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget
                          .order
                          .product
                          .realName, // Entregador vê o nome REAL
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                _buildTimerDisplay(),
              ],
            ),
            const SizedBox(height: 20),
            _buildRouteInfo("CLIENTE", widget.order.userLocation),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: widget.isLocked ? null : widget.onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.primaryGold,
                  foregroundColor: Colors.black,
                  disabledBackgroundColor: Colors.white10,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  widget.buttonLabel,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerDisplay() {
    final bool isUrgent = _timeLeft.inMinutes < 10;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isUrgent ? Colors.red.withOpacity(0.2) : Colors.black,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isUrgent ? Colors.red : widget.primaryGold),
      ),
      child: Text(
        "${_timeLeft.inMinutes}:${(_timeLeft.inSeconds % 60).toString().padLeft(2, '0')}",
        style: TextStyle(
          color: isUrgent ? Colors.red : widget.primaryGold,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          fontFamily: 'Courier',
        ),
      ),
    );
  }

  Widget _buildRouteInfo(String label, String value) {
    return Row(
      children: [
        Icon(Icons.location_on, size: 14, color: widget.primaryGold),
        const SizedBox(width: 8),
        Text(
          "$label: ",
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
