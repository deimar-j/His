import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import 'produto_detail_screen.dart';

/// Tela principal de consulta de produtos.
///
/// Esta tela representa a aba "Consulta" do Delphi.
///
/// Agora inclui:
/// - filtro por código;
/// - filtro por descrição;
/// - lista de produtos;
/// - botão novo;
/// - foto redonda do produto na lista.
class ProdutoConsultaScreen extends StatefulWidget {
  const ProdutoConsultaScreen({super.key});

  @override
  State<ProdutoConsultaScreen> createState() => _ProdutoConsultaScreenState();
}

class _ProdutoConsultaScreenState extends State<ProdutoConsultaScreen> {
  // ==========================================================
  // FILTROS DA CONSULTA
  // ==========================================================

  /// Filtro por código do produto.
  final codigoController = TextEditingController();

  /// Filtro por descrição do produto.
  final descricaoController = TextEditingController();

  // ==========================================================
  // ESTADO DA TELA
  // ==========================================================

  /// Controla o carregamento da consulta.
  bool carregando = false;

  /// Lista de produtos retornada pela API.
  List produtos = [];

  @override
  void initState() {
    super.initState();

    // Carrega produtos automaticamente ao abrir a tela.
    carregarProdutos();
  }

  @override
  void dispose() {
    codigoController.dispose();
    descricaoController.dispose();
    super.dispose();
  }

  // ==========================================================
  // CONSULTAR PRODUTOS
  // ==========================================================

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

  /// Abre a tela de manutenção do produto.
  ///
  /// Se voltar true, recarrega a consulta.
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

  /// Abre a tela de manutenção em modo novo.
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
  // FOTO REDONDA DO PRODUTO
  // ==========================================================

  /// Monta a foto redonda do produto.
  ///
  /// Espera que a API retorne uma imagem em base64.
  ///
  /// Método esperado no ApiService:
  ///
  /// static Future<String?> getProdutoFotoPrincipal(String codigo)
  ///
  /// Se não tiver foto, mostra ícone padrão.
  Widget fotoProdutoRedonda(String codigo) {
    return FutureBuilder<String?>(
      future: ApiService.getProdutoFotoPrincipal(codigo),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircleAvatar(
            radius: 28,
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        final base64Foto = snapshot.data;

        if (base64Foto == null || base64Foto.trim().isEmpty) {
          return const CircleAvatar(
            radius: 28,
            child: Icon(Icons.inventory_2),
          );
        }

        try {
          final Uint8List bytes = base64Decode(base64Foto);

          return CircleAvatar(
            radius: 28,
            backgroundImage: MemoryImage(bytes),
          );
        } catch (_) {
          return const CircleAvatar(
            radius: 28,
            child: Icon(Icons.broken_image),
          );
        }
      },
    );
  }

  // ==========================================================
  // ITEM DA LISTA
  // ==========================================================

  /// Card de um produto na consulta.
  Widget itemProduto(Map produto) {
    final codigo = produto['codigo']?.toString() ?? '';
    final descricao = produto['descricao']?.toString() ?? '';
    final precoVenda = produto['preco_venda']?.toString() ?? '';
    final ativo = produto['ativo'];

    return Card(
      child: ListTile(
        leading: fotoProdutoRedonda(codigo),
        title: Text(
          descricao,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          'Código: $codigo | Preço: $precoVenda',
        ),
        trailing: Icon(
          ativo == 1 || ativo == '1' ? Icons.check_circle : Icons.cancel,
        ),
        onTap: () => abrirProduto(produto),
      ),
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consulta de Produtos'),
      ),
      body: Column(
        children: [
          // ==================================================
          // FILTROS
          // ==================================================
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: codigoController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Código',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => carregarProdutos(),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descricaoController,
                  decoration: const InputDecoration(
                    labelText: 'Descrição',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => carregarProdutos(),
                ),
                const SizedBox(height: 8),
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
          // LISTA
          // ==================================================
          Expanded(
            child: carregando
                ? const Center(child: CircularProgressIndicator())
                : produtos.isEmpty
                    ? const Center(
                        child: Text('Nenhum produto encontrado'),
                      )
                    : ListView.builder(
                        itemCount: produtos.length,
                        itemBuilder: (context, index) {
                          final produto = produtos[index] as Map;
                          return itemProduto(produto);
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
