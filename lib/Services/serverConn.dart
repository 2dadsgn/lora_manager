import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;


bool DEBUG=true;

class serverConn {
  final String ip;

  //TODO deve collegarsi al db e pescare dati server
  //momentaneamente inclusi qui

  serverConn(this.ip);

  Future<bool> connect() async {
     
    HttpClient client = new HttpClient();

    //questa linea di codice permette di ignorare certificate non riconosciuti
    client.badCertificateCallback = ((X509Certificate cert, String host, int port) => true);

    //URL del server
    String url ='https://192.168.1.86:9200/';
    //-------------hardcoded--------------------
    //TODO rendere inserimento da input    
    
    HttpClientRequest request = await client.getUrl(Uri.parse(url));

    //-----HARDCODED----------
    String username = 'admin';
    String pass = 'admin';
    //TODO RENDERE INSERIMENTO DA INPUT

    String basicAuth ='Basic ' + base64Encode(utf8.encode('$username:$pass'));

    request.headers.set('content-type', 'application/json',);
    request.headers.set('Authorization', basicAuth);


    HttpClientResponse response = await request.close();

    String reply = await response.transform(utf8.decoder).join();

    print(response);
    
  
    if(response.statusCode == 200){
      //server is reachable
      return Future<bool>.value(true);
    }
    else {
      return Future<bool>.value(false);
    };

  }
}
