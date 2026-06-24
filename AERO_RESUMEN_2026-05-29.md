# Resumen de trabajo AERO API + Flutter

## API Clientes

-   Se ampliaron los datos de la aba "Dados Adicionais".
-   Se agregaron campos de CLIENTEPAIS:
    -   CLI_REGIMP
    -   CLI_REGDIS
    -   CLI_AUTCOM
    -   CLI_NOMPRO
    -   CLI_LOCTRA
    -   CLI_AUTRET
    -   CLI_DTA
    -   CLI_DTAATU
    -   CLI_DIPLOM
    -   CLI_EXPOR
    -   CLI_REG
    -   CLI_DTAVIS
    -   CLI_DTAPAG
    -   CLI_CHK

## Financeiro

-   Tabela de preços
-   Desconto máximo
-   Limite de crédito
-   Cidade SIFEN
-   Departamento SIFEN
-   Distrito SIFEN
-   Operação
-   Condição de pagamento
-   Prazo de pagamento
-   Fornecedor da dívida

## Correcciones SIFEN

-   CLI_DEPAR_PAIS busca descripción en DEPARTAMENTO_PAIS.
-   CLI_DIST_PAIS busca descripción en DISTRITO_PAIS.
-   Ya aparecen código + descripción.

## Socios

-   Endpoint: GET /clientes/{codigo}/socios

-   Campos:

    -   SOC_COD
    -   SOC_NOM
    -   SOC_CPF
    -   SOC_CAP
    -   SOC_TEL
    -   SOC_CEL
    -   SOC_END
    -   SOC_NUM
    -   CLI_EMA
    -   SOC_MMO (Observação)
    -   STATUS (Ati/Ina)

## Flutter

-   Aba Dados Adicionais terminada.
-   Aba Financeiro terminada.
-   Aba Sócios terminada.
-   ClientesScreen funcionando.
-   ClientesDetailScreen funcionando.

## Fotos

Pendiente: - GET /clientes/{codigo}/foto - POST
/clientes/{codigo}/foto - Cámara - Galería - Alterar foto de cliente
existente

Tabla:

CLIENTEFOTO - CLI_COD - CLI_SEQ - CLI_PRI - CLI_FOT

## Login

Se creó:

schemas/usuario_schema.py

class LoginRequest(BaseModel): usuario: str senha: str

usuario_repository.py - login(usuario, senha)

usuario_service.py - login(usuario, senha)

routes/usuarios.py - POST /usuarios/login

## Estado actual del login

La ruta ya funciona. El problema pendiente es:

401 Usuário ou senha inválidos

Revisar SQL de USUARIOS:

NOME SENHA

Probar:

AERO / AX1+52 ADMIN / 321

SQL recomendado:

WHERE UPPER(TRIM(NOME)) = UPPER(TRIM(?)) AND TRIM(SENHA) = TRIM(?)

## Próximo paso mañana

1.  Terminar login.
2.  Pasar usuario logueado a Flutter.
3.  Crear permisos:
    -   Consultar cliente
    -   Editar cliente
    -   Nuevo cliente
    -   Alterar foto
    -   Financeiro
4.  CRUD cliente.
5.  Fotos.
