import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/mock_service.dart';

class ClientHome extends StatefulWidget {
  @override
  State<ClientHome> createState() => _ClientHomeState();
}

class _ClientHomeState extends State<ClientHome> {
  final MockService _service = MockService();

  // Produtos Camuflados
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
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("BioHearth Loja"),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app, color: Colors.red),
            onPressed: () => Navigator.pop(context), // Volta para o Login
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.8,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: _catalogo.length,
        itemBuilder: (context, index) {
          final p = _catalogo[index];
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.eco_outlined, size: 40, color: Colors.green),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    p.disguisedName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  "R\$ ${p.price.toStringAsFixed(2)}",
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () {
                    _service.placeOrder(p);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Pedido realizado! Aguarde o vendedor."),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_shopping_cart, size: 18),
                  label: const Text("Pedir"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
