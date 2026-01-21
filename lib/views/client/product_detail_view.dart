import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/mock_service.dart';
import 'addresses_view.dart'; // Import necessário para o redirecionamento

class ProductDetailView extends StatefulWidget {
  final Product product;

  const ProductDetailView({super.key, required this.product});

  @override
  State<ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<ProductDetailView> {
  final MockService _service = MockService();

  // Identidade Visual
  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkBg = const Color(0xFF121212);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  int _quantidade = 1;
  int _imagemAtual = 0;

  // Simulando fotos estáticas diferentes para o carrossel (Cores de fundo + Ícones)
  final List<Color> _mockImages = [
    const Color(0xFF2C2C2C), // Fundo Cinza Médio
    const Color(0xFF3E3E3E), // Fundo Cinza Claro
    const Color(0xFF1A1A1A), // Fundo Quase Preto
  ];

  void _tentarAdicionarAoCarrinho() {
    // 1. VERIFICAÇÃO DE ENDEREÇO (TRAVA REALISTA)
    if (!_service.temEnderecoCadastrado()) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: surfaceDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            "ENDEREÇO NECESSÁRIO",
            style: TextStyle(
              color: primaryGold,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            "Para adicionar itens ao seu pedido, você precisa cadastrar um endereço de entrega primeiro.",
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                "CANCELAR",
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: primaryGold),
              onPressed: () {
                Navigator.pop(ctx); // Fecha o alerta
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddressesView()),
                );
              },
              child: const Text(
                "CADASTRAR AGORA",
                style: TextStyle(color: Colors.black),
              ),
            ),
          ],
        ),
      );
      return;
    }

    // 2. SE TIVER ENDEREÇO, ADICIONA SILENCIOSAMENTE
    _service.adicionarAoCarrinho(widget.product, _quantidade);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      body: Column(
        children: [
          // --- 1. CARROSSEL DE IMAGENS (HEADER) ---
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                PageView.builder(
                  onPageChanged: (index) =>
                      setState(() => _imagemAtual = index),
                  itemCount: _mockImages.length,
                  itemBuilder: (context, index) {
                    return Container(
                      color: _mockImages[index],
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 100,
                              color: primaryGold.withOpacity(0.8),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "Foto ${index + 1}",
                              style: const TextStyle(
                                color: Colors.white24,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                Positioned(
                  top: 50,
                  left: 20,
                  child: CircleAvatar(
                    backgroundColor: Colors.black54,
                    radius: 20,
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 30,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_mockImages.length, (index) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: _imagemAtual == index ? 24 : 8,
                        decoration: BoxDecoration(
                          color: _imagemAtual == index
                              ? primaryGold
                              : Colors.white24,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),

          // --- 2. DETALHES E AÇÃO (BODY) ---
          Expanded(
            flex: 4,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 20, top: 10),
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          widget.product.disguisedName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        "R\$ ${widget.product.price.toStringAsFixed(2)}",
                        style: TextStyle(
                          color: primaryGold,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "REF: ${widget.product.realName}",
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                  const Divider(color: Colors.white10, height: 30),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(
                        "Este produto exclusivo passa por um rigoroso controle de qualidade. Ideal para conhecedores exigentes. Garantia de procedência e armazenamento climatizado.\n\nLorem ipsum dolor sit amet, consectetur adipiscing elit.",
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: darkBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () => setState(
                                () => _quantidade > 1 ? _quantidade-- : null,
                              ),
                              icon: const Icon(
                                Icons.remove,
                                color: Colors.grey,
                                size: 20,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 40,
                                minHeight: 40,
                              ),
                            ),
                            Text(
                              "$_quantidade",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            IconButton(
                              onPressed: () => setState(() => _quantidade++),
                              icon: Icon(
                                Icons.add,
                                color: primaryGold,
                                size: 20,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 40,
                                minHeight: 40,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _tentarAdicionarAoCarrinho,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryGold,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              "ADICIONAR",
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
