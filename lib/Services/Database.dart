import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../Models/utente.dart';

class DB{

  static var database;

  DB(){
    initDB();
  }

  static void initDB () async{
    // Avoid errors caused by flutter upgrade.
    // Importing 'package:flutter/widgets.dart' is required.
    WidgetsFlutterBinding.ensureInitialized();
    // Open the database and store the reference.
    database = openDatabase(
      // Set the path to the database. Note: Using the `join` function from the
      // `path` package is best practice to ensure the path is correctly
      // constructed for each platform.
      join(await getDatabasesPath(), 'lora_database.db'),
      onCreate: (db, version) {
       // Run the CREATE TABLE statement on the database.
       return db.execute(
         'CREATE TABLE utenti(id TEXT PRIMARY KEY, password TEXT,ip TEXT, admin TEXT)',
        );
      },
      version: 1,
    );    

    
  }

  static Future<void> insertUtente(Utente user) async {
    // Get a reference to the database.
    final db = await database;

    // Insert the Dog into the correct table. You might also specify the
    // `conflictAlgorithm` to use in case the same dog is inserted twice.
    //
   // In this case, replace any previous data.
    await db.insert(
     'utenti',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteUtente(String id) async {
  // Get a reference to the database.
  final db = await database;

  // Remove the Dog from the database.
  await db.delete(
    'utenti',
    // Use a `where` clause to delete a specific dog.
    where: 'id = ?',
    // Pass the Dog's id as a whereArg to prevent SQL injection.
    whereArgs: [id],
  );
}


static Future<List<Utente>> Utenti() async {
  // Get a reference to the database.
  final db = await database;

  // Query the table for all The Dogs.
  final List<Map<String, dynamic>> maps = await db.query('utenti');

  // Convert the List<Map<String, dynamic> into a List<Dog>.
  return List.generate(maps.length, (i) {
    return Utente(
      username: maps[i]['username'],
      password: maps[i]['password'],
      ip: maps[i]['ip'],
      admin: maps[i]['admin'],
    );
  });
}

}