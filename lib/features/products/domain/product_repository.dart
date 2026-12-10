import 'package:flutter_application_1/features/products/domain/product.dart';

/// CONTRATO (capa domain): qué se le puede pedir al repositorio de productos.
///
/// Es una clase `abstract`: solo declara las funciones y NO tiene código dentro.
/// El código real vive en `ProductRepositoryImpl` (capa infrastructure).
/// Gracias a esto, las capas de arriba no saben si los datos vienen de internet,
/// de una base de datos o de datos inventados para pruebas.
abstract class ProductRepository {
  /// `Future` = el resultado llega más tarde (internet tarda).
  Future<List<Product>> getProducts();
}
