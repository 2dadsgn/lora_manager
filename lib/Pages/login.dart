import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:newapp/Services/Stasher.dart';

import '../Models/utente.dart';

import '../Services/Database.dart';
import '../Services/checklogin.dart';
import '../Services/serverConn.dart';


class login extends StatefulWidget {
  static String routeName = '/login';

  const login({super.key});

  @override
  State<login> createState() => _loginState();
}

class _loginState extends State<login> {
  final _formKey = GlobalKey<FormState>();
  final _pswKey = GlobalKey<FormFieldState>();  

  late String username;
  late String pass;

  late final db;

  String stringaErrore = '';

  void printMesage(String input) {
    setState(() {
      stringaErrore = input;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();    
    //crea e inizializza il database
    db = DB();
  }
  
  @override
  Widget build(BuildContext context) {

    //ottiene l'ip dalla schermata precedente
    String ip = ModalRoute.of(context)!.settings.arguments as String;
    

    return Scaffold(
      appBar: AppBar(
        title: Text('Login'),
      ),
      body: Form(
        key: _formKey, //chiave per recuperare il widget
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Center(
            child: ListView(
              children: [
                Column(
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 80, bottom: 20),
                      child: Text(
                        'Inserire le credenziali OpenSearch',
                        style: TextStyle(fontSize: 28, height: 1.5),
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(bottom: 40),
                      child: TextFormField(
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          labelText: 'Username',
                        ),
                        onSaved: (value) => username = value!,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Campo obligatorio";
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                TextFormField(
                  textAlign: TextAlign.center,
                  key: _pswKey, //chiave per recuperare il widget
                  decoration: InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  onSaved: (value) =>
                      pass = value!, //TODO implementare criptazione
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Campo obligatorio";
                    }
                    return null;
                  },
                ),
                Column(
                  children: [
                    Container(
                      padding: EdgeInsets.only(top: 30),
                      child: Text(
                        stringaErrore,
                        style: TextStyle(color: Colors.redAccent),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(20),
                      child: ElevatedButton(
                        child: Text('Login'),
                        onPressed: () async {                          
                          if (_formKey.currentState!.validate()) {

                            _formKey.currentState!.save();
                          };            

                          //TODO: inserimento in DB
                          var user1 =  Utente(username: username, password: pass,ip: ip, admin: true);
                          print('in login preso ip $ip');
                          
                          Stasher().stashIt(user1.toString()).then((value) => {
                            if(value){
                              print('Creato stash con successo')
                            }
                            else print('Stash non creato')
                          });     

                          //funzione di login, se errore imposta, messaggio tramite funzione sopra definita 
                          //l'errore su IP server non corretto non viene visualizzato perchè tempo di risposta troppo lungo
                          checkLogin(ip,username,pass).login().then((value) =>  value==200 ? Navigator.of(context).pushNamedAndRemoveUntil('/home', (Route<dynamic> route) => false) : printMesage('Errore $value Credenziali o ip errati') );  
                       }, 
                      ),
                    )
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
