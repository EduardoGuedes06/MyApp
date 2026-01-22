import 'dart:async';
import 'package:flutter/material.dart';
import '../../../models/models.dart';

class OrderCard extends StatefulWidget {
  final Order order;
  final String buttonLabel;
  final VoidCallback onAction;
  final bool isLocked;

  const OrderCard({
    super.key,
    required this.order,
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
      final difference = deadline.difference(DateTime.now());

      setState(() {
        _timeLeft = difference.isNegative ? Duration.zero : difference;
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
    final Color primaryGold = const Color(0xFFD4AF37);
    final Color surfaceDark = const Color(0xFF1E1E1E);

    // Lógica para cor e texto do status dinâmico
    Color statusColor = primaryGold;
    String statusLabel = "";

    switch (widget.order.status) {
      case OrderStatus.waitingSeller:
        statusLabel = "PENDENTE";
        statusColor = Colors.orange;
        break;
      case OrderStatus.waitingAdminDoc:
        statusLabel = "PREPARANDO";
        statusColor = Colors.blue;
        break;
      case OrderStatus.inTransit:
        statusLabel = "EM ROTA";
        statusColor = Colors.cyan;
        break;
      case OrderStatus.delivered:
        statusLabel = "AGUARDANDO CLIENTE";
        statusColor = Colors.purpleAccent;
        break;
      case OrderStatus.rejected:
        statusLabel = "CANCELADO";
        statusColor = Colors.red;
        break;
      default:
        statusLabel = "PROCESSANDO";
    }

    return Card(
      color: surfaceDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: primaryGold.withOpacity(0.1)),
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
                _buildOrderBadge(primaryGold),
                // Badge de Status Dinâmico centralizado
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _buildTimerDisplay(primaryGold),
              ],
            ),
            const SizedBox(height: 16),

            ...widget.order.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  "${item.quantity}x ${item.product.realName}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const Divider(height: 32, color: Colors.white10),

            _buildRouteDetail(
              Icons.person_pin_circle,
              "CLIENTE",
              widget.order.userId,
              primaryGold,
            ),
            const SizedBox(height: 12),
            _buildRouteDetail(
              Icons.location_on,
              "ENTREGA",
              widget.order.userLocation,
              primaryGold,
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: widget.isLocked ? null : widget.onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.isLocked
                      ? Colors.white10
                      : (widget.order.status == OrderStatus.delivered
                            ? Colors.blue
                            : primaryGold), // Cor azul se aguarda cliente
                  foregroundColor: widget.order.status == OrderStatus.delivered
                      ? Colors.white
                      : Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  widget.buttonLabel.toUpperCase(),
                  style: const TextStyle(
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

  Widget _buildOrderBadge(Color gold) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: gold.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        "ID #${widget.order.id.split('-').last.substring(0, 5)}",
        style: TextStyle(
          color: gold,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTimerDisplay(Color gold) {
    final bool isUrgent = _timeLeft.inMinutes < 10;
    return Row(
      children: [
        Icon(
          Icons.timer_outlined,
          size: 14,
          color: isUrgent ? Colors.red : gold,
        ),
        const SizedBox(width: 4),
        Text(
          "${_timeLeft.inMinutes}:${(_timeLeft.inSeconds % 60).toString().padLeft(2, '0')}",
          style: TextStyle(
            color: isUrgent ? Colors.red : gold,
            fontWeight: FontWeight.bold,
            fontFamily: 'Courier',
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildRouteDetail(
    IconData icon,
    String label,
    String value,
    Color gold,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: gold),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 9,
                  letterSpacing: 1,
                ),
              ),
              Text(
                value,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
