import 'package:flutter_application_1/features/auth/infrastructure/remote/login_response_dto.dart';
import 'package:flutter_application_1/features/cart/infrastructure/remote/cart_item_dto.dart';
import 'package:flutter_application_1/features/products/infrastructure/remote/product_dto.dart';
import 'package:flutter_test/flutter_test.dart';

// Pruebas de los DTO: comprueban que el JSON del servidor se convierte bien.
void main() {
  group('ProductDto', () {
    test('parses a product exactly as GET /api/products returns it', () {
      // JSON real tomado del servidor.
      final dto = ProductDto.fromJson({
        'id': 1,
        'title': 'Royal Canin Maxi Puppy',
        'price': 42.5,
        'description': 'Dry food for large breed puppies.',
        'image': 'https://i.imgur.com/WkZEOU6.png',
        'category': 'Dog',
        'rating': 4.9,
        'stock': 25,
      });

      expect(dto.id, 1);
      expect(dto.title, 'Royal Canin Maxi Puppy');
      expect(dto.price, 42.5);
      expect(dto.category, 'Dog');
      expect(dto.rating, 4.9);
      expect(dto.stock, 25);
    });

    test('accepts integer numbers where a decimal is expected', () {
      // El JSON puede traer 30 en lugar de 30.0; no debe romperse.
      final dto = ProductDto.fromJson({
        'id': 2,
        'title': 'X',
        'price': 30,
        'description': '',
        'image': '',
        'category': 'Cat',
        'rating': 5,
        'stock': 1,
      });

      expect(dto.price, 30.0);
      expect(dto.rating, 5.0);
    });
  });

  group('CartItemDto', () {
    test('parses a cart item following the Swagger schema', () {
      final dto = CartItemDto.fromJson({
        'productId': 7,
        'title': 'Catit Lavender Clumping Litter',
        'price': 29.5,
        'image': 'https://i.imgur.com/8vgVmrv.png',
        'category': 'Cat',
        'quantity': 3,
      });

      expect(dto.productId, 7);
      expect(dto.price, 29.5);
      expect(dto.quantity, 3);
    });
  });

  group('LoginResponseDto', () {
    test('reads the token from the "token" field', () {
      expect(LoginResponseDto.fromJson({'token': 'abc.def.ghi'}).token, 'abc.def.ghi');
    });

    test('ignores extra user data that comes with the token', () {
      final dto = LoginResponseDto.fromJson({
        'token': 'abc',
        'user': {'firstName': 'Test', 'email': 'a@b.com'},
      });
      expect(dto.token, 'abc');
    });

    test('also finds common alternative names', () {
      expect(LoginResponseDto.fromJson({'accessToken': 'a1'}).token, 'a1');
      expect(
        LoginResponseDto.fromJson({
          'data': {'token': 'nested'},
        }).token,
        'nested',
      );
    });

    test('throws when the response has no token', () {
      expect(
        () => LoginResponseDto.fromJson({'message': 'ok'}),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
