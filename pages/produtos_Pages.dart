import 'package:flutter/material.dart';
import '../models/produto.dart';
import '../widgets/produto_card.dart';

class ProdutosPage extends StatelessWidget {
  final List<Produto> produtos;
  final void Function(Produto) onAdicionar;

  const ProdutosPage({
    super.key,
    required this.produtos,
    required this.onAdicionar,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: produtos.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisExtent: 290,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (_, i) => ProdutoCard(
        produto: produtos[i],
        onAdicionar: () => onAdicionar(produtos[i]),
      ),
    );
  }
}