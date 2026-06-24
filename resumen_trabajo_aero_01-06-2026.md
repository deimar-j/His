# Resumen de trabajo - AERO Flutter/FastAPI

Fecha: 01/06/2026

## Objetivo trabajado hoy

Trabajamos en estas fases del proyecto Flutter:

1. Implementar persistencia de sesión.
2. Cargar permisos automáticamente después del login.
3. Preparar el Dashboard para mostrar módulos según permisos.
4. Dejar pendiente Clientes y Financeiro para continuar después.

---

## Estado actual

La app Flutter ya compila y abre la pantalla de Login.

El login llega a la API y responde correctamente, pero falla al cargar permisos.

Error actual en Flutter:

```text
Erro ao carregar permissões
```

Después de agregar prints en `api_service.dart`, se confirmó:

```text
URL PERMISSOES: http://10.11.12.29:8000/usuarios/ADMIN/permissoes
STATUS PERMISSOES: 500
BODY PERMISSOES: Internal Server Error
```

También en Swagger el endpoint devuelve:

```text
GET /usuarios/ADMIN/permissoes
500 Internal Server Error
```

Conclusión: el error ya no está en Flutter. Está en el backend FastAPI, específicamente en el endpoint:

```text
GET /usuarios/{nome}/permissoes
```

---

## Archivos Flutter corregidos

### lib/services/api_service.dart

Debe tener la clase:

```dart
class ApiService {
```

No debe tener `SessionService`.

El problema de hoy fue que por error se había pegado código de `SessionService` dentro de `api_service.dart`.

### lib/services/session_service.dart

Quedó usando `SharedPreferences` para guardar:

- usuario logado
- permissões

Métodos principales:

```dart
login()
setPermissoes()
carregarSessao()
logout()
temPermissao()
temAlgumaPermissao()
```

### lib/models/usuario_logado.dart

Se corrigió agregando:

```dart
Map<String, dynamic> toJson()
```

Ese método era necesario porque `SessionService` guarda el usuario con:

```dart
jsonEncode(usuario.toJson())
```

### lib/main.dart

Debe evitar usar `home:` y la ruta `/` al mismo tiempo.

Correcto:

```dart
home: const LoginScreen(),

routes: {
  '/dashboard': (context) => const DashboardScreen(),
  '/clientes': (context) => const ClientesScreen(),
},
```

No usar:

```dart
'/': (context) => const DashboardScreen(),
```

si ya existe `home:`.

---

## Problemas encontrados y corregidos

### 1. api_service.dart tenía la clase incorrecta

Error:

```text
'SessionService' is imported from both api_service.dart and session_service.dart
```

Causa:

`api_service.dart` tenía:

```dart
class SessionService
```

en vez de:

```dart
class ApiService
```

Solución:

Se corrigió `api_service.dart`.

---

### 2. UsuarioLogado no tenía toJson()

Error:

```text
The method 'toJson' isn't defined for the type 'UsuarioLogado'
```

Solución:

Agregar `toJson()` en `lib/models/usuario_logado.dart`.

Verificación usada:

```bash
findstr /n "toJson" lib\models\usuario_logado.dart
```

Resultado correcto:

```text
35:  Map<String, dynamic> toJson() {
```

---

### 3. main.dart tenía conflicto de rutas

Error en pantalla roja:

```text
If the home property is specified, the routes table cannot include an entry for "/"
```

Solución:

Quitar la ruta:

```dart
'/': (context) => const DashboardScreen(),
```

---

### 4. API estaba corriendo solo en localhost

FastAPI estaba iniciado así:

```bash
uvicorn main:app --reload
```

Eso levanta en:

```text
http://127.0.0.1:8000
```

Pero Flutter usa:

```text
http://10.11.12.29:8000
```

Solución:

Levantar FastAPI así:

```bash
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

---

## Pendiente para mañana

### 1. Corregir endpoint de permisos en FastAPI

Endpoint con error:

```text
GET /usuarios/ADMIN/permissoes
```

Estado actual:

```text
500 Internal Server Error
```

Hay que revisar en FastAPI el código parecido a:

```python
@app.get("/usuarios/{nome}/permissoes")
def get_permissoes(nome: str):
    ...
```

Mañana hay que copiar el traceback de Uvicorn después de ejecutar en Swagger:

```text
http://10.11.12.29:8000/docs
```

y probar:

```text
GET /usuarios/ADMIN/permissoes
```

Buscar en la terminal algo como:

```text
Traceback
```

Ahí estará el error real: SQL, campo inexistente, tabla incorrecta, conexión Firebird, etc.

---

## Código temporal de debug en Flutter

En `api_service.dart`, método de permisos:

```dart
static Future<List<dynamic>> getPermissoesUsuario(String nome) async {
  final url = Uri.parse('$baseUrl/usuarios/$nome/permissoes');

  final response = await http.get(url);

  print('URL PERMISSOES: $url');
  print('STATUS PERMISSOES: ${response.statusCode}');
  print('BODY PERMISSOES: ${response.body}');

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  }

  throw Exception('Erro ao carregar permissões');
}
```

Cuando el backend esté corregido, remover o trocar `print` por `debugPrint`.

---

## Próximo orden de trabajo

1. Corregir endpoint de permisos en FastAPI.
2. Confirmar que devuelve `STATUS 200`.
3. Ver el formato del JSON de permisos.
4. Ajustar `SessionService.temPermissao()` según el campo real devuelto por la API.
5. Probar Dashboard mostrando módulos según permisos.
6. Seguir con pantalla Clientes:
   - consulta
   - nuevo
   - editar
   - foto
7. Financeiro al final.
