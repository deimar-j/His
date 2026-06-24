import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import 'cliente_socio_form_screen.dart';
import '../screens/consulta_pesquisa_screen.dart';

String codDesc(dynamic codigo, dynamic descricao) {
  final c = codigo?.toString().trim() ?? '';
  final d = descricao?.toString().trim() ?? '';

  if (c.isEmpty && d.isEmpty) return '';
  if (c.isEmpty) return d;
  if (d.isEmpty) return c;

  return '$c - $d';
}

// =========================
// TELA DETALHE CLIENTE
// =========================

class ClientesDetailScreen extends StatefulWidget {
  final String codigo;

  const ClientesDetailScreen({
    super.key,
    required this.codigo,
  });

  @override
  State<ClientesDetailScreen> createState() => _ClientesDetailScreenState();
}

class _ClientesDetailScreenState extends State<ClientesDetailScreen> {
  // =========================
  // DADOS CLIENTE
  // =========================

  Map<String, dynamic>? cliente;

  // =========================
  // LISTA SÓCIOS
  // =========================

  List socios = [];

  Map<String, dynamic>? fotoCliente;
  bool carregandoFoto = true;

  // =========================
  // LOADING
  // =========================
  bool editando = false;
  bool carregando = true;

  @override
  void initState() {
    super.initState();

    carregarCliente();
    carregarSocios();
    carregarFoto();
  }

  @override
  void dispose() {
    tabelaPrecoController.dispose();
    tabelaPrecoDescController.dispose();

    cidadeSifenController.dispose();
    cidadeSifenDescController.dispose();

    dptoController.dispose();
    dptoDescController.dispose();

    distritoController.dispose();
    distritoDescController.dispose();

    fornecedorDividaController.dispose();
    fornecedorDividaDescController.dispose();

    condicaoPagamentoController.dispose();
    condicaoPagamentoDescController.dispose();

    prazoPagamentoController.dispose();
    prazoPagamentoDescController.dispose();

    nomeController.dispose();
    fantasiaController.dispose();
    enderecoController.dispose();
    telefoneController.dispose();
    celularController.dispose();
    emailController.dispose();

    super.dispose();
  }

  final tabelaPrecoController = TextEditingController();
  final tabelaPrecoDescController = TextEditingController();

  final cidadeSifenController = TextEditingController();
  final cidadeSifenDescController = TextEditingController();

  final dptoController = TextEditingController();
  final dptoDescController = TextEditingController();

  final distritoController = TextEditingController();
  final distritoDescController = TextEditingController();

  final fornecedorDividaController = TextEditingController();
  final fornecedorDividaDescController = TextEditingController();

  final nomeController = TextEditingController();
  final fantasiaController = TextEditingController();
  final enderecoController = TextEditingController();
  final telefoneController = TextEditingController();
  final celularController = TextEditingController();
  final emailController = TextEditingController();

  final condicaoPagamentoController = TextEditingController();
  final condicaoPagamentoDescController = TextEditingController();

  final prazoPagamentoController = TextEditingController();
  final prazoPagamentoDescController = TextEditingController();

  // =========================
  // CARREGAR CLIENTE
  // =========================

  Future<void> carregarCliente() async {
    try {
      final dados = await ApiService.getCliente(widget.codigo);

      debugPrint('Buscando cliente: ${widget.codigo}');
      debugPrint('Cliente resposta: $dados');
      tabelaPrecoController.text = dados['tabela_preco']?.toString() ?? '';
      tabelaPrecoDescController.text =
          dados['tabela_preco_desc']?.toString() ?? '';

      cidadeSifenController.text = dados['cidade_sifen']?.toString() ?? '';
      cidadeSifenDescController.text =
          dados['cidade_sifen_desc']?.toString() ?? '';

      dptoController.text = dados['dpto_sifen']?.toString() ?? '';
      dptoDescController.text = dados['dpto_sifen_desc']?.toString() ?? '';

      distritoController.text = dados['distrito_sifen']?.toString() ?? '';
      distritoDescController.text =
          dados['distrito_sifen_desc']?.toString() ?? '';

      fornecedorDividaController.text =
          dados['fornecedor_divida']?.toString() ?? '';
      fornecedorDividaDescController.text =
          dados['fornecedor_divida_desc']?.toString() ?? '';

      nomeController.text = dados['nome'] ?? '';
      fantasiaController.text = dados['fantasia'] ?? '';
      enderecoController.text = dados['endereco'] ?? '';
      telefoneController.text = dados['telefone'] ?? '';
      celularController.text = dados['celular'] ?? '';
      emailController.text = dados['email'] ?? '';

      condicaoPagamentoController.text =
          dados['condicao_pagamento']?.toString() ?? '';
      condicaoPagamentoDescController.text =
          dados['condicao_pagamento_desc']?.toString() ?? '';

      prazoPagamentoController.text =
          dados['prazo_pagamento']?.toString() ?? '';
      prazoPagamentoDescController.text =
          dados['prazo_pagamento_desc']?.toString() ?? '';

      setState(() {
        cliente = dados;
        carregando = false;
      });
    } catch (e) {
      debugPrint('ERRO CLIENTE: $e');

      setState(() {
        carregando = false;
      });
    }
  }

  // =========================
  // CARREGAR SÓCIOS
  // =========================

  Future<void> carregarSocios() async {
    try {
      final lista = await ApiService.getSociosCliente(widget.codigo);

      setState(() {
        socios = lista;
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  // =========================
  // CAMPO VISUAL
  // =========================

  Widget campo(String titulo, dynamic valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        initialValue: valor?.toString() ?? '',
        readOnly: true,
        decoration: InputDecoration(
          labelText: titulo,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  // =========================
  // BUILD
  // =========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // =========================
      // APPBAR
      // =========================

      appBar: AppBar(
        title: Text('Cliente ${widget.codigo}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              setState(() {
                editando = true;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: editando ? salvarCliente : null,
          ),
        ],
      ),

      // =========================
      // BODY
      // =========================

      body: carregando
          ? const Center(child: CircularProgressIndicator())
          : cliente == null
              ? const Center(child: Text('Cliente não encontrado'))
              : DefaultTabController(
                  length: 5,
                  child: Column(
                    children: [
                      // =========================
                      // ABAS
                      // =========================

                      const TabBar(
                        isScrollable: true,
                        tabs: [
                          Tab(text: 'Dados'),
                          Tab(text: 'Adicionais'),
                          Tab(text: 'Sócios'),
                          Tab(text: 'Financeiro'),
                          Tab(text: 'Foto'),
                        ],
                      ),

                      // =========================
                      // CONTEÚDO ABAS
                      // =========================

                      Expanded(
                        child: TabBarView(
                          children: [
                            // =========================
                            // ABA DADOS
                            // =========================

                            ListView(
                              padding: const EdgeInsets.all(12),
                              children: [
                                campoEditavel('Nome', nomeController),
                                campoEditavel('Fantasia', fantasiaController),
                                campoEditavel('Endereço', enderecoController),
                                campoEditavel('Telefone', telefoneController),
                                campoEditavel('Celular', celularController),
                                campoEditavel('E-mail', emailController),
                                campo('Cidade', cliente!['cidade']),
                                campo('Estado', cliente!['estado']),
                              ],
                            ),

                            // =========================
                            // ABA ADICIONAIS
                            // =========================

                            ListView(
                              padding: const EdgeInsets.all(12),
                              children: [
                                campo('Número do registro',
                                    cliente!['numero_registro']),
                                campo('Vencimento do registro',
                                    cliente!['vencimento_registro']),
                                campo('Registro importador',
                                    cliente!['registro_importador']),
                                campo('Registro distribuidor',
                                    cliente!['registro_distribuidor']),
                                campo('Cliente tipo', cliente!['cliente_tipo']),
                                campo('Atividade', cliente!['atividade']),
                                campo(
                                    'Nacionalidade', cliente!['nacionalidade']),
                                campo(
                                    'Tipo cliente',
                                    codDesc(
                                      cliente!['tipo_cliente'],
                                      cliente!['tipo_cliente_desc'],
                                    )),
                                campo(
                                    'Categoria fiscal',
                                    codDesc(
                                      cliente!['categoria_fiscal'],
                                      cliente!['categoria_fiscal_desc'],
                                    )),
                                campo('País', cliente!['pais']),
                                campo('Timbrado', cliente!['timbrado']),
                                campo('Vencimento timbrado',
                                    cliente!['vencimento_timbrado']),
                                campo('Ativo', cliente!['cliente_status_desc']),
                                campo('Diplomático',
                                    cliente!['diplomatico_desc']),
                                campo(
                                    'Exportação', cliente!['exportacao_desc']),
                                campo(
                                    'Registro',
                                    codDesc(
                                      cliente!['registro'],
                                      cliente!['registro_desc'],
                                    )),
                                campo('Autorizado para compra',
                                    cliente!['autorizado_compra']),
                                campo('Nome do proprietário',
                                    cliente!['nome_proprietario']),
                                campo('Local de trabalho',
                                    cliente!['local_trabalho']),
                                campo('Autorizado para retirada',
                                    cliente!['autorizado_retirada']),
                                campo('Data de admissão',
                                    cliente!['data_admissao']),
                                campo('Modificação de data',
                                    cliente!['data_modificacao']),
                              ],
                            ),

                            // =========================
                            // ABA SÓCIOS
                            // =========================

                            ListView(
                              padding: const EdgeInsets.all(12),
                              children: [
                                ElevatedButton.icon(
                                  icon: const Icon(Icons.add),
                                  label: const Text('Novo Sócio'),
                                  onPressed: () async {
                                    final resultado = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ClienteSocioFormScreen(
                                          clienteCodigo: widget.codigo,
                                        ),
                                      ),
                                    );

                                    if (resultado == true) {
                                      carregarSocios();
                                    }
                                  },
                                ),
                                const SizedBox(height: 12),
                                if (socios.isEmpty)
                                  const Center(
                                    child: Text('Nenhum sócio encontrado'),
                                  )
                                else
                                  ...socios.map((socio) {
                                    return Card(
                                      child: InkWell(
                                        onTap: () async {
                                          final resultado =
                                              await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  ClienteSocioFormScreen(
                                                clienteCodigo: widget.codigo,
                                                socio: socio,
                                              ),
                                            ),
                                          );

                                          if (resultado == true) {
                                            carregarSocios();
                                          }
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                socio['nome'] ?? '',
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                  'Código: ${socio['codigo']}'),
                                              Text(
                                                  'CPF: ${socio['cpf'] ?? ''}'),
                                              Text(
                                                  'Cargo: ${socio['cargo'] ?? ''}'),
                                              Text(
                                                  'Telefone: ${socio['telefone'] ?? ''}'),
                                              Text(
                                                  'Celular: ${socio['celular'] ?? ''}'),
                                              Text(
                                                  'E-mail: ${socio['email'] ?? ''}'),
                                              Text(
                                                  'Status: ${socio['status'] ?? ''}'),
                                              const SizedBox(height: 6),
                                              const Text(
                                                'Toque para editar',
                                                style: TextStyle(
                                                    fontStyle:
                                                        FontStyle.italic),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                              ],
                            ),

                            // =========================
// ABA FINANCEIRO
// =========================
                            ListView(
                              padding: const EdgeInsets.all(12),
                              children: [
                                campoCodigoDescricao(
                                  tituloCodigo: 'Tabela',
                                  tituloDescricao: 'Tabela de preços',
                                  codigoController: tabelaPrecoController,
                                  descricaoController:
                                      tabelaPrecoDescController,
                                  onBuscarCodigo: buscarTabelaPreco,
                                  onAbrirConsulta: abrirConsultaTabelaPreco,
                                  readOnly: !editando,
                                ),
                                campo('Desconto máximo',
                                    cliente!['desconto_maximo']),
                                campo('Limite de crédito',
                                    cliente!['limite_credito']),
                                campoCodigoDescricao(
                                  tituloCodigo: 'Cidade',
                                  tituloDescricao: 'Cidade S.I.F.E.N',
                                  codigoController: cidadeSifenController,
                                  descricaoController:
                                      cidadeSifenDescController,
                                  onBuscarCodigo: buscarCidadeSifen,
                                  onAbrirConsulta: abrirConsultaCidadeSifen,
                                  readOnly: !editando,
                                ),
                                campoCodigoDescricao(
                                  tituloCodigo: 'Dpto',
                                  tituloDescricao: 'Departamento S.I.F.E.N',
                                  codigoController: dptoController,
                                  descricaoController: dptoDescController,
                                  onBuscarCodigo: buscarDepartamento,
                                  onAbrirConsulta: abrirConsultaDepartamento,
                                  readOnly: !editando,
                                ),
                                campoCodigoDescricao(
                                  tituloCodigo: 'Distrito',
                                  tituloDescricao: 'Distrito S.I.F.E.N',
                                  codigoController: distritoController,
                                  descricaoController: distritoDescController,
                                  onBuscarCodigo: buscarDistrito,
                                  onAbrirConsulta: abrirConsultaDistrito,
                                  readOnly: !editando,
                                ),
                                campo(
                                  'Operação',
                                  codDesc(cliente!['operacao'],
                                      cliente!['operacao_desc']),
                                ),
                                campoCodigoDescricao(
                                  tituloCodigo: 'Condição',
                                  tituloDescricao: 'Condição de pagamento',
                                  codigoController: condicaoPagamentoController,
                                  descricaoController:
                                      condicaoPagamentoDescController,
                                  onBuscarCodigo: buscarCondicaoPagamento,
                                  onAbrirConsulta: abrirConsultaCondicaoPagamento,
                                  readOnly: !editando,
                                ),
                                campoCodigoDescricao(
                                  tituloCodigo: 'Prazo',
                                  tituloDescricao: 'Prazo de pagamento',
                                  codigoController: prazoPagamentoController,
                                  descricaoController:
                                      prazoPagamentoDescController,
                                  onBuscarCodigo: buscarPrazoPagamento,
                                  onAbrirConsulta: abrirConsultaPrazoPagamento,
                                  readOnly: !editando,
                                ),
                                campoCodigoDescricao(
                                  tituloCodigo: 'Fornecedor',
                                  tituloDescricao: 'Fornecedor da dívida',
                                  codigoController: fornecedorDividaController,
                                  descricaoController:
                                      fornecedorDividaDescController,
                                  onBuscarCodigo: buscarFornecedorDivida,
                                  onAbrirConsulta: abrirConsultaFornecedorDivida,
                                  readOnly: !editando,
                                ),
                              ],
                            ),

                            // =========================
                            // ABA FOTO
                            // =========================

                            // ABA FOTO
                            ListView(
                              padding: const EdgeInsets.all(20),
                              children: [
                                if (carregandoFoto)
                                  const Center(
                                      child: CircularProgressIndicator())
                                else if (fotoCliente == null)
                                  const Center(
                                      child: Text('Nenhuma foto encontrada'))
                                else
                                  Image.memory(
                                    base64Decode(fotoCliente!['foto_base64']),
                                    height: 300,
                                    fit: BoxFit.contain,
                                  ),
                                const SizedBox(height: 20),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: tirarFoto,
                                        icon: const Icon(Icons.camera_alt),
                                        label: const Text('Câmera'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: escolherGaleria,
                                        icon: const Icon(Icons.photo),
                                        label: const Text('Galeria'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: fotoCliente == null
                                            ? null
                                            : excluirFoto,
                                        icon: const Icon(Icons.delete),
                                        label: const Text('Excluir'),
                                      ),
                                    ),
                                  ],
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

  Future<void> carregarFoto() async {
    try {
      final foto = await ApiService.getFotoCliente(widget.codigo);

      setState(() {
        fotoCliente = foto;
        carregandoFoto = false;
      });
    } catch (e) {
      setState(() {
        carregandoFoto = false;
      });
    }
  }

  final ImagePicker _picker = ImagePicker();

  Future<void> tirarFoto() async {
    final foto = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );

    if (foto == null) return;

    final bytes = await foto.readAsBytes();
    final fotoBase64 = base64Encode(bytes);

    await ApiService.uploadFotoCliente(widget.codigo, fotoBase64);

    await carregarFoto();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Foto salva com sucesso'),
      ),
    );
  }

  Future<void> escolherGaleria() async {
    final foto = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (foto == null) return;

    final bytes = await foto.readAsBytes();
    final fotoBase64 = base64Encode(bytes);

    await ApiService.uploadFotoCliente(widget.codigo, fotoBase64);

    await carregarFoto();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Foto salva com sucesso'),
      ),
    );
  }

  Future<void> excluirFoto() async {
    final confirma = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir foto'),
        content: const Text(
          'Deseja realmente excluir esta foto?',
        ),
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

    if (fotoCliente == null) return;

    final seq = fotoCliente!['seq'];

    await ApiService.excluirFotoCliente(
      widget.codigo,
      seq,
    );

    setState(() {
      fotoCliente = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Foto excluída com sucesso'),
      ),
    );
  }

  Future<void> buscarTabelaPreco() async {
    final codigo = tabelaPrecoController.text.trim();

    debugPrint('BUSCANDO TABELA: $codigo');

    if (codigo.isEmpty) {
      tabelaPrecoDescController.clear();
      return;
    }

    final dados = await ApiService.buscarTabelaPreco(codigo);

    debugPrint('RETORNO TABELA: $dados');

    if (dados == null) {
      tabelaPrecoDescController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tabela de preços não encontrada'),
        ),
      );

      return;
    }

    setState(() {
      tabelaPrecoDescController.text = dados['descricao'] ?? '';
    });
  }

  Future<void> abrirConsultaTabelaPreco() async {
    if (!editando) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pressione Editar antes de alterar.'),
        ),
      );
      return;
    }

    final retorno = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ConsultaPesquisaScreen(
          codigoConsulta: 'TAB001',
        ),
      ),
    );

    if (retorno != null) {
      tabelaPrecoController.text = retorno['codigo'].toString();
      tabelaPrecoDescController.text = retorno['descricao'].toString();
    }
  }


  Future<void> abrirConsultaGenerica({
    required String codigoConsulta,
    required TextEditingController codigoController,
    required TextEditingController descricaoController,
    Future<void> Function()? aposSelecionar,
  }) async {
    if (!editando) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pressione Editar antes de alterar.'),
        ),
      );
      return;
    }

    final retorno = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConsultaPesquisaScreen(
          codigoConsulta: codigoConsulta,
        ),
      ),
    );

    if (retorno != null) {
      codigoController.text = retorno['codigo'].toString();
      descricaoController.text = retorno['descricao'].toString();

      if (aposSelecionar != null) {
        await aposSelecionar();
      }
    }
  }

  Future<void> abrirConsultaCidadeSifen() async {
    await abrirConsultaGenerica(
      codigoConsulta: 'CID002',
      codigoController: cidadeSifenController,
      descricaoController: cidadeSifenDescController,
      aposSelecionar: buscarCidadeSifen,
    );
  }

  Future<void> abrirConsultaDepartamento() async {
    await abrirConsultaGenerica(
      codigoConsulta: 'DPT001',
      codigoController: dptoController,
      descricaoController: dptoDescController,
    );
  }

  Future<void> abrirConsultaDistrito() async {
    await abrirConsultaGenerica(
      codigoConsulta: 'DIS001',
      codigoController: distritoController,
      descricaoController: distritoDescController,
    );
  }

  Future<void> abrirConsultaCondicaoPagamento() async {
    await abrirConsultaGenerica(
      codigoConsulta: 'CON002',
      codigoController: condicaoPagamentoController,
      descricaoController: condicaoPagamentoDescController,
    );
  }

  Future<void> abrirConsultaPrazoPagamento() async {
    await abrirConsultaGenerica(
      codigoConsulta: 'TIP001',
      codigoController: prazoPagamentoController,
      descricaoController: prazoPagamentoDescController,
    );
  }

  Future<void> abrirConsultaFornecedorDivida() async {
    await abrirConsultaGenerica(
      codigoConsulta: 'FOR001',
      codigoController: fornecedorDividaController,
      descricaoController: fornecedorDividaDescController,
    );
  }

  Future<void> buscarCidadeSifen() async {
    final codigo = cidadeSifenController.text.trim();

    if (codigo.isEmpty) {
      cidadeSifenDescController.clear();
      return;
    }

    final dados = await ApiService.buscarSifenCity(codigo);

    if (dados == null) {
      cidadeSifenDescController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cidade Sifen não encontrada')),
      );
      return;
    }

    cidadeSifenDescController.text = dados['descricao'] ?? '';

    if (dados['departamento'] != null) {
      dptoController.text = dados['departamento'].toString();
      await buscarDepartamento();
    }

    if (dados['distrito'] != null) {
      distritoController.text = dados['distrito'].toString();
      await buscarDistrito();
    }
  }

  Future<void> buscarDepartamento() async {
    final codigo = dptoController.text.trim();

    if (codigo.isEmpty) {
      dptoDescController.clear();
      return;
    }

    final dados = await ApiService.buscarDepartamento(codigo);

    if (dados == null) {
      dptoDescController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Departamento não encontrado')),
      );
      return;
    }

    dptoDescController.text = dados['descricao'] ?? '';
  }

  Future<void> buscarDistrito() async {
    final codigo = distritoController.text.trim();

    if (codigo.isEmpty) {
      distritoDescController.clear();
      return;
    }

    final dados = await ApiService.buscarDistrito(codigo);

    if (dados == null) {
      distritoDescController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Distrito não encontrado')),
      );
      return;
    }

    distritoDescController.text = dados['descricao'] ?? '';
  }

  Future<void> buscarFornecedorDivida() async {
    final codigo = fornecedorDividaController.text.trim();

    if (codigo.isEmpty) {
      fornecedorDividaDescController.clear();
      return;
    }

    final dados = await ApiService.buscarFornecedorDivida(codigo);

    if (dados == null) {
      fornecedorDividaDescController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fornecedor não encontrado')),
      );
      return;
    }

    fornecedorDividaDescController.text = dados['descricao'] ?? '';
  }

  Future<void> buscarCondicaoPagamento() async {
    final codigo = condicaoPagamentoController.text.trim();

    if (codigo.isEmpty) {
      condicaoPagamentoDescController.clear();
      return;
    }

    final dados = await ApiService.buscarCondicaoPagamento(codigo);

    if (dados == null) {
      condicaoPagamentoDescController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Condição de pagamento não encontrada')),
      );
      return;
    }

    condicaoPagamentoDescController.text = dados['descricao'] ?? '';
  }

  Future<void> buscarPrazoPagamento() async {
    final codigo = prazoPagamentoController.text.trim();

    if (codigo.isEmpty) {
      prazoPagamentoDescController.clear();
      return;
    }

    final dados = await ApiService.buscarPrazoPagamento(codigo);

    if (dados == null) {
      prazoPagamentoDescController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Prazo de pagamento não encontrado')),
      );
      return;
    }

    prazoPagamentoDescController.text = dados['descricao'] ?? '';
  }

  Widget campoCodigoDescricao({
    required String tituloCodigo,
    required String tituloDescricao,
    required TextEditingController codigoController,
    required TextEditingController descricaoController,
    required VoidCallback onBuscarCodigo,
    required VoidCallback onAbrirConsulta,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: TextFormField(
              controller: codigoController,
              readOnly: readOnly,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: tituloCodigo,
                border: const OutlineInputBorder(),
              ),
              onFieldSubmitted: (_) => onBuscarCodigo(),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              controller: descricaoController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: tituloDescricao,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: readOnly ? null : onAbrirConsulta,
          ),
        ],
      ),
    );
  }

  Widget campoEditavel(
    String titulo,
    TextEditingController controller,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        readOnly: !editando,
        decoration: InputDecoration(
          labelText: titulo,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Future<void> salvarCliente() async {
    try {
      await ApiService.atualizarCliente(
        widget.codigo,
        {
          'nome': nomeController.text.trim(),
          'fantasia': fantasiaController.text.trim(),
          'endereco': enderecoController.text.trim(),
          'telefone': telefoneController.text.trim(),
          'celular': celularController.text.trim(),
          'email': emailController.text.trim(),
          'tabela_preco': int.tryParse(tabelaPrecoController.text.trim()),
          'condicao_pagamento':
              int.tryParse(condicaoPagamentoController.text.trim()),
          'prazo_pagamento': int.tryParse(prazoPagamentoController.text.trim()),
          'fornecedor_divida':
              int.tryParse(fornecedorDividaController.text.trim()),
          'cidade_sifen': int.tryParse(cidadeSifenController.text.trim()),
          'dpto_sifen': int.tryParse(dptoController.text.trim()),
          'distrito_sifen': int.tryParse(distritoController.text.trim()),
        },
      );

      await carregarCliente();

      setState(() {
        editando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cliente atualizado com sucesso'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }
}
