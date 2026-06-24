# Flutter Application 1 - Estado al finalizar

## Funcionando

-   Dashboard
-   FinanceiroMenuScreen
-   VendasMenuScreen
-   PedidoVendaScreen
-   ConsultaPedidosScreen

## Pedido de Venda

Implementado: - Campos de cabeçalho - Consultas genéricas com lupa -
Grid de produtos - Total do pedido - Botões Novo / Confirma / Cancela /
Sair

## Consultas utilizadas

-   CLI001 Clientes
-   VEN001 Vendedores
-   MOE001 Moedas
-   SET001 Depósitos
-   OPE001 Operações
-   CON002 Condição de Pagamento
-   TIP001 Prazo de Pagamento
-   PRO001 Produtos

## Próximos passos

1.  Testar todas as consultas.
2.  Mostrar descrição além do código retornado.
3.  Criar PedidoVendaService.
4.  Criar integração AeroApi:
    -   GET clientes
    -   GET produtos
    -   POST pedidos
    -   GET pedidos/{id}
5.  Gravar pedido em Firebird.
6.  Melhorar grid de itens.
7.  Implementar edição e exclusão de itens.

## Arquivos principais

-   lib/screens/vendas/pedido_venda_screen.dart
-   lib/screens/vendas/consulta_pedidos_screen.dart
-   lib/screens/vendas/vendas_menu_screen.dart
-   lib/screens/consultas/consulta_generica_screen.dart
