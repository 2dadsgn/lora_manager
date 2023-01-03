import 'package:flutter/material.dart';

import '../Services/serverConn.dart';
import 'login.dart';

class welcome extends StatefulWidget {
  static String routeName = '/login';

  const welcome({super.key});

  @override
  State<welcome> createState() => _welcomeState();
}

class _welcomeState extends State<welcome> {
  final _formKey = GlobalKey<FormState>();
  final _pswKey = GlobalKey<FormFieldState>();
  static String ip = '';
  static String stringaErrore='';

  @override
  void initState() {
    super.initState();
    //TODO : implementare il check nel database per verificare presenza dati di login e ip server
    if(false){
      Navigator.of(context).pushNamedAndRemoveUntil('/home', (Route<dynamic> route) => false);
    }
    else{

    }
  }



  void printMesage(String input){
    setState(() {
      stringaErrore=input;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Set up'),
      ),
      body: Form(
        key: _formKey, //chiave per recuperare il widget
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: ListView(
              children: [
                Column(
                  children: [
                    Container(
                        margin: EdgeInsets.only(top: 120, bottom: 30),
                        padding: EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Container(
                              margin: EdgeInsets.only(bottom: 80),
                              child: Text(
                                'Inserire l\'indirizzo del nodo master di OpenSearch ',
                                style: TextStyle(fontSize: 28,height: 1.5),
                              ),
                            ),
                            TextFormField(
                              textAlign: TextAlign.center,
                              decoration: InputDecoration(
                                labelText: 'indirizzo Ip',
                              ),
                              onSaved: (value) => ip = value!,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Campo obligatorio";
                                }
                                return null;
                              },
                            ),
                          ],
                        )),
                  ],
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
                        child: Text('Prosegui'),
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            print("Nessun Errore");
                            _formKey.currentState!.save();
                          };                         

                          //richiama servizio di check server passando dati inseriti nel form                        
                        setState(() {
                          //serverConn(ip).connect().then((value) =>  value==true ?
                            Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => login(),
            settings: RouteSettings(
              arguments: ip,
            ),
          ),
        ) ;
                          
                          
                        });                     
                        
                       
                        

                        



                         

                          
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
