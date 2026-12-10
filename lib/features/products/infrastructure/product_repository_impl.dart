import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:flutter_application_1/features/products/domain/product_repository.dart';
import 'package:flutter_application_1/features/products/infrastructure/remote/product_api.dart';

/// IMPLEMENTACIÓN del contrato `ProductRepository`.
///
/// `implements` = "me comprometo a cumplir lo que dice la interfaz". Si olvido
/// escribir `getProducts`, VS Code marca error. Aquí SÍ hay código real:
/// pide los datos al API y traduce cada DTO (formato del servidor) a un
/// `Product` (formato de la app).
class ProductRepositoryImpl implements ProductRepository {
  final ProductApi api;

  const ProductRepositoryImpl({required this.api});

  @override // @override = reemplazo la función que declara la interfaz.
  Future<List<Product>> getProducts() async {
    final dtos = await api.getProducts();

    return dtos
        .map(
          (dto) => Product(
            id: dto.id,
            title: dto.title,
            price: dto.price,
            description: dto.description,
            image: dto.image,
            category: dto.category,
            rating: dto.rating,
            stock: dto.stock,
          ),
        )
        .toList();
  }
}
