import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:flutter_application_1/features/products/domain/product_repository.dart';

/// CASO DE USO (capa application): UNA acción que el usuario puede hacer.
///
/// Aquí solo reenvía al repositorio, pero existe para que las pantallas y los
/// ViewModels dependan de "acciones" y no de detalles técnicos. Fíjate que solo
/// conoce la INTERFAZ `ProductRepository`, nunca la API ni `http`.
class GetProductsUseCase {
  final ProductRepository repository;

  const GetProductsUseCase({required this.repository});

  Future<List<Product>> execute() {
    return repository.getProducts();
  }
}
