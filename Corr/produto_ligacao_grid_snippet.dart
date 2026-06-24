// ==========================================================
// ABA LIGAÇÃO DE PRODUTOS - COM GRID
// ==========================================================
//
// Este bloco substitui a abaLigacaoProdutos() provisória.
// Também precisa adicionar estes controllers e lista no State:
//
// final produtoLigarCodigoController = TextEditingController();
// final produtoLigarDescricaoController = TextEditingController();
// List ligacoesProdutos = [];
//
// E no dispose():
// produtoLigarCodigoController.dispose();
// produtoLigarDescricaoController.dispose();

Widget abaLigacaoProdutos() {
  return Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            tituloGrupo('Produto'),

            campoEditavel(
              'Código',
              TextEditingController(text: widget.codigo),
            ),

            campoEditavel(
              'Descrição',
              TextEditingController(text: descricaoController.text),
            ),

            tituloGrupo('Produto a ligar'),

            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: campoEditavel(
                    'Código',
                    produtoLigarCodigoController,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 5,
                  child: campoEditavel(
                    'Descrição',
                    produtoLigarDescricaoController,
                  ),
                ),
              ],
            ),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: editando ? () {} : null,
                    icon: const Icon(Icons.cleaning_services),
                    label: const Text('Limpar'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: editando ? () {} : null,
                    icon: const Icon(Icons.save),
                    label: const Text('Gravar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      const Divider(),

      Expanded(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Código')),
              DataColumn(label: Text('Descrição')),
            ],
            rows: ligacoesProdutos.map<DataRow>((item) {
              return DataRow(
                cells: [
                  DataCell(Text(item['codigo']?.toString() ?? '')),
                  DataCell(Text(item['descricao']?.toString() ?? '')),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    ],
  );
}
