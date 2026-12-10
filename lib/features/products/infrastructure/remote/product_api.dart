import 'dart:convert';
import 'dart:io';

import 'package:flutter_application_1/core/api_config.dart';
import 'package:flutter_application_1/core/api_exception.dart';
import 'package:flutter_application_1/features/products/infrastructure/remote/product_dto.dart';
import 'package:http/http.dart' as http;

/// Aquí está la CONEXIÓN REAL con internet para los productos.
/// (El service locator solo se encarga de entregar esta clase a quien la pida.)
class ProductApi {
  /// GET /api/products  ->  {"count": 7, "results": [ {...}, {...} ]}
  Future<List<ProductDto>> getProducts() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/products');

    // `await` pausa SOLO esta función hasta que llegue la respuesta;
    // la pantalla sigue respondiendo. `.timeout` evita esperar eternamente.
    final response = await http.get(uri).timeout(ApiConfig.timeout);

    if (response.statusCode != HttpStatus.ok) {
      throw ApiException(
        'Could not load the products (error ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    // jsonDecode convierte el texto del JSON en Map/List de Dart.
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final results = body['results'] as List;

    // Cada elemento de "results" se convierte en un ProductDto.
    return results
        .map((item) => ProductDto.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
