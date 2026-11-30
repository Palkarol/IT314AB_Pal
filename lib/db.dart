import 'package:postgres/postgres.dart';
import 'db_config.dart';

class Db {
  static Connection? _conn;

  static Future<Connection> get connection async {
    final existing = _conn;
    if (existing != null && existing.isOpen) return existing;
    _conn = await Connection.open(
      Endpoint(
        host: DbConfig.host,
        database: DbConfig.database,
        username: DbConfig.username,
        password: DbConfig.password,
      ),
      settings: ConnectionSettings(sslMode: SslMode.require),
    );
    return _conn!;
  }
}