import 'package:localstore/localstore.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();

  // Private constructor
  DatabaseService._internal();

  // Factory method to return the same instance of the class
  factory DatabaseService() {
    return _instance;
  }

  // Localstore instance
  final Localstore db = Localstore.instance;

  // Example of a method to get a collection
  Future<Map<String, dynamic>?> getUserData() async {
    return await db.collection('user').doc('0').get();
  }
}
