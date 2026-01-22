import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/mock_service.dart';
import 'pix_payment_view.dart';

class CartView extends StatefulWidget {
  const CartView({super.key});

  @override
  State<CartView> createState() => _CartViewState();
}

class _CartViewState extends State<CartView> {
  final MockService _service = MockService();
  final Color primaryGold = const Color(0xFFD4AF37);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  double get _total => _service.carrinhoTemporario.fold(
    0,
    (sum, item) =>
        sum + ((item['product'] as Product).price * (item['qty'] as int)),
  );

  void _removerItem(int index) {
    setState(() {
      final item = _service.carrinhoTemporario[index];
      final product = item['product'] as Product;

      _service.adicionarAoCarrinho(product, 0);

      if (_service.carrinhoTemporario.isEmpty) {
        _service.limparCarrinho();
      }
    });
  }

  void _processarCheckout() {
    if (_service.carrinhoTemporario.isEmpty) return;

    // 1. VERIFICAÇÃO DE ENDEREÇO SELECIONADO
    final enderecos = _service.obterMeusEnderecos();
    if (enderecos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.orange,
          content: Text(
            "Cadastre um endereço antes de finalizar!",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ),
      );
      return;
    }

    // Pega o endereço ativo para o pedido
    final enderecoAtivo = enderecos.firstWhere(
      (e) => e['selecionado'] == true,
      orElse: () => enderecos.first,
    );

    // 2. TRAVA DE PEDIDO ATIVO
    if (_service.possuiPedidoAtivo()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade900,
          behavior: SnackBarBehavior.floating,
          content: const Row(
            children: [
              Icon(Icons.block, color: Colors.white),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Você já tem um pedido em andamento! Aguarde a entrega.",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      );
      return;
    }

    // 3. CRIA PEDIDO COM ENDEREÇO REAL DO BANCO
    _service.criarPedido("${enderecoAtivo['titulo']}: ${enderecoAtivo['rua']}");

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PixPaymentView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Order>>(
      stream: _service.ordersStream,
      builder: (context, snapshot) {
        final itens = _service.carrinhoTemporario;

        if (itens.isEmpty) {
          return SizedBox.expand(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  Icons.shopping_cart_outlined,
                  size: 80,
                  color: Colors.grey.shade800,
                ),
                const SizedBox(height: 20),
                const Text(
                  "Seu carrinho está vazio",
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: itens.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = itens[index];
                  final product = item['product'] as Product;
                  final qty = item['qty'] as int;

                  if (qty == 0) return const SizedBox.shrink();

                  return Dismissible(
                    key: UniqueKey(),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => _removerItem(index),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 25),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.delete_sweep_outlined,
                            color: Colors.redAccent,
                          ),
                          Text(
                            "Excluir",
                            style: TextStyle(
                              color: Colors.redAccent,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: surfaceDark,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.05),
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.inventory_2_outlined,
                            color: primaryGold,
                          ),
                        ),
                        title: Text(
                          product.disguisedName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            "${qty}x  R\$ ${product.price.toStringAsFixed(2)}",
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        trailing: Text(
                          "R\$ ${(product.price * qty).toStringAsFixed(2)}",
                          style: TextStyle(
                            color: primaryGold,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: surfaceDark,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "TOTAL A PAGAR",
                          style: TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          "R\$ ${_total.toStringAsFixed(2)}",
                          style: TextStyle(
                            color: primaryGold,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _processarCheckout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryGold,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          "IR PARA O PAGAMENTO",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
