/// MODELO (capa domain): lo que la app entiende por "producto".
///
/// No sabe nada de JSON, de internet ni de bases de datos. Solo describe los
/// datos que usan las pantallas. Si el servidor cambia el nombre de un campo,
/// este archivo NO se toca (eso lo absorbe el DTO).
class Product {
  // `final` = una vez creado el objeto, estos valores ya no cambian.
  final int id;
  final String title;
  final double price;
  final String description;
  final String image; // URL de la imagen
  final String category;
  final double rating;
  final int stock;

  // `required` = al crear un Product es OBLIGATORIO dar todos estos datos.
  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.image,
    required this.category,
    required this.rating,
    required this.stock,
  });
}
