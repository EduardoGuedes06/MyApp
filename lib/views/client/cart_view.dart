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

  // Calcula o total somando (Preço * Quantidade) de cada item
  double get _total => _service.carrinhoTemporario.fold(
    0,
    (sum, item) =>
        sum + ((item['product'] as Product).price * (item['qty'] as int)),
  );

  void _removerItem(int index) {
    setState(() {
      _service.carrinhoTemporario.removeAt(index);

      // Notifica a stream para atualizar o badge e a tela
      if (_service.carrinhoTemporario.isEmpty) {
        _service.limparCarrinho();
      } else {
        // Truque para forçar atualização da stream
        _service.adicionarAoCarrinho(
          _service.carrinhoTemporario[0]['product'],
          0,
        );
      }
    });
  }

  void _processarCheckout() {
    if (_service.carrinhoTemporario.isEmpty) return;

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

    _service.criarPedido("Sudoeste, Quadra 102");

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PixPaymentView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Usamos StreamBuilder para que a tela atualize sempre que o carrinho mudar
    return StreamBuilder<List<Order>>(
      stream: _service.ordersStream,
      builder: (context, snapshot) {
        final itens = _service.carrinhoTemporario;

        // ESTADO VAZIO (Corrigido para ficar centralizado)
        if (itens.isEmpty) {
          return SizedBox.expand(
            // Ocupa toda a tela
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment:
                  CrossAxisAlignment.center, // Centraliza horizontalmente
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

        // CONTEÚDO DO CARRINHO
        return Column(
          children: [
            // LISTA DE PRODUTOS
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: itens.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = itens[index];
                  final product = item['product'] as Product;
                  final qty = item['qty'] as int;

                  // Evita exibir itens fantasmas com qtd 0 (usados apenas para notificar stream)
                  if (qty == 0) return const SizedBox.shrink();

                  return Dismissible(
                    key: UniqueKey(),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => _removerItem(index),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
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

            // RODAPÉ (TOTAL + BOTÃO)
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
