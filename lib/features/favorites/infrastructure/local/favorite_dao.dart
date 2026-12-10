import 'package:flutter_application_1/core/app_database.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:sqflite/sqflite.dart';

/// DAO (Data Access Object): la clase que habla DIRECTAMENTE con SQLite.
///
/// Es el equivalente de `ProductApi`, pero en vez de internet usa la base de
/// datos local del teléfono. Aquí están las tres operaciones del enunciado:
/// guardar, consultar y eliminar favoritos.
class FavoriteDao {
  final AppDatabase appDatabase;

  const FavoriteDao({required this.appDatabase});

  /// Lee todas las filas de la tabla y las convierte en `Product`.
  Future<List<Product>> getFavorites() async {
    final Database database = await appDatabase.database;
    final rows = await database.query('favorites');

    return rows
        .map(
          (row) => Product(
            id: row['id'] as int,
            title: row['title'] as String,
            price: (row['price'] as num).toDouble(),
            description: row['description'] as String,
            image: row['image'] as String,
            category: row['category'] as String,
            rating: (row['rating'] as num).toDouble(),
            stock: row['stock'] as int,
          ),
        )
        .toList();
  }

  /// Inserta un producto. Si ya existía (mismo id), lo reemplaza en vez de fallar.
  Future<void> addFavorite(Product product) async {
    final Database database = await appDatabase.database;
    await database.insert(
      'favorites',
      {
        'id': product.id,
        'title': product.title,
        'price': product.price,
        'description': product.description,
        'image': product.image,
        'category': product.category,
        'rating': product.rating,
        'stock': product.stock,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Borra la fila con ese id. `?` + `whereArgs` evita inyección SQL.
  Future<void> removeFavorite(int id) async {
    final Database database = await appDatabase.database;
    await database.delete('favorites', where: 'id = ?', whereArgs: [id]);
  }
}
