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
  bool _isAccepted = false;
  int _tentativas = 0;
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
        _isAccepted = false;
        _dragPosition = 0;
        _codeController.clear();
      });

      if (_tentativas >= 3) {
        _rejeitarPedido();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Código incorreto! Arraste a moto novamente ($_tentativas/3)",
            ),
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
    _service.triagemAdminPedido(widget.order.id, false);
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
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        content: const Text(
          "Você confirma a entrega sem o código de segurança?\n\nEsta ação transfere a responsabilidade por qualquer contestação diretamente para você.",
          style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
        ),
        actionsPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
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
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
        // Busca a versão em tempo real do pedido no Stream
        final allOrders = snapshot.data ?? [];
        final currentOrder = allOrders.firstWhere(
          (o) => o.id == widget.order.id,
          orElse: () => widget.order,
        );

        // A trava agora depende das confirmações REAIS gravadas no MockService
        bool jaFinalizadoPeloEntregador =
            currentOrder.sellerConfirmed ||
            currentOrder.status == OrderStatus.delivered;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner de Status Dinâmico
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  color: jaFinalizadoPeloEntregador
                      ? Colors.blue.withOpacity(0.1)
                      : Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: jaFinalizadoPeloEntregador
                        ? Colors.blue
                        : Colors.white10,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      jaFinalizadoPeloEntregador
                          ? Icons.timer_outlined
                          : Icons.map_outlined,
                      color: jaFinalizadoPeloEntregador
                          ? Colors.blue
                          : primaryGold.withOpacity(0.5),
                      size: 40,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      jaFinalizadoPeloEntregador
                          ? "AGUARDANDO CONFIRMAÇÃO DO CLIENTE"
                          : "MAPA DE ROTA ATIVO",
                      style: TextStyle(
                        color: jaFinalizadoPeloEntregador
                            ? Colors.blue
                            : Colors.grey,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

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
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    ...currentOrder.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "${item.quantity}x ${item.product.realName}",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              "R\$ ${item.total.toStringAsFixed(2)}",
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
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
                          "R\$ ${currentOrder.totalAmount.toStringAsFixed(2)}",
                          style: TextStyle(
                            color: primaryGold,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      children: [
                        Icon(Icons.pix, color: Colors.green, size: 14),
                        const SizedBox(width: 6),
                        Text(
                          "PAGAMENTO VIA PIX (APROVADO)",
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),
              if (!jaFinalizadoPeloEntregador) ...[
                if (!_isAccepted) _buildSlideToAccept(),

                if (_isAccepted) ...[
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
                      hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.05),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGold,
                      ),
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
                  const SizedBox(height: 15),
                  Center(
                    child: TextButton(
                      onPressed: _confirmarSemCodigo,
                      child: const Text(
                        "ENTREGUEI SEM O CÓDIGO (ASSUMIR RISCO)",
                        style: TextStyle(color: Colors.white30, fontSize: 10),
                      ),
                    ),
                  ),
                ],
              ] else ...[
                Center(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        color: Colors.blue,
                        size: 50,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "VOCÊ FINALIZOU SUA PARTE",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "O cliente tem 40 minutos para confirmar o recebimento.\nCaso não confirme, o pedido finalizará automaticamente.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 40),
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

  Widget _buildSlideToAccept() {
    return Container(
      width: double.infinity,
      height: 65,
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(35),
      ),
      child: Stack(
        children: [
          const Center(
            child: Text(
              "ARRASTE A MOTO PARA VALIDAR",
              style: TextStyle(
                color: Colors.white30,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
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
                  if (_dragPosition > 260) _dragPosition = 260;
                });
              },
              onHorizontalDragEnd: (details) {
                if (_dragPosition > 220) {
                  setState(() => _isAccepted = true);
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
                  boxShadow: [
                    BoxShadow(
                      color: primaryGold.withOpacity(0.3),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(Icons.moped, color: Colors.black, size: 30),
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
              letterSpacing: 0.5,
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
