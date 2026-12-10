# PetShop (Flutter) — proyecto de práctica

App móvil de una tienda de mascotas hecha en Flutter, con arquitectura por capas.
Se creó como práctica para el caso **PetShop** del curso de Aplicaciones para Dispositivos Móviles (CC238).

## Qué hace

| Pantalla | Qué muestra | De dónde salen los datos |
|---|---|---|
| **Login** | Correo y contraseña, con mensajes de error claros | `POST /api/users/login` |
| **Products** | Lista (imagen, nombre, precio) y detalle (+ descripción, stock, cantidad, favoritos, carrito) | `GET /api/products` |
| **Favorites** | Productos marcados, con opción de eliminar | SQLite local (persisten al cerrar la app) |
| **Cart** | Productos con cantidad (+/−), eliminar y total | `GET` / `POST /api/cart` (con token) |

API: `https://petapi-591531460223.us-central1.run.app` (documentación Swagger en `/api-docs/`).

## Estructura (`lib/`)

```
core/                       piezas compartidas
  api_config.dart           URL base y tiempo máximo de espera
  api_exception.dart        errores del API -> mensajes claros para el usuario
  session.dart              token JWT, solo en memoria
  app_database.dart         abre la base SQLite local
  service_locator.dart      get_it: fabrica y entrega los objetos
  widgets/                  imagen de red y vista de error reutilizables
features/
  auth/  products/  favorites/  cart/      cada una con 4 capas:
    domain/                 modelo + interfaz del repositorio (sin código de red)
    infrastructure/         DTO, API (http) o DAO (SQLite) e implementación del repositorio
    application/            un caso de uso por acción del usuario
    presentation/           ViewModel (ChangeNotifier) + pantallas
  main/                     las 3 pestañas (Products / Favorites / Cart)
```

El recorrido de un dato: `endpoint -> Api -> DTO -> RepositoryImpl -> UseCase -> ViewModel -> Page`.
Cada capa solo conoce a la de adentro: la pantalla nunca llama a `http` directamente.

## Cómo ejecutarlo

```
flutter pub get
flutter devices
flutter run -d <id-del-dispositivo>
```

Para iniciar sesión hace falta una cuenta del API (se puede crear con `POST /api/users/register`
desde el Swagger). El token se obtiene en cada login y vive solo en memoria.

## Pruebas

```
flutter analyze
flutter test
```

Las pruebas usan repositorios falsos en memoria (no necesitan internet) y cubren los DTO,
la lógica de los ViewModels y el comportamiento de las pantallas.

## Entrega

Antes de comprimir el proyecto: `flutter clean`.
