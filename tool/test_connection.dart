import 'package:postgres/postgres.dart';
import '../lib/db_config.dart';

Future<void> main() async {
  final conn = await Connection.open(
    Endpoint(
      host: DbConfig.host,
      database: DbConfig.database,
      username: DbConfig.username,
      password: DbConfig.password,
    ),
    settings: ConnectionSettings(sslMode: SslMode.require),
  );
  final result = await conn
      .execute('SELECT student_id, student_name FROM students ORDER BY student_id');
  for (final row in result) {
    print('${row[0]}  ${row[1]}');
  }
  await conn.close();
  print('Connected OK: ${result.length} students');
}