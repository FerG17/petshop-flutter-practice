import 'dart:convert';
import 'dart:io';

import 'package:flutter_application_1/core/api_config.dart';
import 'package:flutter_application_1/core/api_exception.dart';
import 'package:flutter_application_1/core/session.dart';
import 'package:flutter_application_1/features/cart/infrastructure/remote/cart_item_dto.dart';
import 'package:http/http.dart' as http;

/// Conexión con los endpoints del carrito. Son endpoints PROTEGIDOS: sin token
/// el servidor responde 401, por eso recibe la [Session] para leer el token.
class CartApi {
  final Session session;

  const CartApi({required this.session});

  /// GET /api/cart  ->  {"count": n, "results": [ {productId, title, ...} ]}
  Future<List<CartItemDto>> getCart() async {
    final response = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}/api/cart'),
          headers: session.authHeaders, // Authorization: Bearer <token>
        )
        .timeout(ApiConfig.timeout);

    _checkStatus(response, 'Could not load your cart');

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final results = body['results'] as List;

    return results
        .map((item) => CartItemDto.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// POST /api/cart con {"productId": 1, "quantity": 2}
  ///  - quantity > 0  -> crea o actualiza el producto en el carrito
  ///  - quantity == 0 -> lo elimina del carrito
  Future<void> setQuantity(int productId, int quantity) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/api/cart'),
          headers: session.authHeaders,
          // jsonEncode convierte el Map de Dart en el texto JSON que se envía.
          body: jsonEncode({'productId': productId, 'quantity': quantity}),
        )
        .timeout(ApiConfig.timeout);

    _checkStatus(response, 'Could not update your cart');
  }

  /// Revisa el código de respuesta. Cualquier cosa que no sea 2xx es un error.
  void _checkStatus(http.Response response, String action) {
    // Problema con el token: el servidor responde 401 (sin token) o 403 (token
    // inválido o caducado; dura 24 horas). Se comprobó con el servidor real.
    if (response.statusCode == HttpStatus.unauthorized ||
        response.statusCode == HttpStatus.forbidden) {
      throw ApiException(
        'Your session expired. Please sign in again.',
        statusCode: response.statusCode,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        '$action (error ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }
  }
}
