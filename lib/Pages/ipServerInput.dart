import 'package:flutter/material.dart';




class ipServerInput extends StatelessWidget {

  static String routeName = '/serverip'; 

  ipServerInput({super.key});

  final _formKey = GlobalKey<FormState>();

 @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Login'),        
      ) ,
      body: Form(
        key: _formKey,
        child: Center(
          //padding: EdgeInsets.all( 20),
          child: ListView(
              children: [
                TextFormField(
                  decoration: InputDecoration(labelText: 'Server OpenSearch ip e porta'),
                  onSaved: (value)=> ()=>{} ,//TODO richiama il services per inserire IP in database, 
                  validator: (value){
                    if(value== null || value.isEmpty){
                      return "Campo obligatorio";
                    }
                    return null;
                  },
                ),
                ElevatedButton(
                 child: Text("Procedi"),
                 onPressed: () {
                  //TODO connessione al server
                 },
               ),
              ],
          ),  
        ),

      ),
    );
  }
}