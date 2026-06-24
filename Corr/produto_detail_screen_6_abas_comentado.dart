import 'package:flutter/material.dart';

// Serviço central da API.
// Aqui ficam as chamadas HTTP para FastAPI.
import '../../../services/api_service.dart';

// Tela genérica de consulta/lupa.
// Usada neste arquivo para fornecedor FOR001.
import '../consultas/consulta_generica_screen.dart';

/// Tela de manutenção do produto.
///
/// Esta tela representa a aba "Manutenção" do Delphi.
///
/// Estrutura igual ao Delphi:
/// - Dados
/// - Logística
/// - Movimentos
/// - Ligação de produtos
/// - Ficha de produto
/// - Fotos
class ProdutoDetailScreen extends StatefulWidget {
  /// Código do produto.
  ///
  /// Se vier vazio, a tela abre em modo "Novo".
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
  // DADOS CARREGADOS DA API
  // ==========================================================

  /// Dados principais do produto.
  Map<String, dynamic>? produto;

  /// Dados de logística do produto.
  Map<String, dynamic>? logistica;

  // ==========================================================
  // ESTADO DA TELA
  // ==========================================================

  /// Mostra carregamento inicial.
  bool carregando = true;

  /// Controla se os campos estão liberados para alteração.
  bool editando = false;

  /// Produto novo quando o código vem vazio.
  bool get novo => widget.codigo.trim().isEmpty;

  // ==========================================================
  // CONTROLLERS - ABA DADOS
  // ==========================================================

  /// Descrição principal do produto.
  final descricaoController = TextEditingController();

  /// Descrição em inglês.
  /// Campo lembrado do resumo: PRO_DESING.
  final descricaoInglesController = TextEditingController();

  /// Descrição curta.
  /// Campo lembrado do resumo: PRO_DESPALM.
  final descricaoCurtaController = TextEditingController();

  /// Código de barras.
  /// Campo: PRO_CODBAR.
  final codigoBarrasController = TextEditingController();

  /// Embalagem.
  /// Campo: PRO_EMB.
  final embalagemController = TextEditingController();

  /// Equivalência.
  /// No Delphi aparece na aba Dados.
  final equivalenciaController = TextEditingController();

  /// Custo / preço fornecedor.
  /// Campo: PRO_CUS.
  final custoController = TextEditingController();

  /// Preço de venda.
  /// Campo: PRO_VEN.
  final precoVendaController = TextEditingController();

  /// Imposto / IMP.
  final impController = TextEditingController();

  /// Percentual gravado.
  final percentualGravadoController = TextEditingController();

  /// Percentual grupo regra.
  final percentualGrupoRegraController = TextEditingController();

  /// Referência.
  final referenciaController = TextEditingController();

  /// Descrição WEB.
  final descricaoWebController = TextEditingController();

  // ==========================================================
  // CONTROLLERS - ABA LOGÍSTICA
  // ==========================================================

  /// Altura.
  final alturaController = TextEditingController();

  /// Largura / largo.
  final larguraController = TextEditingController();

  /// Profundidade.
  final profundidadeController = TextEditingController();

  /// Peso bruto.
  final pesoController = TextEditingController();

  /// Peso líquido.
  final pesoLiquidoController = TextEditingController();

  /// Grupo.
  final grupoController = TextEditingController();

  /// Descrição do grupo.
  final grupoDescricaoController = TextEditingController();

  /// Subgrupo.
  final subGrupoController = TextEditingController();

  /// Descrição do subgrupo.
  final subGrupoDescricaoController = TextEditingController();

  /// Classe.
  final classeController = TextEditingController();

  /// Descrição da classe.
  final classeDescricaoController = TextEditingController();

  /// Subclasse.
  final subClasseController = TextEditingController();

  /// Descrição da subclasse.
  final subClasseDescricaoController = TextEditingController();

  // ==========================================================
  // CAMPOS DE LOOKUP / DROPDOWN
  // ==========================================================

  /// Unidade selecionada.
  int? unidadeSelecionada;

  /// Lista de unidades.
  List unidades = [];

  /// Marca selecionada.
  int? marcaSelecionada;

  /// Lista de marcas.
  List marcas = [];

  /// País selecionado.
  int? paisSelecionado;

  /// Lista de países.
  List paises = [];

  /// NCM selecionado.
  ///
  /// String para preservar zeros à esquerda.
  String? ncmSelecionado;

  /// Lista de NCMs.
  List ncms = [];

  /// Fornecedor selecionado.
  int? fornecedorSelecionado;

  /// Nome do fornecedor.
  String fornecedorNome = '';

  // ==========================================================
  // SITUAÇÃO FISCAL / IVA
  // ==========================================================

  /// Situação fiscal.
  ///
  /// G = Gravado.
  /// E = Isento.
  String situacao = 'G';

  /// Campo Reg da área IVA.
  bool reg = false;

  // ==========================================================
  // DEFINIÇÕES - ABA DADOS
  // ==========================================================

  /// Produto ativo.
  bool ativo = true;

  /// Produto composto.
  bool composto = false;

  /// Matéria prima.
  bool materiaPrima = false;

  /// Produção.
  bool producao = false;

  /// Permite estoque negativo.
  bool estoqueNegativo = false;

  /// Serviço.
  bool servico = false;

  /// Produto WEB.
  bool web = false;

  /// Peça.
  bool peca = false;

  /// Produto consignado.
  bool consignado = false;

  /// Classificação serviço.
  ///
  /// Usar `classificacao_servico`.
  /// Não usar `servico_manutencao`.
  bool classificacaoServico = false;

  // ==========================================================
  // ATIVAÇÕES - ABA DADOS
  // ==========================================================

  /// Produto local desabilitado.
  bool produtoLocalDesabilitado = false;

  /// Inabilitado para compras em POS.
  bool inabilitadoComprasPos = false;

  /// Inabilitado para compra.
  bool inabilitadoCompra = false;

  // ==========================================================
  // CLASSIFICAÇÃO DE PEÇAS PARA SERVIÇO
  // ==========================================================

  /// Manual ou Elétrico.
  ///
  /// M = Manual.
  /// E = Elétrico.
  String classificacaoPecaServico = 'M';

  // ==========================================================
  // CICLO DE VIDA
  // ==========================================================

  @override
  void initState() {
    super.initState();
    iniciarTela();
  }

  /// Carrega listas e depois os dados do produto.
  Future<void> iniciarTela() async {
    await carregarUnidades();
    await carregarMarcas();
    await carregarPaises();
    await carregarNcms();

    if (novo) {
      embalagemController.text = '1';

      setState(() {
        carregando = false;
        editando = true;
      });
    } else {
      await carregarDados();
    }
  }

  @override
  void dispose() {
    // Aba Dados.
    descricaoController.dispose();
    descricaoInglesController.dispose();
    descricaoCurtaController.dispose();
    codigoBarrasController.dispose();
    embalagemController.dispose();
    equivalenciaController.dispose();
    custoController.dispose();
    precoVendaController.dispose();
    impController.dispose();
    percentualGravadoController.dispose();
    percentualGrupoRegraController.dispose();
    referenciaController.dispose();
    descricaoWebController.dispose();

    // Aba Logística.
    alturaController.dispose();
    larguraController.dispose();
    profundidadeController.dispose();
    pesoController.dispose();
    pesoLiquidoController.dispose();
    grupoController.dispose();
    grupoDescricaoController.dispose();
    subGrupoController.dispose();
    subGrupoDescricaoController.dispose();
    classeController.dispose();
    classeDescricaoController.dispose();
    subClasseController.dispose();
    subClasseDescricaoController.dispose();

    super.dispose();
  }

  // ==========================================================
  // CARREGAMENTO DAS LISTAS
  // ==========================================================

  Future<void> carregarUnidades() async {
    try {
      final lista = await ApiService.getUnidades();
      if (!mounted) return;
      setState(() => unidades = lista);
    } catch (_) {
      if (!mounted) return;
      setState(() => unidades = []);
    }
  }

  Future<void> carregarMarcas() async {
    try {
      final lista = await ApiService.getMarcas();
      if (!mounted) return;
      setState(() => marcas = lista);
    } catch (_) {
      if (!mounted) return;
      setState(() => marcas = []);
    }
  }

  Future<void> carregarPaises() async {
    try {
      final lista = await ApiService.getPaises();
      if (!mounted) return;
      setState(() => paises = lista);
    } catch (_) {
      if (!mounted) return;
      setState(() => paises = []);
    }
  }

  Future<void> carregarNcms() async {
    try {
      final lista = await ApiService.getNcms();
      if (!mounted) return;
      setState(() => ncms = lista);
    } catch (_) {
      if (!mounted) return;
      setState(() => ncms = []);
    }
  }

  // ==========================================================
  // CARREGAMENTO DO PRODUTO
  // ==========================================================

  Future<void> carregarDados() async {
    try {
      final dadosProduto = await ApiService.getProduto(widget.codigo);
      final dadosLogistica = await ApiService.getProdutoLogistica(widget.codigo);
      final dadosPais = await ApiService.getProdutoPais(widget.codigo);

      // ======================================================
      // ABA DADOS - DADOS PRINCIPAIS
      // ======================================================

      descricaoController.text = dadosProduto['descricao']?.toString() ?? '';
      descricaoInglesController.text =
          dadosProduto['descricao_ingles']?.toString() ?? '';
      descricaoCurtaController.text =
          dadosProduto['descricao_curta']?.toString() ?? '';
      codigoBarrasController.text =
          dadosProduto['codigo_barras']?.toString() ?? '';
      embalagemController.text = dadosProduto['embalagem']?.toString() ?? '';
      equivalenciaController.text =
          dadosProduto['equivalencia']?.toString() ?? '';
      custoController.text = dadosProduto['custo']?.toString() ?? '';
      precoVendaController.text =
          dadosProduto['preco_venda']?.toString() ?? '';
      referenciaController.text =
          dadosProduto['referencia']?.toString() ?? '';
      descricaoWebController.text =
          dadosProduto['descricao_web']?.toString() ??
              dadosProduto['descricao']?.toString() ??
              '';

      unidadeSelecionada = int.tryParse(
        dadosProduto['unidade']?.toString() ?? '',
      );

      marcaSelecionada = int.tryParse(
        dadosProduto['marca']?.toString() ?? '',
      );

      ncmSelecionado = dadosProduto['ncm']?.toString();

      fornecedorSelecionado = int.tryParse(
        dadosProduto['fornecedor']?.toString() ?? '',
      );

      fornecedorNome = dadosProduto['fornecedor_nome']?.toString() ?? '';

      // Definições principais.
      ativo = _valorBancoParaBool(dadosProduto['ativo'] ?? 1);
      materiaPrima = _valorBancoParaBool(dadosProduto['materia_prima']);
      producao = _valorBancoParaBool(dadosProduto['producao']);
      servico = _valorBancoParaBool(dadosProduto['servico']);
      web = _valorBancoParaBool(dadosProduto['web']);
      peca = _valorBancoParaBool(dadosProduto['peca']);

      // ======================================================
      // ABA LOGÍSTICA
      // ======================================================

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

      pesoLiquidoController.text =
          dadosLogistica?['peso_liquido']?.toString() ??
              dadosProduto['peso_liquido']?.toString() ??
              '';

      grupoController.text =
          dadosLogistica?['grupo']?.toString() ??
              dadosProduto['grupo']?.toString() ??
              '';
      grupoDescricaoController.text =
          dadosLogistica?['grupo_descricao']?.toString() ??
              dadosProduto['grupo_descricao']?.toString() ??
              '';

      subGrupoController.text =
          dadosLogistica?['subgrupo']?.toString() ??
              dadosProduto['subgrupo']?.toString() ??
              '';
      subGrupoDescricaoController.text =
          dadosLogistica?['subgrupo_descricao']?.toString() ??
              dadosProduto['subgrupo_descricao']?.toString() ??
              '';

      classeController.text =
          dadosLogistica?['classe']?.toString() ??
              dadosProduto['classe']?.toString() ??
              '';
      classeDescricaoController.text =
          dadosLogistica?['classe_descricao']?.toString() ??
              dadosProduto['classe_descricao']?.toString() ??
              '';

      subClasseController.text =
          dadosLogistica?['subclasse']?.toString() ??
              dadosProduto['subclasse']?.toString() ??
              '';
      subClasseDescricaoController.text =
          dadosLogistica?['subclasse_descricao']?.toString() ??
              dadosProduto['subclasse_descricao']?.toString() ??
              '';

      // ======================================================
      // PRODUTO PAÍS / IVA
      // ======================================================

      paisSelecionado = int.tryParse(dadosPais?['pais']?.toString() ?? '');

      situacao = dadosPais?['situacao']?.toString() ?? 'G';

      consignado = _valorBancoParaBool(dadosPais?['consignado']);
      composto = _valorBancoParaBool(dadosPais?['composto']);
      estoqueNegativo = _valorBancoParaBool(dadosPais?['estoque_negativo']);
      classificacaoServico =
          _valorBancoParaBool(dadosPais?['classificacao_servico']);

      impController.text = dadosPais?['imp']?.toString() ?? '';
      percentualGravadoController.text =
          dadosPais?['percentual_gravado']?.toString() ?? '';
      percentualGrupoRegraController.text =
          dadosPais?['percentual_grupo_regra']?.toString() ?? '';
      reg = _valorBancoParaBool(dadosPais?['reg']);

      if (!mounted) return;

      setState(() {
        produto = dadosProduto;
        logistica = dadosLogistica;
        carregando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => carregando = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  // ==========================================================
  // FUNÇÕES AUXILIARES
  // ==========================================================

  double? numero(String valor) {
    return double.tryParse(valor.trim().replaceAll(',', '.'));
  }

  bool _valorBancoParaBool(dynamic valor) {
    if (valor == null) return false;

    final texto = valor.toString().trim().toUpperCase();

    return texto == '1' || texto == 'TRUE' || texto == 'S';
  }

  int _boolParaBanco(bool valor) {
    return valor ? 1 : 0;
  }

  // ==========================================================
  // WIDGETS GENÉRICOS
  // ==========================================================

  Widget campoEditavel(
    String titulo,
    TextEditingController controller, {
    TextInputType? teclado,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        readOnly: !editando,
        keyboardType: teclado,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: titulo,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget tituloGrupo(String titulo) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(
        titulo,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget linhaDoisCampos(Widget esquerda, Widget direita) {
    return Row(
      children: [
        Expanded(child: esquerda),
        const SizedBox(width: 8),
        Expanded(child: direita),
      ],
    );
  }

  // ==========================================================
  // CAMPOS LOOKUP
  // ==========================================================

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
        onChanged:
            editando ? (v) => setState(() => unidadeSelecionada = v) : null,
      ),
    );
  }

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
          final codigo = int.tryParse(m['codigo'].toString());

          return DropdownMenuItem<int>(
            value: codigo,
            child: Text(m['descricao']?.toString() ?? ''),
          );
        }).toList(),
        onChanged:
            editando ? (v) => setState(() => marcaSelecionada = v) : null,
      ),
    );
  }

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
            value: int.tryParse(p['codigo'].toString()),
            child: Text(p['descricao']?.toString() ?? ''),
          );
        }).toList(),
        onChanged:
            editando ? (v) => setState(() => paisSelecionado = v) : null,
      ),
    );
  }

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
        onChanged:
            editando ? (v) => setState(() => ncmSelecionado = v) : null,
      ),
    );
  }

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
  // ABA DADOS
  // ==========================================================

  Widget abaDados() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        tituloGrupo('Dados del producto'),

        campoEditavel('Descrição do produto', descricaoController),

        campoEditavel('Descrição em inglês', descricaoInglesController),

        linhaDoisCampos(
          campoEditavel('Descrição curta', descricaoCurtaController),
          campoUnidade(),
        ),

        linhaDoisCampos(
          campoMarca(),
          campoPais(),
        ),

        tituloGrupo('IVA'),

        campoSituacaoFiscal(),

        linhaDoisCampos(
          campoEditavel(
            'IMP.',
            impController,
            teclado: TextInputType.number,
          ),
          campoEditavel(
            '% Gr',
            percentualGravadoController,
            teclado: TextInputType.number,
          ),
        ),

        CheckboxListTile(
          title: const Text('Reg'),
          value: reg,
          onChanged: editando ? (v) => setState(() => reg = v ?? false) : null,
        ),

        campoEditavel(
          '% Gr reg',
          percentualGrupoRegraController,
          teclado: TextInputType.number,
        ),

        campoNcm(),

        campoEditavel('Código de barras', codigoBarrasController),

        linhaDoisCampos(
          campoEditavel(
            'Embalagem',
            embalagemController,
            teclado: TextInputType.number,
          ),
          campoEditavel('Equivalência', equivalenciaController),
        ),

        tituloGrupo('Dados do provedor'),

        campoFornecedor(),

        campoEditavel(
          'Preço fornecedor',
          custoController,
          teclado: TextInputType.number,
        ),

        campoEditavel(
          'Preço venda',
          precoVendaController,
          teclado: TextInputType.number,
        ),

        tituloGrupo('Definições'),

        CheckboxListTile(
          title: const Text('Ativo'),
          value: ativo,
          onChanged:
              editando ? (v) => setState(() => ativo = v ?? true) : null,
        ),
        CheckboxListTile(
          title: const Text('Composto'),
          value: composto,
          onChanged:
              editando ? (v) => setState(() => composto = v ?? false) : null,
        ),
        CheckboxListTile(
          title: const Text('Matéria prima'),
          value: materiaPrima,
          onChanged: editando
              ? (v) => setState(() => materiaPrima = v ?? false)
              : null,
        ),
        CheckboxListTile(
          title: const Text('Produção'),
          value: producao,
          onChanged:
              editando ? (v) => setState(() => producao = v ?? false) : null,
        ),
        CheckboxListTile(
          title: const Text('Permite estoque negativo'),
          value: estoqueNegativo,
          onChanged: editando
              ? (v) => setState(() => estoqueNegativo = v ?? false)
              : null,
        ),
        CheckboxListTile(
          title: const Text('Serviço'),
          value: servico,
          onChanged:
              editando ? (v) => setState(() => servico = v ?? false) : null,
        ),
        CheckboxListTile(
          title: const Text('WEB'),
          value: web,
          onChanged: editando ? (v) => setState(() => web = v ?? false) : null,
        ),
        CheckboxListTile(
          title: const Text('Peça'),
          value: peca,
          onChanged: editando ? (v) => setState(() => peca = v ?? false) : null,
        ),
        CheckboxListTile(
          title: const Text('Consignado'),
          value: consignado,
          onChanged: editando
              ? (v) => setState(() => consignado = v ?? false)
              : null,
        ),
        CheckboxListTile(
          title: const Text('Classificação Serviço'),
          value: classificacaoServico,
          onChanged: editando
              ? (v) => setState(() => classificacaoServico = v ?? false)
              : null,
        ),

        tituloGrupo('Ativações'),

        CheckboxListTile(
          title: const Text('Produto local desabilitado'),
          value: produtoLocalDesabilitado,
          onChanged: editando
              ? (v) => setState(() => produtoLocalDesabilitado = v ?? false)
              : null,
        ),
        CheckboxListTile(
          title: const Text('Inabilitado para compras em POS'),
          value: inabilitadoComprasPos,
          onChanged: editando
              ? (v) => setState(() => inabilitadoComprasPos = v ?? false)
              : null,
        ),
        CheckboxListTile(
          title: const Text('Inabilitado para compra'),
          value: inabilitadoCompra,
          onChanged: editando
              ? (v) => setState(() => inabilitadoCompra = v ?? false)
              : null,
        ),

        tituloGrupo('Classificação de peças para serviço'),

        RadioListTile<String>(
          title: const Text('Manual'),
          value: 'M',
          groupValue: classificacaoPecaServico,
          onChanged: editando
              ? (v) => setState(() => classificacaoPecaServico = v ?? 'M')
              : null,
        ),
        RadioListTile<String>(
          title: const Text('Elétrico'),
          value: 'E',
          groupValue: classificacaoPecaServico,
          onChanged: editando
              ? (v) => setState(() => classificacaoPecaServico = v ?? 'E')
              : null,
        ),

        campoEditavel('Referência', referenciaController),

        campoEditavel(
          'Descrição WEB',
          descricaoWebController,
          maxLines: 2,
        ),
      ],
    );
  }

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
          DropdownMenuItem(value: 'G', child: Text('Gravado')),
          DropdownMenuItem(value: 'E', child: Text('Isento')),
        ],
        onChanged:
            editando ? (v) => setState(() => situacao = v ?? 'G') : null,
      ),
    );
  }

  // ==========================================================
  // ABA LOGÍSTICA
  // ==========================================================

  Widget abaLogistica() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        tituloGrupo('Dados de embalagem'),

        linhaDoisCampos(
          campoEditavel('Altura', alturaController, teclado: TextInputType.number),
          campoEditavel('Largo', larguraController, teclado: TextInputType.number),
        ),

        linhaDoisCampos(
          campoEditavel(
            'Profundidade',
            profundidadeController,
            teclado: TextInputType.number,
          ),
          campoEditavel(
            'Peso bruto',
            pesoController,
            teclado: TextInputType.number,
          ),
        ),

        campoEditavel(
          'Peso líquido',
          pesoLiquidoController,
          teclado: TextInputType.number,
        ),

        tituloGrupo('Sección de productos'),

        linhaDoisCampos(
          campoEditavel('Grupo', grupoController),
          campoEditavel('Descrição grupo', grupoDescricaoController),
        ),

        linhaDoisCampos(
          campoEditavel('Sub grupo', subGrupoController),
          campoEditavel('Descrição sub grupo', subGrupoDescricaoController),
        ),

        linhaDoisCampos(
          campoEditavel('Classe', classeController),
          campoEditavel('Descrição classe', classeDescricaoController),
        ),

        linhaDoisCampos(
          campoEditavel('Sub classe', subClasseController),
          campoEditavel('Descrição sub classe', subClasseDescricaoController),
        ),
      ],
    );
  }

  // ==========================================================
  // ABA MOVIMENTOS
  // ==========================================================

  Widget abaMovimentos() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: const [
        Text(
          'Movimentos do produto',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        SizedBox(height: 12),
        Text(
          'Próximo passo: conectar endpoint de movimentos do produto.',
        ),
        SizedBox(height: 12),
        Text(
          'Colunas Delphi: Código, Nome do Cliente, Item, Prazo, Costo, Quantia, P/Venda, Código do Fornecedor, Data.',
        ),
      ],
    );
  }

  // ==========================================================
  // ABA LIGAÇÃO DE PRODUTOS
  // ==========================================================

  Widget abaLigacaoProdutos() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        tituloGrupo('Produto'),

        campoEditavel('Código', TextEditingController(text: widget.codigo)),

        campoEditavel(
          'Descrição',
          TextEditingController(text: descricaoController.text),
        ),

        tituloGrupo('Produto a ligar'),

        const Text(
          'Próximo passo: criar controllers fixos para produto a ligar '
          'e conectar endpoint de ligações.',
        ),

        const SizedBox(height: 12),

        ElevatedButton.icon(
          onPressed: editando ? () {} : null,
          icon: const Icon(Icons.link),
          label: const Text('Gravar ligação'),
        ),

        const SizedBox(height: 12),

        const Text(
          'Grade futura: Código | Descrição',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  // ==========================================================
  // ABA FICHA DE PRODUTO
  // ==========================================================

  Widget abaFichaProduto() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        tituloGrupo('Ficha de produto'),

        campoEditavel('Produto', TextEditingController(text: widget.codigo)),

        campoEditavel(
          'Descrição',
          TextEditingController(text: descricaoController.text),
        ),

        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.print),
          label: const Text('Imprimir'),
        ),

        const SizedBox(height: 12),

        const Text(
          'Grade futura: Cód. Pro | Descrição | Cód. Forn | Cód. Pro. Mat | Descrição | Tipo',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  // ==========================================================
  // ABA FOTOS
  // ==========================================================

  Widget abaFotos() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: const [
        Text(
          'Fotos do Produto',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        SizedBox(height: 12),
        Text(
          'Próximo passo: conectar fotos do produto, câmera, galeria e imagem principal.',
        ),
      ],
    );
  }

  // ==========================================================
  // SALVAR
  // ==========================================================

  Future<void> salvarProduto() async {
    try {
      final dados = {
        'descricao': descricaoController.text.trim(),
        'descricao_ingles': descricaoInglesController.text.trim(),
        'descricao_curta': descricaoCurtaController.text.trim(),
        'unidade': unidadeSelecionada,
        'marca': marcaSelecionada,
        'ncm': ncmSelecionado,
        'codigo_barras': codigoBarrasController.text.trim(),
        'embalagem': numero(embalagemController.text) ?? 1,
        'equivalencia': equivalenciaController.text.trim(),
        'custo': numero(custoController.text),
        'preco_venda': numero(precoVendaController.text),
        'altura': numero(alturaController.text),
        'largura': numero(larguraController.text),
        'profundidade': numero(profundidadeController.text),
        'peso_bruto': numero(pesoController.text),
        'peso_liquido': numero(pesoLiquidoController.text),
        'fornecedor': fornecedorSelecionado,
        'referencia': referenciaController.text.trim(),
        'descricao_web': descricaoWebController.text.trim(),
        'ativo': _boolParaBanco(ativo),
        'materia_prima': _boolParaBanco(materiaPrima),
        'producao': _boolParaBanco(producao),
        'servico': _boolParaBanco(servico),
        'web': _boolParaBanco(web),
        'peca': _boolParaBanco(peca),
      };

      final dadosLogistica = {
        'altura': numero(alturaController.text),
        'largura': numero(larguraController.text),
        'profundidade': numero(profundidadeController.text),
        'peso': numero(pesoController.text),
        'peso_liquido': numero(pesoLiquidoController.text),
        'grupo': grupoController.text.trim(),
        'subgrupo': subGrupoController.text.trim(),
        'classe': classeController.text.trim(),
        'subclasse': subClasseController.text.trim(),
        'tipo': '00',
      };

      final dadosProdutoPais = {
        'pais': paisSelecionado,
        'situacao': situacao,
        'consignado': _boolParaBanco(consignado),
        'composto': _boolParaBanco(composto),
        'estoque_negativo': _boolParaBanco(estoqueNegativo),
        'classificacao_servico': _boolParaBanco(classificacaoServico),
        'imp': numero(impController.text),
        'percentual_gravado': numero(percentualGravadoController.text),
        'percentual_grupo_regra': numero(percentualGrupoRegraController.text),
        'reg': _boolParaBanco(reg),
      };

      if (novo) {
        final retorno = await ApiService.criarProduto(dados);
        final codigoNovo = retorno['codigo'].toString();

        await ApiService.salvarProdutoLogistica(codigoNovo, dadosLogistica);
        await ApiService.salvarProdutoPais(codigoNovo, dadosProdutoPais);

        if (!mounted) return;
        Navigator.pop(context, true);
        return;
      }

      await ApiService.atualizarProduto(widget.codigo, dados);
      await ApiService.salvarProdutoLogistica(widget.codigo, dadosLogistica);
      await ApiService.salvarProdutoPais(widget.codigo, dadosProdutoPais);

      await carregarDados();

      if (!mounted) return;

      setState(() => editando = false);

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
  // EXCLUIR
  // ==========================================================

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
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(novo ? 'Novo Produto' : 'Produto ${widget.codigo}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => setState(() => editando = true),
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: editando ? salvarProduto : null,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: novo ? null : excluirProduto,
          ),
        ],
      ),
      body: carregando
          ? const Center(child: CircularProgressIndicator())
          : DefaultTabController(
              length: 6,
              child: Column(
                children: [
                  const TabBar(
                    isScrollable: true,
                    tabs: [
                      Tab(text: 'Dados'),
                      Tab(text: 'Logística'),
                      Tab(text: 'Movimentos'),
                      Tab(text: 'Ligação de produtos'),
                      Tab(text: 'Ficha de produto'),
                      Tab(text: 'Fotos'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        abaDados(),
                        abaLogistica(),
                        abaMovimentos(),
                        abaLigacaoProdutos(),
                        abaFichaProduto(),
                        abaFotos(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
