import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {

  /*     Singleton Pattern.
  when the class object is called, it creates an instance. so when the class object is called multiples times, its creates new instances everytime.
  But in DB, there is gonna be need only 1 instance. if there is more then there is chance that the data might get copied and create multiple same folders of data.
  So to avoid that we use singleton pattern. */

  DBHelper._();       // using _ makes the constructor private. so no one can create an instance of this class from outside.

  static final DBHelper dbHelper = DBHelper._();   
  /* creating the function and passing the instance in it. whenever the class is called, this instance will be returned.
  now we made the instance up and make it static too. doing this we can access this SAME INSTANCE anywhere without creating the object. */

  Database? MyDB;   // creating database object.

  /// DB open (path -> if exists, open it. if not create new one)
  Future<Database> getDB() async {

    MyDB ??= await openDB();  // ?? means if it is null
    return MyDB!;             // works same as the commented code below. if MyDB is not null, MyDB is returned. if it is null, openDB() is called to create the database and then return it.

    /* if(MyDB != null){
      return MyDB!;
    } else {
      MyDB = await openDB();
      return MyDB!;
    } */
  }

  Future<Database> openDB() async {
    Directory appDirectory = await getApplicationDocumentsDirectory(); 
    String dbPath = join(appDirectory.path, 'noteDB.db');
    return await openDatabase(dbPath, onCreate:(db, version) async {
      /// Create the tables here
      db.execute( '''
        CREATE TABLE notes(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT,
          desc TEXT
        )
      ''');
      // db.execute () create n numbers of tables like this.
      
    }, version: 1);
  }

  /// ~~ All Queries ~~
  /// Insert
  Future<void> addNote({required String myTitle, required String myDesc,}) async {

    var db = await getDB();      // getting the database refrence here.
    await db.insert('notes', {
      'title': myTitle,
      'desc' : myDesc,
    });   // instead of writing the whole query, we can use insert method.
  }

  /// fetching the data
  Future<List<Map<String, dynamic>>> fetchNotes() async {    // use object when data type is known, use dynamic when data type is unknown.

    var db = await getDB();
    List<Map<String, dynamic>> myData = await db.query("notes");    // querry means select * from notes ->  * means all columns.
    return myData;
  } 

  /// Update
  Future<void> update({required int id, required String newTitle, required String newDesc}) async {
    var db = await getDB();
     await db.update('notes', {
      'title': newTitle,
      'desc' : newDesc,
    }, where: 'id=?', whereArgs: [id]);
  }
  
  /// Delete
  Future<void> delete({required int id}) async {
    var db = await getDB();
    await db.delete('notes', where: 'id=?', whereArgs: [id]);
  }




}