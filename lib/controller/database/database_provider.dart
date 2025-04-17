import 'package:dekaza_app/controller/database/card_database.dart';

class DatabaseProvider {
  static final DatabaseProvider _instance = DatabaseProvider._internal();

  factory DatabaseProvider() => _instance;

  DatabaseProvider._internal();

  final AppDatabase database = AppDatabase();
}
