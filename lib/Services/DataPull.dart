import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';


bool DEBUG =true;

//classe per a lista oggetti passata alla dashboard

class payload {
  late String timestamp;
  num temp=999;
  num hum=999;
  num luce=999;
  late int time;

  //valori bool per presenza dati
  static bool _isTemp = false;
  static bool _isHum = false;
  static bool _isluce = false;

  //count dei dati ottenuti dal PULL
  static num num_ottenuti_T=0;
  static num num_ottenuti_L=0;
  static num num_ottenuti_H=0;

  static void azzeraContoprelievo(){
    num_ottenuti_T=0;
    num_ottenuti_L=0;
    num_ottenuti_H=0;
  }


  static void setBools(String stringa) {
    if (stringa == 'temp') {
      _isTemp = true;
    } else if (stringa == 'luce') {
      _isluce = true;
    } else {
      _isHum = true;
    }
  }

  static List<bool> getBools() {
    return [_isTemp, _isluce, _isHum];
  }

  void setTemp(var input) {
    this.temp = input;
  }

  void setHum(var input) {
    this.temp = input;
  }

  void setLight(var input) {
    this.luce = input;
  }

  
}



class pull_Indexes {
  //costruttore
  pull_Indexes(this.data,this.num_dati_richiesti);

  String data;
  int num_dati_richiesti;

  var lista = new Map();

  //------------!------------
  //------------!------------
  //hardcoded ip to remove once deployed

  String ip = '192.168.1.86:9200';

  //------------!------------
  //------------!-------------

  //funzione per richiamare i dati e convertirli in lsita
  Future<List<payload>> getData() async {
    //lista dove inserire chiave:valore (@timestamp:temperatura)
    List<payload> dati = [];

    DateTime now = new DateTime.now(); 
    String formattedDate = DateFormat.H().format(now);

    dati.clear();

    print('Algoritmo di retrieve DATA');

    //TODO implementare controllo su data nel passato, in tal caso effettua iterazione completa delle 24 ore
    for (var i=0; i < (int.parse(formattedDate)+1) ; i++) {
      //richiama la funzione tante volte quante le ore trascorse della giornata
      print(int.parse(formattedDate));
      //inizializza variabili di appoggio per media dati
      num temp_T=0;
      num temp_L=0;
      num temp_H=0;      

      //Ricorda data è la data passata dalla homepage
      var rawData = await _pullData(data+'T'+i.toString());

      //TODO
      //controllo se nell'ora ci sono dati altrimenti salta
      
      rawData[i]['_source']['temperatura'];

      //aggiunge un oggetto payload vuoto
      dati.add(payload());     

      for (var element in rawData) {

        print('');
        print(' valore di element in RAW list: ${element['_source']['temperatura']}');
        print('');

        //media dei valori 
        //vengono esclusi i valori nulli segnalati con 999
        if(element['_source']['temperatura']!=999){
          temp_T += element['_source']['temperatura'];
          payload.num_ottenuti_T++;
        };

        if(element['_source']['luminosità']!=999){
          temp_L += element['_source']['luminosità'];
          payload.num_ottenuti_L++;
        };

        if(element['_source']['umidità']!=999){
          temp_H += element['_source']['umidità'];
          payload.num_ottenuti_H++;
        };     

        //imposta i valori a true se valori esistono, per segnalare al costruttore  dashboardBuilder() di realizzare i grafici
        if(element['_source']['temperatura'] !=999){
          payload.setBools('temp');
        }
        if(element['_source']['luminosità'] !=999){
          payload.setBools('hum');
        }
        if(element['_source']['umidità'] !=999){
          payload.setBools('luce');
        }      
                        
      }
      print("valore num_ottenuti_T ${payload.num_ottenuti_T}");
      //effettua media del dato per la ora 'i'
      temp_T/= payload.num_ottenuti_T;
      temp_L/= payload.num_ottenuti_L;
      temp_H/= payload.num_ottenuti_H; 

      payload.azzeraContoprelievo();   

      //aggiunge valori all'oggetto payload
      dati[i].setTemp(temp_T);
      dati[i].setLight(temp_L);
      dati[i].setHum(temp_H);  
      //aggiunge l'ora
      dati[i].time=i;

      if(DEBUG) print('valori media $temp_T ad ora $i');
      if(DEBUG) print('valori aggiunti ${dati[i].temp} ad ora ${dati[i].time}');

          
    }
    if(DEBUG) print("funzione getDati di DAtaPull finita");

    return dati;
  }

  ///______________________________________________________________________________________________________________________________
  //funzione per il pulling dei dati richiesti

  //http richiesta per ottenere la lista dati del giorno
  Future<List> _pullData(String timeRequested) async {
    

    List lista_dati=[];

    /*WidgetsFlutterBinding.ensureInitialized();
    // Open the database and store the reference.
    final database = openDatabase(
      // Set the path to the database. Note: Using the `join` function from the
      // `path` package is best practice to ensure the path is correctly
      // constructed for each platform.
      join(await getDatabasesPath(), 'lora_db.db'),
      onCreate: (db, version) {
        // Run the CREATE TABLE statement on the database.
        return db.execute(
          'CREATE TABLE user(username INTEGER PRIMARY KEY, password TEXT, ip TEXT, isAdmin TEXT)',
        );
      },
      // Set the version. This executes the onCreate function and provides a
      // path to perform database upgrades and downgrades.
      version: 1,
    );*/

    

    //TODO []
    //------------!-------------
    /* Implementare un controllo sugli indici per controllare quelli esistenti
    e se l'indice da interrogare è aperto ( disponibile ) */
    //------------!-------------



    HttpClient client = new HttpClient();

    int result;
    var json_resp_body;
    //questa linea di codice permette di ignorare certificate non riconosciuti
    client.badCertificateCallback = ((X509Certificate cert, String host, int port) => true);

    

    try{

      //URL del server con porta!
      //TODO
      //implementare pesca dalla schermata login oppure dal DB
      String url ='https://${ip}/_search?q=@timestamp:${timeRequested}&size=${num_dati_richiesti}';
      

      HttpClientRequest request = await client.getUrl(Uri.parse(url));  

      //TODO implementare pesca del login dal DB
      String basicAuth ='Basic ' + base64Encode(utf8.encode('admin:admin'));

      request.headers.set('content-type', 'application/json',);
      request.headers.set('Authorization', basicAuth);

      HttpClientResponse response = await request.close();   

      String reply = await response.transform(utf8.decoder).join();
      

      result = response.statusCode;

      print('Body del pull data: '+reply);

      print('Stato del response al Pull data: ${response.statusCode}');

      if(DEBUG){
      print("richiesta partita");
      print(this.ip);
      print(timeRequested);
      print(url);
      print('Response status: ${response.statusCode}');
      print('Response body: ${response}');

      //conversione da JSON a list per il body del response
      json_resp_body= jsonDecode(reply);
      //lista di oggetti ritornati nel body
      lista_dati.clear();
      lista_dati = json_resp_body['hits']['hits'];

      return lista_dati;
    }
    }
    catch(exception ,stacktrace){
      log('Excpetion in server connection handled');
      //l'errore su IP server non corretto non viene visualizzato perchè tempo di risposta troppo lungo
    }  
   
   return lista_dati;

    
  }
}
