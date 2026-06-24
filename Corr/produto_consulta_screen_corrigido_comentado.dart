import 'package:flutter/material.dart';

// Serviço central da API.
// Aqui fica a chamada ApiService.getProdutos().
import '../../../services/api_service.dart';

// Tela de detalhe/cadastro/edição do produto.
import 'produto_detail_screen.dart';

/// Tela de consulta de produtos.
///
/// Funções principais:
/// - Listar produtos.
/// - Filtrar por código.
/// - Filtrar por descrição.
/// - Abrir produto existente.
/// - Criar novo produto.
///
/// Esta tela chama:
/// ApiService.getProdutos(
///   codigo: ...,
///   descricao: ...,
/// )
class ProdutoConsultaScreen extends StatefulWidget {
  const ProdutoConsultaScreen({super.key});

  @override
  State<ProdutoConsultaScreen> createState() => _ProdutoConsultaScreenState();
}

class _ProdutoConsultaScreenState extends State<ProdutoConsultaScreen> {
  // ==========================================================
  // CONTROLLERS DOS FILTROS
  // ==========================================================

  /// Filtro por código do produto.
  final codigoController = TextEditingController();

  /// Filtro por descrição do produto.
  final descricaoController = TextEditingController();

  // ==========================================================
  // ESTADO DA TELA
  // ==========================================================

  /// Controla o loading da consulta.
  bool carregando = false;

  /// Lista de produtos retornada pela API.
  ///
  /// Cada item esperado:
  /// {
  ///   'codigo': ...,
  ///   'descricao': ...,
  ///   'preco_venda': ...,
  ///   'ativo': ...
  /// }
  List produtos = [];

  // ==========================================================
  // CICLO DE VIDA
  // ==========================================================

  @override
  void initState() {
    super.initState();

    // Carrega a lista automaticamente ao abrir a tela.
    carregarProdutos();
  }

  @override
  void dispose() {
    // Libera os controllers quando fecha a tela.
    codigoController.dispose();
    descricaoController.dispose();

    super.dispose();
  }

  // ==========================================================
  // CONSULTA DE PRODUTOS
  // ==========================================================

  /// Consulta produtos na API usando os filtros digitados.
  ///
  /// Filtros:
  /// - código
  /// - descrição
  Future<void> carregarProdutos() async {
    setState(() {
      carregando = true;
    });

    try {
      final resposta = await ApiService.getProdutos(
        codigo: codigoController.text.trim(),
        descricao: descricaoController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        produtos = resposta;
        carregando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        produtos = [];
        carregando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  // ==========================================================
  // ABRIR PRODUTO EXISTENTE
  // ==========================================================

  /// Abre a tela de detalhe para um produto existente.
  ///
  /// IMPORTANTE:
  /// Agora aguarda o retorno da tela de detalhe.
  /// Se voltar `true`, recarrega a lista.
  ///
  /// Isso é necessário porque o produto pode ter sido:
  /// - alterado;
  /// - excluído;
  /// - atualizado.
  Future<void> abrirProduto(Map produto) async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProdutoDetailScreen(
          codigo: produto['codigo'].toString(),
        ),
      ),
    );

    if (resultado == true) {
      carregarProdutos();
    }
  }

  // ==========================================================
  // NOVO PRODUTO
  // ==========================================================

  /// Abre a tela de detalhe em modo novo produto.
  ///
  /// Produto novo é identificado enviando código vazio.
  Future<void> novoProduto() async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProdutoDetailScreen(
          codigo: '',
        ),
      ),
    );

    if (resultado == true) {
      carregarProdutos();
    }
  }

  // ==========================================================
  // BUILD PRINCIPAL
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ======================================================
      // APPBAR
      // ======================================================
      appBar: AppBar(
        title: const Text('Consulta de Produtos'),
      ),

      // ======================================================
      // BODY
      // ======================================================
      body: Column(
        children: [
          // ==================================================
          // ÁREA DOS FILTROS
          // ==================================================
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                // Filtro por código.
                TextField(
                  controller: codigoController,
                  decoration: const InputDecoration(
                    labelText: 'Código',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,

                  // Pressionar ENTER já pesquisa.
                  onSubmitted: (_) => carregarProdutos(),
                ),

                const SizedBox(height: 8),

                // Filtro por descrição.
                TextField(
                  controller: descricaoController,
                  decoration: const InputDecoration(
                    labelText: 'Descrição',
                    border: OutlineInputBorder(),
                  ),

                  // Pressionar ENTER já pesquisa.
                  onSubmitted: (_) => carregarProdutos(),
                ),

                const SizedBox(height: 8),

                // Botões Pesquisar / Novo.
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: carregando ? null : carregarProdutos,
                        icon: const Icon(Icons.search),
                        label: const Text('Pesquisar'),
                      ),
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: carregando ? null : novoProduto,
                        icon: const Icon(Icons.add),
                        label: const Text('Novo'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ==================================================
          // LISTA DE PRODUTOS
          // ==================================================
          Expanded(
            child: carregando
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : produtos.isEmpty
                    ? const Center(
                        child: Text('Nenhum produto encontrado'),
                      )
                    : ListView.builder(
                        itemCount: produtos.length,
                        itemBuilder: (context, index) {
                          final produto = produtos[index] as Map;

                          final ativo = produto['ativo'];

                          return Card(
                            child: ListTile(
                              title: Text(
                                produto['descricao']?.toString() ?? '',
                              ),
                              subtitle: Text(
                                'Código: ${produto['codigo']} | '
                                'Preço: ${produto['preco_venda'] ?? ''}',
                              ),
                              trailing: Icon(
                                ativo == 1 || ativo == '1'
                                    ? Icons.check_circle
                                    : Icons.cancel,
                              ),
                              onTap: () => abrirProduto(produto),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
