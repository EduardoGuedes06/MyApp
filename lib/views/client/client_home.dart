import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/mock_service.dart';
import 'product_detail_view.dart';

class ClientHome extends StatefulWidget {
  const ClientHome({super.key});

  @override
  State<ClientHome> createState() => _ClientHomeState();
}

class _ClientHomeState extends State<ClientHome> {
  final Color primaryGold = const Color(0xFFD4AF37);
  final Color surfaceDark = const Color(0xFF1E1E1E);
  final Color darkBg = const Color(0xFF121212);

  String _searchQuery = "";
  String _selectedCategory = "Todos";

  final List<Product> _catalogo = [
    Product(
      id: '1',
      realName: 'Cigarros Marlboro',
      disguisedName: 'Filtros Industriais Red',
      price: 15.0,
    ),
    Product(
      id: '2',
      realName: 'Cigarros Camel',
      disguisedName: 'Filtros Industriais Yellow',
      price: 14.0,
    ),
    Product(
      id: '3',
      realName: 'Charuto Cohiba',
      disguisedName: 'Folha de fumo Premium Cubana',
      price: 250.0,
    ),
    Product(
      id: '4',
      realName: 'Charuto Montecristo nº 2',
      disguisedName: 'Folha de fumo Premium n2',
      price: 180.0,
    ),
    Product(
      id: '5',
      realName: 'Tabaco Captain Black',
      disguisedName: 'Essência de Cachimbo Black',
      price: 85.0,
    ),
    Product(
      id: '6',
      realName: 'Tabaco Bali Shag',
      disguisedName: 'Fumo para enrolar Bali',
      price: 65.0,
    ),
    Product(
      id: '7',
      realName: 'Papel de seda OCB Slim',
      disguisedName: 'Papel Vegetal OCB',
      price: 12.0,
    ),
    Product(
      id: '8',
      realName: 'Papel de seda Smoking Brown',
      disguisedName: 'Papel Vegetal Brown',
      price: 10.0,
    ),
    Product(
      id: '9',
      realName: 'Filtro Raw Classic',
      disguisedName: 'Algodão Prensado Raw',
      price: 15.0,
    ),
    Product(
      id: '10',
      realName: 'Isqueiro Zippo',
      disguisedName: 'Maçarico Metálico Z',
      price: 350.0,
    ),
    Product(
      id: '11',
      realName: 'Isqueiro Bic Maxi',
      disguisedName: 'Maçarico Plástico B',
      price: 8.0,
    ),
    Product(
      id: '12',
      realName: 'Cachimbo de Madeira',
      disguisedName: 'Escultura Ornamental Madeira',
      price: 120.0,
    ),
    Product(
      id: '13',
      realName: 'Narguilé Médio',
      disguisedName: 'Vaso Ornamental Vidro/Metal',
      price: 280.0,
    ),
    Product(
      id: '14',
      realName: 'Essência Menta',
      disguisedName: 'Fragrância Botânica Menta',
      price: 25.0,
    ),
    Product(
      id: '15',
      realName: 'Cinzeiro de Vidro',
      disguisedName: 'Recipiente Circular Vidro',
      price: 35.0,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filteredProducts = _catalogo.where((p) {
      final matchesSearch = p.disguisedName.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );

      if (_selectedCategory == "Todos") return matchesSearch;

      final matchesCategory =
          p.disguisedName.contains(_selectedCategory) ||
          p.realName.contains(_selectedCategory);

      return matchesSearch && matchesCategory;
    }).toList();

    return Column(
      children: [
        Container(
          color: surfaceDark,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: TextField(
            onChanged: (val) => setState(() => _searchQuery = val),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "O que você procura hoje?",
              hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              prefixIcon: Icon(Icons.search, color: primaryGold, size: 20),
              filled: true,
              fillColor: darkBg,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 0,
                horizontal: 20,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),

        // Chips de Categoria
        Container(
          color: surfaceDark,
          width: double.infinity,
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children:
                [
                  "Todos",
                  "Filtros",
                  "Premium",
                  "Acessórios",
                  "Sedas",
                  "Isqueiros",
                ].map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: _selectedCategory == cat,
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedCategory = cat);
                      },
                      selectedColor: primaryGold,
                      backgroundColor: darkBg,
                      labelStyle: TextStyle(
                        color: _selectedCategory == cat
                            ? Colors.black
                            : Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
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
              childAspectRatio: 0.70,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: filteredProducts.length,
            itemBuilder: (context, index) =>
                _buildProductCard(filteredProducts[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard(Product p) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProductDetailView(product: p)),
      ).then((_) => setState(() {})),
      child: Container(
        decoration: BoxDecoration(
          color: surfaceDark,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: darkBg,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(15),
                  ),
                ),
                child: Icon(
                  Icons.inventory_2_outlined,
                  size: 40,
                  color: primaryGold,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      p.disguisedName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      "R\$ ${p.price.toStringAsFixed(2)}",
                      style: TextStyle(
                        color: primaryGold,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
