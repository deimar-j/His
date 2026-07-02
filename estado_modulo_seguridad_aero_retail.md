# Aero Retail Flutter — Estado y pautas del módulo Seguridad / Usuarios

Fecha: 2026-07-02

## Objetivo

Construir un módulo moderno de Seguridad para Aero Retail Flutter, usando las tablas actuales del ERP Delphi/Firebird, pero con una experiencia nueva, multiempresa y más integrada.

No vamos a copiar las pantallas Delphi una por una. La idea es transformar:

- USUARIOS
- USUEMPRESA
- NIVEL
- USUNIVEL
- DIREITOS
- ACESSOESPECIAL
- DIREITOSESPECIAIS
- EMPRESA

En una experiencia moderna:

```text
Usuário
├── Perfil
├── Empresas autorizadas
├── Níveis por empresa
├── Permissões de menu
├── Acessos especiais
└── Auditoria
```

La diferencia clave será:

```text
Usuário
   ↓
Empresa autorizada
   ↓
Nível por empresa
   ↓
Permissões de menu
   ↓
Acessos especiais
   ↓
Auditoria
```

## Estructura Flutter creada / prevista

Ruta principal:

```text
lib/screens/seguranca/usuarios/
```

Estructura:

```text
usuarios/
├── usuario_screen.dart
├── controllers/
│   └── usuario_controller.dart
├── helpers/
│   └── usuario_helper.dart
├── mappers/
│   └── usuario_mapper.dart
├── models/
│   └── usuario_model.dart
├── services/
│   └── usuario_service.dart
├── validators/
│   └── usuario_validations.dart
└── widgets/
    ├── usuario_toolbar.dart
    ├── usuario_consulta.dart
    ├── usuario_master_panel.dart
    ├── usuario_profile_panel.dart
    ├── usuario_empresa_permissions_panel.dart
    ├── usuario_permission_tree.dart
    ├── usuario_special_access_panel.dart
    └── usuario_auditoria_panel.dart
```

## Archivos de API Flutter creados o previstos

Ruta:

```text
lib/services/api/
```

Archivos:

```text
api_base.dart
usuario_api_service.dart
empresa_api_service.dart
nivel_api_service.dart
permissao_api_service.dart
acesso_especial_api_service.dart
imagem_api_service.dart
```

### Responsabilidad de cada API

- `usuario_api_service.dart`: login, CRUD de usuario, empresas del usuario, permisos del usuario.
- `empresa_api_service.dart`: CRUD simple de empresas.
- `nivel_api_service.dart`: CRUD/listado de niveles.
- `permissao_api_service.dart`: usuarios por nivel y permisos de menú por nivel.
- `acesso_especial_api_service.dart`: accesos especiales y usuarios autorizados.
- `imagem_api_service.dart`: imagen/foto reutilizable para clientes, productos, funcionarios, usuarios y empresas.

## Módulo de imagen

Se decidió NO duplicar en `lib/services/image/` porque ya existía:

```text
lib/widgets/app/image/
├── app_image_card.dart
├── app_image_controller.dart
├── app_image_picker.dart
├── app_image_service.dart
└── image_model.dart
```

Importante: `AppImageCard` en el proyecto usa el parámetro `entity`, no `endpoint`.

Ejemplo correcto:

```dart
AppImageCard(
  titulo: 'Foto do Usuário',
  subtitulo: 'Imagem utilizada no cadastro do usuário.',
  entity: 'usuarios',
  codigo: codigoUsuario,
  editando: editando,
  placeholderIcon: Icons.person,
)
```

## Backend FastAPI creado / previsto

### `routes/usuarios.py`

Endpoints previstos:

```text
GET    /usuarios
GET    /usuarios/{codigo}
POST   /usuarios
PUT    /usuarios/{codigo}
DELETE /usuarios/{codigo}
POST   /usuarios/login
GET    /usuarios/{nome}/permissoes
```

### `routes/empresas.py`

Usando `cadastro_factory`:

```python
from routes.cadastro_factory import criar_crud_router

router = criar_crud_router(
    prefix="/empresas",
    tag="Empresas",
    tabela="EMPRESA",
    pk="EMP_COD",
    order_by="EMP_COD",
    campos=[
        "EMP_COD",
        "EMP_NOM",
        "EMP_FAN",
        "EMP_CNP",
        "EMP_EST",
        "EMP_CID",
        "EMP_TEL",
        "EMP_EMAIL",
        "EMP_CODMOE",
        "EMP_CHK",
    ],
)
```

Para seguridad se usarán principalmente:

```text
EMP_COD
EMP_NOM
EMP_FAN
EMP_CHK
```

### `routes/niveis.py`

Endpoints previstos:

```text
GET    /niveis
GET    /niveis/{nivel}/usuarios
GET    /niveis/{nivel}/usuarios-disponiveis
POST   /niveis/{nivel}/usuarios/{usuario}
DELETE /niveis/{nivel}/usuarios/{usuario}
GET    /niveis/{nivel}/direitos
PUT    /niveis/{nivel}/direitos
```

### `routes/acesso_especial.py`

Endpoints previstos:

```text
GET    /acessos-especiais
GET    /acessos-especiais/{acesso}/usuarios
GET    /acessos-especiais/{acesso}/usuarios/{usuario}
POST   /acessos-especiais/{acesso}/usuarios/{usuario}
DELETE /acessos-especiais/{acesso}/usuarios/{usuario}
```

## Tablas Firebird recibidas

### USUARIOS

```sql
USUARIOS (
  NOME         VARCHAR(15) NOT NULL,
  SENHA        VARCHAR(15),
  TRAVADO      SMALLINT,
  CONTROLE     SMALLINT,
  EXPIRA       DATE,
  ULACESSD     DATE,
  ULACESSH     DATE,
  OBS          VARCHAR(70),
  DOM          SMALLINT,
  SEG          SMALLINT,
  TER          SMALLINT,
  QUA          SMALLINT,
  QUI          SMALLINT,
  SEX          SMALLINT,
  SAB          SMALLINT,
  DOMH         VARCHAR(8),
  SEGH         VARCHAR(8),
  TERH         VARCHAR(8),
  QUAH         VARCHAR(8),
  QUIH         VARCHAR(8),
  SEXH         VARCHAR(8),
  SABH         VARCHAR(8),
  CODIGO       INTEGER,
  LIBERA       SMALLINT,
  CAIXA        INTEGER,
  ALTDTASIS    SMALLINT,
  SISTEMA      SMALLINT,
  SETOR        INTEGER,
  LIDERSETOR   SMALLINT DEFAULT 0,
  CODATENDENTE INTEGER,
  IDIOMAS      VARCHAR(2),
  CODSUC       VARCHAR(3),
  CODEXP       VARCHAR(3)
);
```

### DIREITOS

```sql
DIREITOS (
  NIVEL  VARCHAR(3) NOT NULL,
  ITEM   VARCHAR(30) NOT NULL,
  ACESSO VARCHAR(1)
);
```

### ACESSOESPECIAL

```sql
ACESSOESPECIAL (
  ACE_COD INTEGER NOT NULL,
  ACE_DES VARCHAR(50) NOT NULL,
  ACE_LIB SMALLINT
);
```

### DIREITOSESPECIAIS

```sql
DIREITOSESPECIAIS (
  DIR_ACE INTEGER NOT NULL,
  DIR_USR VARCHAR(15) NOT NULL,
  DIR_LIB SMALLINT
);
```

### ACESSOLIBERACAO

```sql
ACESSOLIBERACAO (
  ACL_COD     INTEGER NOT NULL,
  ACL_ACE     INTEGER NOT NULL,
  ACL_ACEDES  VARCHAR(50),
  ACL_USER    VARCHAR(20),
  ACL_IMG     BLOB SUB_TYPE 0 SEGMENT SIZE 80,
  ACL_LIB     SMALLINT,
  ACL_USERLIB VARCHAR(20)
);
```

### EMPRESA

Se recibió la tabla completa. Para el módulo Seguridad se decidió usar inicialmente campos mínimos:

```text
EMP_COD
EMP_NOM
EMP_FAN
EMP_CNP
EMP_EST
EMP_CID
EMP_TEL
EMP_EMAIL
EMP_CODMOE
EMP_CHK
```

## Consultas Delphi importantes recibidas

### Login

```sql
Select NOME, SENHA, TRAVADO
From USUARIOS
Where (NOME = :User)
And (SENHA = :Password)
```

### Usuarios disponibles para un nivel

```sql
Select U.NOME
From USUARIOS U
WHERE U.NOME NOT IN (
  Select N.NOME
  From USUNIVEL N
  Where N.NIVEL = :NIVEL
)
AND Coalesce(U.TRAVADO, 0) = 0
Order BY U.NOME
```

### Usuarios del nivel

```sql
Select *
From USUNIVEL N
Where N.NIVEL = :NIVEL
Order By N.NOME
```

### Verificar acceso especial

```sql
Select * From DIREITOSESPECIAIS
Where (DIR_USR = :User)
And (DIR_ACE = :Acesso)
```

## Pendiente crítico

Faltan las estructuras exactas de estas dos tablas:

```text
USUEMPRESA
USUNIVEL
```

Son fundamentales para terminar el motor multiempresa:

```text
Usuário → Empresa → Nível → Permissões
```

## Próximo paso recomendado

1. Obtener DDL de `USUEMPRESA` y `USUNIVEL`.
2. Crear `routes/usuario_empresas.py` o ampliar `routes/usuarios.py` con endpoints:

```text
GET    /usuarios/{codigo}/empresas
POST   /usuarios/{codigo}/empresas
DELETE /usuarios/{codigo}/empresas/{empresa}
DELETE /usuarios/{codigo}/empresas
```

3. Crear endpoints para nivel por empresa si `USUEMPRESA` o `USUNIVEL` soporta esa relación.
4. Conectar `usuario_empresa_permissions_panel.dart` a la API real.
5. Conectar `usuario_permission_tree.dart` a `DIREITOS`.
6. Conectar `usuario_special_access_panel.dart` a `ACESSOESPECIAL` + `DIREITOSESPECIAIS`.
7. Luego crear el Permission Engine de Flutter:

```dart
PermissionGate(
  permission: 'clientes.editar',
  child: ...,
)
```

## Importante

No continuar copiando Delphi pantalla por pantalla.

La estrategia definida es:

- Mantener las tablas actuales.
- Modernizar la experiencia.
- Integrar todo en un módulo Seguridad.
- Hacerlo multiempresa.
- Crear un motor de permisos reutilizable por todo Aero Retail Flutter.
