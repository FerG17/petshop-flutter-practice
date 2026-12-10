import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/core/api_exception.dart';
import 'package:flutter_application_1/features/products/application/get_products_use_case.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';

/// ViewModel de la pestaña Productos.
///
/// Guarda el estado (lista, cargando, error) y avisa con `notifyListeners()`
/// para que la pantalla se redibuje. NO conoce el API: solo el caso de uso.
class ProductsViewModel extends ChangeNotifier {
  final GetProductsUseCase getProducts;

  ProductsViewModel({required this.getProducts}) {
    load(); // apenas se crea, empieza a pedir los productos
  }

  List<Product> products = [];
  bool isLoading = false;
  String? errorMessage;

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners(); // 1) la pantalla muestra el círculo de carga

    try {
      products = await getProducts.execute();
    } catch (error) {
      // Sin este try/catch, un fallo de red dejaría el círculo girando siempre.
      errorMessage = describeError(error);
    }

    isLoading = false;
    notifyListeners(); // 2) la pantalla muestra la lista (o el error)
  }
}
