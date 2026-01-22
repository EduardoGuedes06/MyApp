import 'package:flutter/material.dart';
import '../../../models/models.dart';
import '../../../services/mock_service.dart';

class ActiveDeliveryDetail extends StatefulWidget {
  final Order order;
  final VoidCallback onVoltar;

  const ActiveDeliveryDetail({
    super.key,
    required this.order,
    required this.onVoltar,
  });

  @override
  State<ActiveDeliveryDetail> createState() => _ActiveDeliveryDetailState();
}

class _ActiveDeliveryDetailState extends State<ActiveDeliveryDetail> {
  final MockService _service = MockService();
  final TextEditingController _codeController = TextEditingController();
  final Color primaryGold = const Color(0xFFD4AF37);

  double _dragPosition = 0;
  int _tentativas = 0;

  // Lógica de finalização padrão (Muda o status para 6)
  void _finalizarEtapaEntregador() {
    _service.finalizarPedido(widget.order.id, false);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Sua parte foi concluída! Aguardando confirmação do cliente.",
        ),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _confirmarCodigoManual() {
    if (_codeController.text.length == 4) {
      _verificarCodigo();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Preencha o código de 4 dígitos!"),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  void _verificarCodigo() {
    final pedidoAtual = _service.obterTodosPedidosParaAdmin().firstWhere(
      (o) => o.id == widget.order.id,
    );
    if (_codeController.text == pedidoAtual.securityCode) {
      _finalizarEtapaEntregador();
    } else {
      setState(() {
        _tentativas++;
        _dragPosition = 0; // Reseta a moto para forçar novo arrasto se quiser
        _codeController.clear();
      });

      if (_tentativas >= 3) {
        _rejeitarPedido();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Código incorreto! Tente novamente ($_tentativas/3)"),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  void _finalizarComSucesso() {
    _service.finalizarPedido(widget.order.id, false);
    widget.onVoltar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Entrega finalizada com sucesso!"),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _rejeitarPedido() {
    _service.triagemAdminPedido(widget.order.id, false); // Status 8
    widget.onVoltar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Limite de tentativas excedido! Devolva o pacote à central.",
        ),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 5),
      ),
    );
  }

  void _marcarChegadaNoLocal() {
    _service.finalizarPedido(widget.order.id, false); // Muda de 4 para 5
    setState(() {
      _dragPosition = 0;
    });
  }

  Widget _buildReceiptSection(bool isSuccess) {
    return Center(
      child: Column(
        children: [
          Icon(
            isSuccess ? Icons.verified : Icons.cancel,
            color: isSuccess ? Colors.green : Colors.red,
            size: 50,
          ),
          const SizedBox(height: 12),
          Text(
            isSuccess ? "ENTREGA CONCLUÍDA" : "PEDIDO CANCELADO",
            style: TextStyle(
              color: isSuccess ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            "Este pedido já foi processado e arquivado.",
            style: TextStyle(color: Colors.white30, fontSize: 11),
          ),
        ],
      ),
    );
  }

  void _confirmarSemCodigo() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Colors.white10),
        ),
        title: Row(
          children: const [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.redAccent,
              size: 24,
            ),
            SizedBox(width: 10),
            Text(
              "ATENÇÃO",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: const Text(
          "Você confirma a entrega sem o código de segurança?\n\nEsta ação transfere a responsabilidade por qualquer contestação diretamente para você.",
          style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              "CANCELAR",
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _finalizarComSucesso();
            },
            child: const Text(
              "CONFIRMAR E FINALIZAR",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Order>>(
      stream: _service.ordersStream,
      builder: (context, snapshot) {
        final allOrders = snapshot.data ?? [];
        final currentOrder = allOrders.firstWhere(
          (o) => o.id == widget.order.id,
          orElse: () => widget.order,
        );

        // Mapeamento preciso para o fluxo 0-8
        bool emRota = currentOrder.status == OrderStatus.inTransit; // 4
        bool noLocal = currentOrder.status == OrderStatus.arrived; // 5
        bool aguardandoCliente =
            currentOrder.status == OrderStatus.waitingCustomerConfirmation; // 6

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER DE STATUS
              _buildHeaderStatus(emRota, noLocal, aguardandoCliente),

              const SizedBox(height: 25),
              _buildInfoTile("CLIENTE", currentOrder.userId),
              _buildInfoTile("ENDEREÇO DE ENTREGA", currentOrder.userLocation),

              const SizedBox(height: 15),
              const Text(
                "RESUMO DA CARGA",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              _buildCargaSummary(currentOrder),

              const SizedBox(height: 30),

              if (emRota) ...[
                _buildSlideToAccept(
                  "ARRASTE A MOTO AO CHEGAR",
                  _marcarChegadaNoLocal,
                ),
              ] else if (noLocal) ...[
                _buildCodeSection(),
              ] else if (aguardandoCliente) ...[
                _buildWaitingSection(),
              ] else if (currentOrder.status.index >= 7) ...[
                _buildReceiptSection(
                  currentOrder.status == OrderStatus.delivered,
                ),
              ],

              const SizedBox(height: 40),

              // BOTÃO DE AJUDA ÚNICO
              Center(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.support_agent, size: 18),
                  label: const Text("CENTRAL DE AJUDA"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white54,
                    side: const BorderSide(color: Colors.white10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeaderStatus(bool rota, bool local, bool espera) {
    Color color = rota ? primaryGold : (local ? Colors.orange : Colors.blue);
    IconData icon = rota
        ? Icons.map_outlined
        : (local ? Icons.pin_drop : Icons.timer_outlined);
    String text = rota
        ? "MAPA DE ROTA ATIVO"
        : (local ? "NO LOCAL (VALIDAR CÓDIGO)" : "AGUARDANDO CLIENTE");

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 40),
          const SizedBox(height: 8),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCargaSummary(Order order) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          ...order.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "${item.quantity}x ${item.product.realName}",
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Text(
                    "R\$ ${item.total.toStringAsFixed(2)}",
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const Divider(color: Colors.white10, height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "TOTAL DO PEDIDO",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              Text(
                "R\$ ${order.totalAmount.toStringAsFixed(2)}",
                style: TextStyle(
                  color: primaryGold,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCodeSection() {
    return Column(
      children: [
        const Center(
          child: Text(
            "CÓDIGO DE SEGURANÇA",
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 15),
        TextField(
          controller: _codeController,
          keyboardType: TextInputType.number,
          maxLength: 4,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: primaryGold,
            fontSize: 36,
            fontWeight: FontWeight.bold,
            letterSpacing: 20,
          ),
          decoration: InputDecoration(
            counterText: "",
            hintText: "0000",
            hintStyle: TextStyle(color: Colors.white10),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primaryGold),
            onPressed: _confirmarCodigoManual,
            child: const Text(
              "VERIFICAR E FINALIZAR",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        TextButton(
          onPressed: _confirmarSemCodigo,
          child: const Text(
            "ENTREGUEI SEM O CÓDIGO (ASSUMIR RISCO)",
            style: TextStyle(color: Colors.white30, fontSize: 10),
          ),
        ),
      ],
    );
  }

  Widget _buildWaitingSection() {
    return Center(
      child: Column(
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.blue, size: 50),
          const SizedBox(height: 12),
          const Text(
            "VOCÊ FINALIZOU SUA PARTE",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            "O cliente recebeu uma notificação para confirmar.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildSlideToAccept(String label, VoidCallback onComplete) {
    return Container(
      width: double.infinity,
      height: 65,
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(35),
      ),
      child: Stack(
        children: [
          Center(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white30,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Positioned(
            left: _dragPosition,
            child: GestureDetector(
              onHorizontalDragUpdate: (details) {
                setState(() {
                  _dragPosition += details.delta.dx;
                  if (_dragPosition < 0) _dragPosition = 0;
                  if (_dragPosition > 250) _dragPosition = 250;
                });
              },
              onHorizontalDragEnd: (details) {
                if (_dragPosition > 210) {
                  onComplete();
                } else {
                  setState(() => _dragPosition = 0);
                }
              },
              child: Container(
                width: 65,
                height: 65,
                decoration: BoxDecoration(
                  color: primaryGold,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.moped, color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
