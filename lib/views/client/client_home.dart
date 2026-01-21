import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/mock_service.dart';

class ClientHome extends StatefulWidget {
  const ClientHome({super.key});

  @override
  State<ClientHome> createState() => _ClientHomeState();
}

class _ClientHomeState extends State<ClientHome> {
  final MockService _service = MockService();
  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkBg = const Color(0xFF121212);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  String _searchQuery = "";

  // Carrinho mocado para o protótipo
  int _cartCount = 0;

  final List<Product> _catalogo = [
    Product(
      id: '1',
      realName: 'Colombinha',
      disguisedName: 'Chá Verde Especial 10g',
      price: 120.0,
    ),
    Product(
      id: '2',
      realName: 'Dry',
      disguisedName: 'Extrato Botânico Mel',
      price: 180.0,
    ),
    Product(
      id: '3',
      realName: 'Prensado',
      disguisedName: 'Ervas de Banho Relax',
      price: 50.0,
    ),
    Product(
      id: '4',
      realName: 'Ice',
      disguisedName: 'Infusão Winter Fresh',
      price: 250.0,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filteredProducts = _catalogo
        .where(
          (p) => p.disguisedName.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ),
        )
        .toList();

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: surfaceDark,
        elevation: 0,
        title: Text(
          "BIOHEARTH",
          style: TextStyle(
            color: primaryGold,
            letterSpacing: 4,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.person_pin, color: primaryGold, size: 28),
            onPressed: () => _abrirPerfil(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra de Pesquisa Estilizada
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "O que você procura hoje?",
                hintStyle: TextStyle(color: Colors.grey.shade600),
                prefixIcon: Icon(Icons.search, color: primaryGold),
                filled: true,
                fillColor: surfaceDark,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Categorias Rápidas (Chips)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: ["Todos", "Chás", "Ervas", "Extratos"].map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: cat == "Todos",
                    onSelected: (_) {},
                    selectedColor: primaryGold,
                    backgroundColor: surfaceDark,
                    labelStyle: TextStyle(
                      color: cat == "Todos" ? Colors.black : Colors.white,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 10),

          // Grid de Produtos
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.8,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: filteredProducts.length,
              itemBuilder: (context, index) =>
                  _buildProductCard(filteredProducts[index]),
            ),
          ),
        ],
      ),

      // Carrinho Flutuante Estilo Uber/iFood
      floatingActionButton: _cartCount > 0
          ? FloatingActionButton.extended(
              backgroundColor: primaryGold,
              onPressed: () => _finalizarPedido(),
              icon: const Icon(Icons.shopping_bag, color: Colors.black),
              label: Text(
                "VER PEDIDO ($_cartCount)",
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildProductCard(Product p) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.eco_outlined, size: 48, color: primaryGold),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              p.disguisedName,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "R\$ ${p.price.toStringAsFixed(2)}",
            style: TextStyle(color: primaryGold, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              _service.placeOrder(p);
              setState(() => _cartCount++);
              _notificar(context, "${p.disguisedName} adicionado!");
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGold.withOpacity(0.1),
              foregroundColor: primaryGold,
              side: BorderSide(color: primaryGold),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: const Text("PEDIR"),
          ),
        ],
      ),
    );
  }

  void _notificar(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: primaryGold,
        duration: const Duration(seconds: 1),
        content: Text(
          msg,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _finalizarPedido() {
    _notificar(context, "Pedido enviado com sucesso!");
    setState(() => _cartCount = 0);
  }

  void _abrirPerfil(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => _buildProfileSheet(),
    );
  }

  Widget _buildProfileSheet() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: primaryGold,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person, size: 35, color: Colors.black),
          ),
          const SizedBox(height: 16),
          const Text(
            "Membro VIP",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text("Sua nota: 4.9 ⭐", style: TextStyle(color: primaryGold)),
          const Divider(color: Colors.white10, height: 32),
          ListTile(
            leading: Icon(Icons.history, color: primaryGold),
            title: const Text(
              "Histórico de Pedidos",
              style: TextStyle(color: Colors.white),
            ),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text(
              "Sair da Conta",
              style: TextStyle(color: Colors.redAccent),
            ),
            onTap: () => Navigator.pushReplacementNamed(context, '/'),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
