import 'package:flutter/material.dart';

// Serviço central da API.
// Aqui ficam as chamadas HTTP para FastAPI:
// produtos, logística, país, listas de unidade, marca, NCM, etc.
import '../../../services/api_service.dart';

// Tela genérica de consulta/lupa.
// Neste arquivo está sendo usada para fornecedor FOR001.
import '../consultas/consulta_generica_screen.dart';

/// Tela de detalhe/cadastro de Produto.
///
/// Esta tela serve para:
/// - Consultar produto existente.
/// - Criar novo produto.
/// - Editar produto.
/// - Excluir produto.
/// - Editar dados principais.
/// - Editar logística.
/// - Editar dados do país.
/// - Futuramente editar fotos.
///
/// O código do produto vem por parâmetro.
/// Se `codigo` vier vazio, a tela entende que é um produto novo.
class ProdutoDetailScreen extends StatefulWidget {
  /// Código do produto.
  ///
  /// Quando vem vazio:
  /// - novo produto.
  ///
  /// Quando vem preenchido:
  /// - carrega produto existente.
  final String codigo;

  const ProdutoDetailScreen({
    super.key,
    required this.codigo,
  });

  @override
  State<ProdutoDetailScreen> createState() => _ProdutoDetailScreenState();
}

class _ProdutoDetailScreenState extends State<ProdutoDetailScreen> {
  // ==========================================================
  // MAPAS PRINCIPAIS CARREGADOS DA API
  // ==========================================================

  /// Dados principais do produto retornados pela API.
  ///
  /// Exemplo de campos esperados:
  /// - descricao
  /// - unidade
  /// - marca
  /// - ncm
  /// - codigo_barras
  /// - embalagem
  /// - custo
  /// - preco_venda
  /// - fornecedor
  Map<String, dynamic>? produto;

  /// Dados de logística retornados pela API.
  ///
  /// Exemplo:
  /// - altura
  /// - largura
  /// - profundidade
  /// - peso
  Map<String, dynamic>? logistica;

  // ==========================================================
  // ESTADO DA TELA
  // ==========================================================

  /// Controla o loading inicial da tela.
  /// Enquanto true, mostra CircularProgressIndicator.
  bool carregando = true;

  /// Controla se os campos podem ser alterados.
  ///
  /// false = somente leitura.
  /// true  = edição liberada.
  bool editando = false;

  /// Indica se é um produto novo.
  ///
  /// Se o código recebido vier vazio, a tela entra em modo cadastro.
  bool get novo => widget.codigo.trim().isEmpty;

  // ==========================================================
  // CONTROLLERS - ABA DADOS
  // ==========================================================

  /// Campo descrição do produto.
  /// Campo relacionado no Delphi/banco: PRO_DES / descrição principal.
  final descricaoController = TextEditingController();

  /// Este controller estava no código original.
  /// Atualmente a marca é controlada por `marcaSelecionada`.
  /// Mantido apenas para não quebrar caso você use depois.
  ///
  /// Se não for usado em nenhuma parte futura, pode remover.
  final marcaController = TextEditingController();

  /// Este controller estava no código original.
  /// Atualmente o NCM é controlado por `ncmSelecionado`.
  /// Mantido apenas para não quebrar caso você use depois.
  final ncmController = TextEditingController();

  /// Código de barras.
  /// Campo relacionado: PRO_CODBAR.
  final codigoBarrasController = TextEditingController();

  /// Embalagem.
  /// Campo relacionado: PRO_EMB.
  final embalagemController = TextEditingController();

  /// Custo / preço fornecedor.
  /// Campo relacionado: PRO_CUS.
  final custoController = TextEditingController();

  /// Preço de venda.
  /// Campo relacionado: PRO_VEN.
  final precoVendaController = TextEditingController();

  // ==========================================================
  // CONTROLLERS - ABA LOGÍSTICA
  // ==========================================================

  /// Altura do produto.
  final alturaController = TextEditingController();

  /// Largura do produto.
  final larguraController = TextEditingController();

  /// Profundidade do produto.
  final profundidadeController = TextEditingController();

  /// Peso do produto.
  final pesoController = TextEditingController();

  // ==========================================================
  // UNIDADE DO PRODUTO
  // Lookup tabela UNIDADE
  // Campo relacionado: PRO_UNI
  // ==========================================================

  /// Código da unidade selecionada no dropdown.
  int? unidadeSelecionada;

  /// Lista de unidades carregada da API.
  /// Esperado:
  /// [
  ///   {'codigo': 1, 'descricao': 'UN'},
  ///   ...
  /// ]
  List unidades = [];

  // ==========================================================
  // MARCA DO PRODUTO
  // Lookup tabela MARCA
  // Campo relacionado: PRO_MARCA
  // ==========================================================

  /// Código da marca selecionada.
  int? marcaSelecionada;

  /// Lista de marcas carregada da API.
  List marcas = [];

  // ==========================================================
  // SITUAÇÃO FISCAL
  // Campo relacionado ao produto país.
  //
  // G = Gravado
  // E = Isento
  // ==========================================================

  /// Situação fiscal selecionada.
  String situacao = 'G';

  // ==========================================================
  // PAÍS DO PRODUTO
  // Lookup tabela IBGE_PAIS
  // Campo relacionado: PRO_PAIS / produto país
  // ==========================================================

  /// Código do país selecionado no dropdown.
  ///
  /// IMPORTANTE:
  /// Antes havia um `paisController`, mas ele não estava ligado
  /// ao dropdown. Por isso foi removido.
  ///
  /// Agora a tela usa somente `paisSelecionado`.
  int? paisSelecionado;

  /// Lista de países carregada da API.
  List paises = [];

  // ==========================================================
  // NCM DO PRODUTO
  // Lookup tabela NCMS
  // Campo relacionado: PRO_CFI
  // ==========================================================

  /// Código NCM selecionado.
  ///
  /// É String porque NCM pode ter zeros à esquerda.
  String? ncmSelecionado;

  /// Lista de NCMs carregada da API.
  List ncms = [];

  // ==========================================================
  // FORNECEDOR
  // Consulta genérica FOR001
  // Campo relacionado: PRO_FOR
  // ==========================================================

  /// Código do fornecedor selecionado.
  int? fornecedorSelecionado;

  /// Nome/descrição do fornecedor selecionado.
  ///
  /// Observação:
  /// Ao carregar um produto existente, o código está sendo carregado,
  /// mas o nome pode ficar vazio se a API de produto não retornar
  /// a descrição do fornecedor.
  String fornecedorNome = '';

  // ==========================================================
  // CHECKBOXES / SWITCHES - ABA PAÍS
  // ==========================================================

  /// Produto consignado.
  bool consignado = false;

  /// Produto composto.
  bool composto = false;

  /// Permite estoque negativo.
  bool estoqueNegativo = false;

  /// Classificação de serviço.
  ///
  /// IMPORTANTE:
  /// O resumo anterior indicou para usar `classificacao_servico`.
  /// Não usar `servico_manutencao`.
  bool classificacaoServico = false;

  // ==========================================================
  // CICLO DE VIDA DA TELA
  // ==========================================================

  @override
  void initState() {
    super.initState();

    // Inicia carregamento das listas e dos dados do produto.
    iniciarTela();
  }

  /// Inicializa a tela.
  ///
  /// Ordem:
  /// 1. Carrega listas usadas em dropdowns.
  /// 2. Se for produto novo, libera edição.
  /// 3. Se for produto existente, carrega dados da API.
  Future<void> iniciarTela() async {
    await carregarUnidades();
    await carregarMarcas();
    await carregarPaises();
    await carregarNcms();

    if (novo) {
      // Valor padrão para embalagem em produto novo.
      embalagemController.text = '1';

      setState(() {
        carregando = false;
        editando = true;
      });
    } else {
      await carregarDados();
    }
  }

  // ==========================================================
  // CARREGAMENTO DE LISTAS / DROPDOWNS
  // ==========================================================

  /// Carrega lista de unidades.
  ///
  /// Utilizada no dropdown da aba Dados.
  Future<void> carregarUnidades() async {
    try {
      final lista = await ApiService.getUnidades();

      setState(() {
        unidades = lista;
      });
    } catch (e) {
      setState(() {
        unidades = [];
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  /// Carrega lista de marcas.
  ///
  /// Utilizada no dropdown da aba Dados.
  Future<void> carregarMarcas() async {
    try {
      final lista = await ApiService.getMarcas();

      setState(() {
        marcas = lista;
      });
    } catch (e) {
      setState(() {
        marcas = [];
      });
    }
  }

  /// Carrega lista de NCMs.
  ///
  /// Utilizada no dropdown da aba Dados.
  Future<void> carregarNcms() async {
    try {
      final lista = await ApiService.getNcms();

      setState(() {
        ncms = lista;
      });
    } catch (e) {
      setState(() {
        ncms = [];
      });
    }
  }

  /// Carrega lista de países.
  ///
  /// Utilizada no dropdown da aba País.
  Future<void> carregarPaises() async {
    try {
      final lista = await ApiService.getPaises();

      setState(() {
        paises = lista;
      });
    } catch (e) {
      setState(() {
        paises = [];
      });
    }
  }

  @override
  void dispose() {
    // Libera memória dos controllers quando a tela fecha.

    descricaoController.dispose();
    marcaController.dispose();
    ncmController.dispose();
    codigoBarrasController.dispose();
    embalagemController.dispose();
    custoController.dispose();
    precoVendaController.dispose();

    alturaController.dispose();
    larguraController.dispose();
    profundidadeController.dispose();
    pesoController.dispose();

    super.dispose();
  }

  // ==========================================================
  // CARREGAMENTO DO PRODUTO EXISTENTE
  // ==========================================================

  /// Carrega os dados completos do produto existente.
  ///
  /// Busca:
  /// - Dados principais do produto.
  /// - Dados de logística.
  /// - Dados de país.
  Future<void> carregarDados() async {
    try {
      final dadosProduto = await ApiService.getProduto(widget.codigo);

      final dadosLogistica = await ApiService.getProdutoLogistica(
        widget.codigo,
      );

      final dadosPais = await ApiService.getProdutoPais(
        widget.codigo,
      );

      // ======================================================
      // DADOS PRINCIPAIS
      // ======================================================

      descricaoController.text = dadosProduto['descricao']?.toString() ?? '';

      unidadeSelecionada = int.tryParse(
        dadosProduto['unidade']?.toString() ?? '',
      );

      marcaSelecionada = int.tryParse(
        dadosProduto['marca']?.toString() ?? '',
      );

      ncmSelecionado = dadosProduto['ncm']?.toString();

      codigoBarrasController.text =
          dadosProduto['codigo_barras']?.toString() ?? '';

      embalagemController.text = dadosProduto['embalagem']?.toString() ?? '';

      custoController.text = dadosProduto['custo']?.toString() ?? '';

      precoVendaController.text =
          dadosProduto['preco_venda']?.toString() ?? '';

      // Fornecedor.
      //
      // Aqui está carregando o código do fornecedor.
      // Se a API retornar fornecedor_nome, podemos preencher também.
      fornecedorSelecionado = int.tryParse(
        dadosProduto['fornecedor']?.toString() ?? '',
      );

      fornecedorNome = dadosProduto['fornecedor_nome']?.toString() ?? '';

      // ======================================================
      // LOGÍSTICA
      // ======================================================
      //
      // Primeiro tenta pegar da tabela/endpoint de logística.
      // Se não vier, usa fallback dos dados principais do produto.

      alturaController.text = dadosLogistica?['altura']?.toString() ??
          dadosProduto['altura']?.toString() ??
          '';

      larguraController.text = dadosLogistica?['largura']?.toString() ??
          dadosProduto['largura']?.toString() ??
          '';

      profundidadeController.text =
          dadosLogistica?['profundidade']?.toString() ??
              dadosProduto['profundidade']?.toString() ??
              '';

      pesoController.text = dadosLogistica?['peso']?.toString() ??
          dadosProduto['peso_bruto']?.toString() ??
          '';

      // ======================================================
      // PRODUTO PAÍS
      // ======================================================
      //
      // `dadosPais` é Map<String, dynamic>?.
      // Pode vir null caso ainda não exista cadastro de país
      // para este produto.

      paisSelecionado = int.tryParse(
        dadosPais?['pais']?.toString() ?? '',
      );

      situacao = dadosPais?['situacao']?.toString() ?? 'G';

      consignado = _valorBancoParaBool(dadosPais?['consignado']);
      composto = _valorBancoParaBool(dadosPais?['composto']);
      estoqueNegativo = _valorBancoParaBool(dadosPais?['estoque_negativo']);
      classificacaoServico = _valorBancoParaBool(
        dadosPais?['classificacao_servico'],
      );

      setState(() {
        produto = dadosProduto;
        logistica = dadosLogistica;
        carregando = false;
      });
    } catch (e) {
      setState(() => carregando = false);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  // ==========================================================
  // FUNÇÕES AUXILIARES
  // ==========================================================

  /// Converte texto digitado para double.
  ///
  /// Aceita:
  /// - 10.50
  /// - 10,50
  ///
  /// Retorna null se não conseguir converter.
  double? numero(String valor) {
    return double.tryParse(
      valor.trim().replaceAll(',', '.'),
    );
  }

  /// Converte valores vindos do banco/API para bool.
  ///
  /// Aceita:
  /// - 1
  /// - '1'
  /// - true
  /// - 'true'
  /// - 'S'
  ///
  /// Qualquer outro valor será false.
  bool _valorBancoParaBool(dynamic valor) {
    if (valor == null) return false;

    final texto = valor.toString().trim().toUpperCase();

    return texto == '1' || texto == 'TRUE' || texto == 'S';
  }

  // ==========================================================
  // WIDGET GENÉRICO PARA CAMPO TEXTO
  // ==========================================================

  /// Campo de texto usado em várias abas.
  ///
  /// Quando `editando` é false:
  /// - campo fica somente leitura.
  ///
  /// Quando `editando` é true:
  /// - campo pode ser alterado.
  Widget campoEditavel(
    String titulo,
    TextEditingController controller, {
    TextInputType? teclado,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        readOnly: !editando,
        keyboardType: teclado,
        decoration: InputDecoration(
          labelText: titulo,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  // ==========================================================
  // CAMPO UNIDADE
  // ==========================================================

  /// Dropdown de unidades.
  ///
  /// Origem: ApiService.getUnidades().
  Widget campoUnidade() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<int>(
        value: unidadeSelecionada,
        decoration: const InputDecoration(
          labelText: 'Unidade',
          border: OutlineInputBorder(),
        ),
        items: unidades.map<DropdownMenuItem<int>>((u) {
          final codigo = int.tryParse(u['codigo'].toString());

          return DropdownMenuItem<int>(
            value: codigo,
            child: Text(u['descricao']?.toString() ?? ''),
          );
        }).toList(),
        onChanged: editando
            ? (v) {
                setState(() {
                  unidadeSelecionada = v;
                });
              }
            : null,
      ),
    );
  }

  // ==========================================================
  // CAMPO MARCA
  // ==========================================================

  /// Dropdown de marcas.
  ///
  /// Origem: ApiService.getMarcas().
  Widget campoMarca() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<int>(
        value: marcaSelecionada,
        decoration: const InputDecoration(
          labelText: 'Marca',
          border: OutlineInputBorder(),
        ),
        items: marcas.map<DropdownMenuItem<int>>((m) {
          final codigo = int.tryParse(
            m['codigo'].toString(),
          );

          return DropdownMenuItem<int>(
            value: codigo,
            child: Text(
              m['descricao']?.toString() ?? '',
            ),
          );
        }).toList(),
        onChanged: editando
            ? (v) {
                setState(() {
                  marcaSelecionada = v;
                });
              }
            : null,
      ),
    );
  }

  // ==========================================================
  // CAMPO PAÍS
  // ==========================================================

  /// Dropdown de países.
  ///
  /// Origem: ApiService.getPaises().
  ///
  /// IMPORTANTE:
  /// Este campo controla `paisSelecionado`.
  /// Por isso, ao salvar, deve usar `paisSelecionado`.
  Widget campoPais() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<int>(
        value: paisSelecionado,
        decoration: const InputDecoration(
          labelText: 'País',
          border: OutlineInputBorder(),
        ),
        items: paises.map<DropdownMenuItem<int>>((p) {
          return DropdownMenuItem<int>(
            value: int.tryParse(
              p['codigo'].toString(),
            ),
            child: Text(
              p['descricao'].toString(),
            ),
          );
        }).toList(),
        onChanged: editando
            ? (v) {
                setState(() {
                  paisSelecionado = v;
                });
              }
            : null,
      ),
    );
  }

  // ==========================================================
  // CAMPO NCM
  // ==========================================================

  /// Dropdown de NCM.
  ///
  /// Origem: ApiService.getNcms().
  ///
  /// NCM é String para preservar zeros à esquerda.
  Widget campoNcm() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<String>(
        value: ncmSelecionado,
        decoration: const InputDecoration(
          labelText: 'NCM',
          border: OutlineInputBorder(),
        ),
        items: ncms.map<DropdownMenuItem<String>>((n) {
          return DropdownMenuItem<String>(
            value: n['codigo']?.toString(),
            child: Text(
              '${n['codigo']} - ${n['descricao']}',
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: editando
            ? (v) {
                setState(() {
                  ncmSelecionado = v;
                });
              }
            : null,
      ),
    );
  }

  // ==========================================================
  // CAMPO FORNECEDOR
  // ==========================================================

  /// Consulta de fornecedor usando ConsultaGenericaScreen.
  ///
  /// Código da consulta: FOR001.
  ///
  /// Retorno esperado:
  /// {
  ///   'codigo': '...',
  ///   'descricao': '...'
  /// }
  Widget campoFornecedor() {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.business),
        title: Text(
          fornecedorNome.isEmpty ? 'Selecionar fornecedor' : fornecedorNome,
        ),
        subtitle: Text(
          fornecedorSelecionado?.toString() ?? '',
        ),
        trailing: const Icon(Icons.search),
        onTap: !editando
            ? null
            : () async {
                final retorno = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ConsultaGenericaScreen(
                      codigoConsulta: 'FOR001',
                      titulo: 'Consulta de Fornecedores',
                    ),
                  ),
                );

                if (retorno != null) {
                  setState(() {
                    fornecedorSelecionado =
                        int.tryParse(retorno['codigo'].toString());

                    fornecedorNome = retorno['descricao']?.toString() ?? '';
                  });
                }
              },
      ),
    );
  }

  // ==========================================================
  // CAMPO SITUAÇÃO FISCAL
  // ==========================================================

  /// Dropdown da situação fiscal.
  ///
  /// G = Gravado.
  /// E = Isento.
  Widget campoSituacaoFiscal() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<String>(
        value: situacao,
        decoration: const InputDecoration(
          labelText: 'Situação Fiscal',
          border: OutlineInputBorder(),
        ),
        items: const [
          DropdownMenuItem(
            value: 'G',
            child: Text('Gravado'),
          ),
          DropdownMenuItem(
            value: 'E',
            child: Text('Isento'),
          ),
        ],
        onChanged: editando
            ? (v) {
                setState(() {
                  situacao = v ?? 'G';
                });
              }
            : null,
      ),
    );
  }

  // ==========================================================
  // SALVAR PRODUTO
  // ==========================================================

  /// Salva produto novo ou atualiza produto existente.
  ///
  /// Se for novo:
  /// - cria produto.
  /// - salva logística.
  /// - salva produto país.
  ///
  /// Se for existente:
  /// - atualiza produto.
  /// - salva logística.
  /// - salva produto país.
  Future<void> salvarProduto() async {
    try {
      // ======================================================
      // DADOS PRINCIPAIS PARA PRODUTO
      // ======================================================

      final dados = {
        'descricao': descricaoController.text.trim(),
        'unidade': unidadeSelecionada,
        'marca': marcaSelecionada,
        'ncm': ncmSelecionado,
        'codigo_barras': codigoBarrasController.text.trim(),
        'embalagem': numero(embalagemController.text) ?? 1,
        'custo': numero(custoController.text),
        'preco_venda': numero(precoVendaController.text),
        'altura': numero(alturaController.text),
        'largura': numero(larguraController.text),
        'profundidade': numero(profundidadeController.text),
        'peso_bruto': numero(pesoController.text),
        'fornecedor': fornecedorSelecionado,
      };

      // ======================================================
      // DADOS DE LOGÍSTICA
      // ======================================================

      final dadosLogistica = {
        'altura': numero(alturaController.text),
        'largura': numero(larguraController.text),
        'profundidade': numero(profundidadeController.text),
        'peso': numero(pesoController.text),
        'tipo': '00',
      };

      // ======================================================
      // DADOS DE PRODUTO PAÍS
      // ======================================================
      //
      // IMPORTANTE:
      // Aqui foi corrigido.
      //
      // Antes, na atualização, estava usando:
      // int.tryParse(paisController.text.trim()) ?? 1
      //
      // Isso estava errado porque `paisController` não estava ligado
      // ao dropdown de país.
      //
      // Agora usa sempre `paisSelecionado`.

      final dadosProdutoPais = {
        'pais': paisSelecionado,
        'situacao': situacao,
        'consignado': consignado ? 1 : 0,
        'composto': composto ? 1 : 0,
        'estoque_negativo': estoqueNegativo ? 1 : 0,
        'classificacao_servico': classificacaoServico ? 1 : 0,
      };

      // ======================================================
      // PRODUTO NOVO
      // ======================================================

      if (novo) {
        final retorno = await ApiService.criarProduto(dados);
        final codigoNovo = retorno['codigo'].toString();

        await ApiService.salvarProdutoLogistica(
          codigoNovo,
          dadosLogistica,
        );

        await ApiService.salvarProdutoPais(
          codigoNovo,
          dadosProdutoPais,
        );

        if (!mounted) return;

        Navigator.pop(context, true);
        return;
      }

      // ======================================================
      // PRODUTO EXISTENTE
      // ======================================================

      await ApiService.atualizarProduto(
        widget.codigo,
        dados,
      );

      await ApiService.salvarProdutoLogistica(
        widget.codigo,
        dadosLogistica,
      );

      await ApiService.salvarProdutoPais(
        widget.codigo,
        dadosProdutoPais,
      );

      // Recarrega os dados para garantir que a tela fique igual ao banco.
      await carregarDados();

      setState(() {
        editando = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produto atualizado com sucesso')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  // ==========================================================
  // EXCLUIR PRODUTO
  // ==========================================================

  /// Exclui produto depois de confirmação do usuário.
  Future<void> excluirProduto() async {
    final confirma = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir produto'),
        content: const Text('Deseja realmente excluir este produto?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Não'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sim'),
          ),
        ],
      ),
    );

    if (confirma != true) return;

    await ApiService.excluirProduto(widget.codigo);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Produto excluído com sucesso')),
    );

    Navigator.pop(context, true);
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
        title: Text(novo ? 'Novo Produto' : 'Produto ${widget.codigo}'),
        actions: [
          // Botão editar.
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              setState(() {
                editando = true;
              });
            },
          ),

          // Botão salvar.
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: editando ? salvarProduto : null,
          ),

          // Botão excluir.
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: novo ? null : excluirProduto,
          ),
        ],
      ),

      // ======================================================
      // BODY
      // ======================================================
      body: carregando
          ? const Center(child: CircularProgressIndicator())
          : DefaultTabController(
              length: 4,
              child: Column(
                children: [
                  // Abas principais da tela.
                  const TabBar(
                    tabs: [
                      Tab(text: 'Dados'),
                      Tab(text: 'Logística'),
                      Tab(text: 'Fotos'),
                      Tab(text: 'País'),
                    ],
                  ),

                  Expanded(
                    child: TabBarView(
                      children: [
                        // ======================================
                        // ABA DADOS
                        // ======================================
                        ListView(
                          padding: const EdgeInsets.all(12),
                          children: [
                            campoEditavel(
                              'Descrição',
                              descricaoController,
                            ),
                            campoUnidade(),
                            campoMarca(),
                            campoNcm(),
                            campoFornecedor(),
                            campoEditavel(
                              'Código de barras',
                              codigoBarrasController,
                            ),
                            campoEditavel(
                              'Embalagem',
                              embalagemController,
                              teclado: TextInputType.number,
                            ),
                            campoEditavel(
                              'Custo',
                              custoController,
                              teclado: TextInputType.number,
                            ),
                            campoEditavel(
                              'Preço venda',
                              precoVendaController,
                              teclado: TextInputType.number,
                            ),
                          ],
                        ),

                        // ======================================
                        // ABA LOGÍSTICA
                        // ======================================
                        ListView(
                          padding: const EdgeInsets.all(12),
                          children: [
                            campoEditavel(
                              'Altura',
                              alturaController,
                              teclado: TextInputType.number,
                            ),
                            campoEditavel(
                              'Largura',
                              larguraController,
                              teclado: TextInputType.number,
                            ),
                            campoEditavel(
                              'Profundidade',
                              profundidadeController,
                              teclado: TextInputType.number,
                            ),
                            campoEditavel(
                              'Peso',
                              pesoController,
                              teclado: TextInputType.number,
                            ),
                          ],
                        ),

                        // ======================================
                        // ABA FOTOS
                        // ======================================
                        //
                        // Por enquanto está apenas reservado.
                        // Próximo passo futuro:
                        // - carregar fotos do produto.
                        // - câmera.
                        // - galeria.
                        // - upload para API.
                        ListView(
                          padding: const EdgeInsets.all(12),
                          children: const [
                            Text('Imagens do Produto'),
                          ],
                        ),

                        // ======================================
                        // ABA PAÍS
                        // ======================================
                        ListView(
                          padding: const EdgeInsets.all(12),
                          children: [
                            campoPais(),
                            campoSituacaoFiscal(),

                            SwitchListTile(
                              title: const Text('Consignado'),
                              value: consignado,
                              onChanged: editando
                                  ? (v) {
                                      setState(() {
                                        consignado = v;
                                      });
                                    }
                                  : null,
                            ),

                            SwitchListTile(
                              title: const Text('Composto'),
                              value: composto,
                              onChanged: editando
                                  ? (v) {
                                      setState(() {
                                        composto = v;
                                      });
                                    }
                                  : null,
                            ),

                            SwitchListTile(
                              title:
                                  const Text('Permite Estoque Negativo'),
                              value: estoqueNegativo,
                              onChanged: editando
                                  ? (v) {
                                      setState(() {
                                        estoqueNegativo = v;
                                      });
                                    }
                                  : null,
                            ),

                            SwitchListTile(
                              title:
                                  const Text('Classificação Serviço'),
                              value: classificacaoServico,
                              onChanged: editando
                                  ? (v) {
                                      setState(() {
                                        classificacaoServico = v;
                                      });
                                    }
                                  : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
