import 'dart:convert';
import 'dart:developer';
import 'dart:io';
 

import 'package:flutter/material.dart';
import 'package:http/io_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

var DEBUG=false;

class checkLogin {

  //TODO connessione a db per salvataggio dati
  String username;
  String password;
  String ip;

  //recupero del ip server dal DB
  //String ip='192.168.1.86:9200';
  //________________HARDCODED_________________

  checkLogin(this.ip,this.username,this.password);

  Future<int> login() async {

    HttpClient client = new HttpClient();

    int result;

    //questa linea di codice permette di ignorare certificate non riconosciuti
    client.badCertificateCallback = ((X509Certificate cert, String host, int port) => true);

    //URL del server
    String url ='https://'+ip+':9200/';
    //ip ottenuto dalla schermata precedente con input al costruttore

    try{
      HttpClientRequest request = await client.getUrl(Uri.parse(url));  

      String basicAuth ='Basic ' + base64Encode(utf8.encode('$username:$password'));

      request.headers.set('content-type', 'application/json',);
      request.headers.set('Authorization', basicAuth);

      HttpClientResponse response = await request.close();   

      if(DEBUG)print(response);

      String reply = await response.transform(utf8.decoder).join();

      result = response.statusCode;

      if(DEBUG)print('Stato del response al login: ${response.statusCode}');
    }
    catch(exception ,stacktrace){
      log('Excpetion in server connection handled');
      //l'errore su IP server non corretto non viene visualizzato perchè tempo di risposta troppo lungo
      return 404;
    }  
  
    return Future<int>.value(result);
  }
   
}