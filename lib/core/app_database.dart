import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Abre (y crea la primera vez) la base de datos local SQLite.
///
/// SQLite NO es un servidor: es un archivo `petshop.db` guardado dentro del
/// teléfono. Los datos que se escriban ahí sobreviven aunque se cierre la app,
/// que es justo lo que pide el enunciado para los favoritos.
class AppDatabase {
  // Se guarda el Future para abrir la base UNA sola vez y reutilizarla.
  Future<Database>? _database;

  /// Acceso a la base. `??=` significa: "si todavía no existe, créala".
  Future<Database> get database => _database ??= _open();

  Future<Database> _open() async {
    // getDatabasesPath() devuelve la carpeta propia de la app donde se
    // permiten guardar bases de datos; join() arma la ruta completa.
    final path = join(await getDatabasesPath(), 'petshop.db');

    return openDatabase(
      path,
      version: 1,
      // onCreate se ejecuta SOLO la primera vez, cuando el archivo no existe.
      onCreate: (db, version) async {
        // Se guarda el producto COMPLETO (no solo el id), para que la pestaña
        // de favoritos funcione aunque no haya internet.
        await db.execute('''
          CREATE TABLE favorites (
            id INTEGER PRIMARY KEY,
            title TEXT NOT NULL,
            price REAL NOT NULL,
            description TEXT NOT NULL,
            image TEXT NOT NULL,
            category TEXT NOT NULL,
            rating REAL NOT NULL,
            stock INTEGER NOT NULL
          )
        ''');
      },
    );
  }
}
