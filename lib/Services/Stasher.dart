

import 'dart:developer';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class Stasher{
  //static final file= File('file.txt');
  final filename = 'file.txt';

  Stasher();


  //Funzione per ottenere nel sistema operativo il path relativo alla app
  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();

    return directory.path;
  }


  //Funzione per salvare i dati login nel file
  Future<bool> stashIt(String input) async{
    try{
      final directory = await getApplicationDocumentsDirectory();      
      var file = await File('${directory.path}/${filename}').writeAsString(input);
      return true;
    }
    catch(exception){
      print('Errore in scrittura file');
    }
    return false;
  }


  //funzione di lettura dal file esistente
  //restituisce la stringa che deve essere riformattta in JSON
  Future<String> readStash()async{

    try{
      final directory = await getApplicationDocumentsDirectory();      
      return File('${directory.path}/${filename}').readAsString();
    }catch(exception){
      log('Errore in lettura');
    }

    return '';
  }


   //funzione di eliminazione dello stash al momento del logout
  Future<bool> deleteStash()async{

    final directory = await getApplicationDocumentsDirectory();

    try{
      File('${directory.path}/${filename}').delete();
      return true;
    }
    catch(exception){
      log('Errore in eliminazione file');
    }

    return false;

  }


  //Per verificare l'esistenza del file nel file init.dart e scegliere la giusta route
  Future<bool> exist()async{
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/${filename}').exists();
  }




}