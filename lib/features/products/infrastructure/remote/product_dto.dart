/// DTO (Data Transfer Object): COPIA de lo que manda el servidor, tal cual.
///
/// Los nombres y tipos son EXACTAMENTE los del JSON de `GET /api/products`:
/// {"id":1,"title":"...","price":42.5,"description":"...","image":"https://...",
///  "category":"Dog","rating":4.9,"stock":25}
///
/// Diferencia con `Product` (domain): el DTO conoce el formato JSON del
/// servidor; `Product` es lo que usa la app. Si el servidor cambia un nombre,
/// solo se cambia este archivo y el mapeo del repositorio.
class ProductDto {
  final int id;
  final String title;
  final double price;
  final String description;
  final String image;
  final String category;
  final double rating;
  final int stock;

  const ProductDto({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.image,
    required this.category,
    required this.rating,
    required this.stock,
  });

  /// `factory` = constructor que construye el objeto a partir de un Map (el JSON
  /// ya decodificado). Cada clave del JSON pasa a ser una variable.
  factory ProductDto.fromJson(Map<String, dynamic> json) {
    return ProductDto(
      id: json['id'] as int,
      title: json['title'] as String,
      // `num` porque el JSON puede traer 25 (entero) o 25.9 (decimal);
      // toDouble() lo normaliza siempre a decimal.
      price: (json['price'] as num).toDouble(),
      description: (json['description'] ?? '') as String,
      image: (json['image'] ?? '') as String,
      category: (json['category'] ?? '') as String,
      rating: ((json['rating'] ?? 0) as num).toDouble(),
      stock: (json['stock'] ?? 0) as int,
    );
  }
}
