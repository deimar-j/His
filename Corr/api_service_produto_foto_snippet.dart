// ==========================================================
// PRODUTO FOTO PRINCIPAL
// ==========================================================
//
// Agregar este método dentro de ApiService.
//
// Este método espera que FastAPI retorne algo assim:
//
// {
//   "foto": "BASE64_DA_IMAGEM"
// }
//
// ou:
//
// {
//   "imagem": "BASE64_DA_IMAGEM"
// }
//
// Se sua API retornar outro nome, trocamos aqui.

static Future<String?> getProdutoFotoPrincipal(String codigo) async {
  final response = await http.get(
    Uri.parse('$baseUrl/produtos/$codigo/foto'),
  );

  if (response.statusCode == 404) {
    return null;
  }

  if (response.statusCode == 200) {
    final body = jsonDecode(response.body);

    if (body == null) {
      return null;
    }

    if (body is Map<String, dynamic>) {
      return body['foto']?.toString() ??
          body['imagem']?.toString() ??
          body['base64']?.toString();
    }

    return null;
  }

  throw Exception('Erro ao carregar foto do produto');
}
