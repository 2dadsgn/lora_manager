import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';


bool DEBUG =true;
bool DEBUG_pull =false;



//shema della lista dati che verrà passatta alla Dashboard builder
/*
  INDICE 0 CONTIENE LA LISTA DEI DATI RIGUARDO LA TEMPERATURA
  INDICE 1 CONTIENE LA LISTA DEI DATI RIGUARDO LA UMDIITA
  INDICE 2 CONTIENE LA LISTA DEI DATI RIGUARDO LA LUMINSOTIA

  OGNI ELEMENTO DELLA LISTA DI TIPO PAYLOAD CONTERRà UNA STRINGA AD INDICARE IL TIPO DI DATO E LA LISTA DI OGGETTI DI TIPO 'DATO'
*/



//oggetto dato per l'inserimento dei singoli dati
class dato {

  late String timestamp;

  num val=999;

  late int time;


  void setVal(var input) {
    this.val = input;
  }  
}

//oggetto payload che conterrà la lista di oggetti(dati)
class payload {
  late String tipo;
  late List<dato> lista;

  //valori bool per presenza dati
  bool _isAvailable=false;

  //count dei dati ottenuti dal PULL
  num num_ottenuti=0;

  void azzeraContoprelievo(){
    num_ottenuti=0;
  }


  void setBool(bool val) {
    _isAvailable=val;
  }

  bool getBool() {
    return _isAvailable;
  }

  payload(var input){
    this.tipo = input;
    lista = [];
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

    List<payload> Mappa=[];    

    DateTime now = new DateTime.now(); 
    String formattedDate = DateFormat.H().format(now);

    //reset di sicurezza della lista per evitare sovrascritture
    Mappa.clear();

    Mappa = [payload('temperatura'),payload('umidità'),payload('luminosità')];

    print('Algoritmo di retrieve DATA');

    //TODO implementare controllo su data nel passato, in tal caso effettua iterazione completa delle 24 ore
    for (var i=0; i < 25 ; i++) {
      
      //inizializza variabili di appoggio per media dati
      num temp_T=0;
      num temp_L=0;
      num temp_H=0;      

      //Ricorda data è la data passata dalla homepage
      var rawData = await _pullData(data+'T'+i.toString());


      //rawData[i]['_source']['temperatura'];  

      for (var element in rawData) {

        //media dei valori 
        //vengono esclusi i valori nulli segnalati con 999
        if(element['_source']['temperatura']!=999 && element['_source']['temperatura']!=null  ){
          temp_T += element['_source']['temperatura'];
          Mappa[0].num_ottenuti++;
          Mappa[0].setBool(true);
        };

        if(element['_source']['luminosità']!=999 && element['_source']['luminosità']!=null ){
          temp_L += element['_source']['luminosità'];
          Mappa[2].num_ottenuti++;
          Mappa[2].setBool(true);
        };

        if(element['_source']['umidità']!=999 && element['_source']['umidità']!=null ){
          temp_H += element['_source']['umidità'];
          Mappa[1].num_ottenuti++;
          Mappa[1].setBool(true);
        };   
                        
      }

      //effettua media del dato per la ora 'i'
      temp_T/= Mappa[0].num_ottenuti;
      temp_H/= Mappa[1].num_ottenuti;
      temp_L/= Mappa[2].num_ottenuti; 

      Mappa[0].azzeraContoprelievo(); 
      Mappa[1].azzeraContoprelievo();  
      Mappa[2].azzeraContoprelievo();  

      //aggiunta valori all'oggetto payload

      //temperatura
      //catch sulla possibilità di assenza dati      
      if(temp_T.isNaN){
        Mappa[0].lista.add(dato());      
        Mappa[0].lista[i].setVal(0);
        Mappa[0].lista[i].time=i;
      }
      else{
        Mappa[0].lista.add(dato());      
        Mappa[0].lista[i].setVal(temp_T);
        Mappa[0].lista[i].time=i;
      }
      
      //umidità
      //catch sulla possibilità di assenza dati   
      if(temp_H.isNaN){
        Mappa[1].lista.add(dato());      
        Mappa[1].lista[i].setVal(0);
        Mappa[1].lista[i].time=i;
      }
      else{
        Mappa[1].lista.add(dato());      
        Mappa[1].lista[i].setVal(temp_H);
        Mappa[1].lista[i].time=i;
      }

      //luminosità
      //catch sulla possibilità di assenza dati   
      if(temp_L.isNaN){
        Mappa[2].lista.add(dato());      
        Mappa[2].lista[i].setVal(0);
        Mappa[2].lista[i].time=i;
      }
      else{
        Mappa[2].lista.add(dato());      
        Mappa[2].lista[i].setVal(temp_L);
        Mappa[2].lista[i].time=i;
      }
      
      //debug sul valore temperatura aggiunto
      if(DEBUG && Mappa[0].getBool()) print('valori media temperatura $temp_T ad ora $i');
      if(DEBUG && Mappa[0].getBool()) print('valore temperatura aggiunto ${Mappa[0].lista[i].val} ad ora ${i}');
      print('');
      if(DEBUG && Mappa[1].getBool()) print('valori media umidità $temp_H ad ora $i');
      if(DEBUG && Mappa[1].getBool()) print('valore umidità aggiunto ${Mappa[1].lista[i].val} ad ora ${i}');
      print('');
      if(DEBUG && Mappa[2].getBool()) print('valori media luminosità $temp_L ad ora $i');
      if(DEBUG && Mappa[2].getBool()) print('valore luminosità aggiunto ${Mappa[2].lista[i].val} ad ora ${i}');

          
    }
    if(DEBUG) print("funzione getDati di DAtaPull finita");

    return Future.value(Mappa);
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

      

      if(DEBUG_pull){
        print('Body del pull data: '+reply);
        print('Stato del response al Pull data: ${response.statusCode}');
        print("richiesta partita");
        print(this.ip);
        print(timeRequested);
        print(url);
        print('Response status: ${response.statusCode}');
        print('Response body: ${response}');       
      }

      //conversione da JSON a list per il body del response
      json_resp_body= jsonDecode(reply);
      //lista di oggetti ritornati nel body
      lista_dati.clear();
      lista_dati = json_resp_body['hits']['hits'];    

      return lista_dati;
    }
    catch(exception ,stacktrace){
      log('Excpetion in server connection handled');
      //l'errore su IP server non corretto non viene visualizzato perchè tempo di risposta troppo lungo
    }  
   
   //dovrebbe ritornare una lsita vuota e segnalarlo
   return lista_dati;

    
  }
}
