import 'package:flutter/material.dart';

import '../controllers/loja_controller.dart';
import '../data/produtos.dart';
import '../models/produto.dart';
import '../models/usuario.dart';
import '../widgets/produto_card.dart';
import 'carrinho_page.dart';
import 'perfil_page.dart';
import 'produtos_page.dart';

const _azul = Color(0xFF003D7A);
const _azulEscuro = Color(0xFF001D3A);
const _ciano = Color(0xFF00B4D8);
const _tituloSecao = TextStyle(fontSize: 18, fontWeight: FontWeight.bold);

class HomePage extends StatefulWidget {
  final String nome;
  final String email;

  const HomePage({super.key, required this.nome, required this.email});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final LojaController loja = LojaController(
    catalogo: listaProdutos,
    usuarioInicial: Usuario(nome: widget.nome, email: widget.email),
  );
  final pesquisaController = TextEditingController();

  @override
  void dispose() {
    pesquisaController.dispose();
    loja.dispose();
    super.dispose();
  }

  void _avisar(String mensagem) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensagem)));
  }

  void _adicionar(Produto produto) {
    loja.adicionarProduto(produto);
    _avisar('${produto.nome} adicionado ao carrinho!');
  }

  Future<void> _finalizarPedido() async {
    if (loja.carrinhoVazio) return;

    final confirmou = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Finalizar pedido'),
        content: Text(
          'Confirmar o pedido de '
          '${loja.formatarMoeda(loja.valorTotalCarrinho)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('VOLTAR'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('CONFIRMAR'),
          ),
        ],
      ),
    );

    if (confirmou != true || !mounted) return;
    if (loja.finalizarPedido() != null) {
      _avisar('Pedido confirmado com sucesso!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: loja,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          backgroundColor: _azulEscuro,
          foregroundColor: Colors.white,
          title: const Text(
            'SANUS',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
          ),
          actions: [
            IconButton(
              tooltip: 'Perfil',
              onPressed: () => loja.alterarPagina(3),
              icon: const Icon(Icons.person_outline),
            ),
            IconButton(
              tooltip: 'Carrinho',
              onPressed: () => loja.alterarPagina(2),
              icon: _iconeCarrinho(),
            ),
          ],
        ),
        body: switch (loja.paginaSelecionada) {
          0 => _telaInicio(),
          1 => ProdutosPage(produtos: loja.catalogo, onAdicionar: _adicionar),
          2 => CarrinhoPage(
              produtos: loja.catalogo,
              carrinho: loja.carrinho,
              adicionar: _adicionar,
              remover: loja.removerProduto,
              finalizar: _finalizarPedido,
            ),
          _ => PerfilPage(
              usuario: loja.usuario!,
              pedidos: loja.pedidos,
              formatarMoeda: loja.formatarMoeda,
            ),
        },
        bottomNavigationBar: NavigationBar(
          selectedIndex: loja.paginaSelecionada,
          onDestinationSelected: loja.alterarPagina,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Início',
            ),
            const NavigationDestination(
              icon: Icon(Icons.grid_view),
              label: 'Produtos',
            ),
            NavigationDestination(icon: _iconeCarrinho(), label: 'Carrinho'),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconeCarrinho() {
    return Badge(
      isLabelVisible: loja.quantidadeCarrinho > 0,
      label: Text('${loja.quantidadeCarrinho}'),
      child: const Icon(Icons.shopping_cart_outlined),
    );
  }

  Widget _telaInicio() {
    final buscando = loja.termoBusca.trim().isNotEmpty;
    // Sem busca mostra 2 destaques; com busca, todos os resultados.
    final produtos = buscando
        ? loja.produtosFiltrados
        : loja.catalogo.take(2).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Olá, ${loja.usuario!.primeiroNome}! 👋',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: _azul,
          ),
        ),
        const Text('O que você precisa hoje?'),
        const SizedBox(height: 20),
        TextField(
          controller: pesquisaController,
          onChanged: loja.atualizarBusca,
          decoration: InputDecoration(
            hintText: 'Buscar produtos...',
            prefixIcon: const Icon(Icons.search, color: _azul),
            suffixIcon: buscando
                ? IconButton(
                    tooltip: 'Limpar busca',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      pesquisaController.clear();
                      loja.atualizarBusca('');
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (!buscando) ...[
          _banner(),
          const SizedBox(height: 25),
          const Text('Nossos serviços', style: _tituloSecao),
          const SizedBox(height: 12),
          Row(
            spacing: 8,
            children: [
              _servico(Icons.medication_outlined, 'Vitaminas'),
              _servico(Icons.spa_outlined, 'Cuidados'),
              _servico(Icons.favorite_border, 'Bem-estar'),
            ],
          ),
          const SizedBox(height: 25),
        ],
        Text(
          buscando ? 'Resultados' : 'Produtos em destaque',
          style: _tituloSecao,
        ),
        const SizedBox(height: 12),
        if (produtos.isEmpty)
          const Text('Nenhum produto encontrado.')
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: produtos.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisExtent: 290,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) => ProdutoCard(
              produto: produtos[index],
              onAdicionar: () => _adicionar(produtos[index]),
            ),
          ),
        const SizedBox(height: 25),
        _rodape(),
      ],
    );
  }

  Widget _banner() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [_azulEscuro, Color(0xFF00549A)],
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            'CUIDE DE VOCÊ',
            style: TextStyle(color: _ciano, fontWeight: FontWeight.bold),
          ),
          Text(
            'Sua saúde merece atenção!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Encontre produtos para seu bem-estar em um só lugar.',
            style: TextStyle(color: Colors.white70, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _servico(IconData icone, String titulo) {
    return Expanded(
      child: Card(
        color: Colors.white,
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Column(
            spacing: 8,
            children: [
              Icon(icone, color: _ciano, size: 28),
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _azul,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rodape() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _azulEscuro,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Text(
        'SANUS Sistemas e Tecnologia em Saúde\n'
        'Segurança e inovação no seu atendimento farmacêutico.\n\n'
        'suporte@sanus.com.br\n(11) 99999-0000\n\n'
        '© 2026 SANUS',
        style: TextStyle(color: Colors.white, height: 1.5),
      ),
    );
  }
}