import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';

import '../Services/Stasher.dart';




//funzione per la costruzione delle TAB
  Widget buildTab(int selectedIndex, refreshDati, getLastPull, stato_OSS, last_pull,List<Widget> grafici, context,String username) {
    if (selectedIndex == 1) {
      //COSTRUISCE LA DASHBOARD
      //richiama la funzione getData con la data corrente per refreshare i contenuti
      DateTime now = new DateTime.now();
      DateTime data = new DateTime(now.year, now.month, now.day);
      final DateFormat formatter = DateFormat('yyyy-MM-dd');
      String formatted = formatter.format(data);

       

      //richiama i dati
      refreshDati(formatted);      

      //costruisce container dashboard
      return ListView(
        children: grafici,
      );
    } else if (selectedIndex == 0) {

      //COSTRUISCE LA TAB HOMEPAGE

      getLastPull();

      return SafeArea(
          child: Center(
        child:Container(
            padding: EdgeInsets.all(30),
            child: Column(children: [
             Row(     
            mainAxisAlignment: MainAxisAlignment.start,      
            crossAxisAlignment: CrossAxisAlignment.center,    
                children: [
                  Padding(padding: EdgeInsets.only(right: 25,left: 60,bottom: 50),child: Text(
                    'Statistiche OpenSearch:',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
                  ),),
                  
                ],
              ),
              Row(
                children: [
                  Text(
                    'Ultimo aggiornamento:',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    last_pull + 's fà',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                  )
                ],
              ),
              Row(
                children: [
                  Text(
                    'Stato OpenSearch:',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
                  ),
                  stato_OSS
                      ? Text(
                          'Attivo',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Colors.greenAccent),
                        )
                      : Text(
                          'Inattivo',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Colors.redAccent),
                        )
                ],
              ),
            ]),
          )
        ,
      ));
    } else {
      
      //COSTRUISCE LA TAB UTENTE

      return Scaffold(
        body:Padding(padding:EdgeInsets.only(left:60,right: 60),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
        children:  [
          Padding(padding: EdgeInsets.only(bottom: 80),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Image.asset('images/user.png',width: 250,)],
          ),),
          Row(     
            mainAxisAlignment: MainAxisAlignment.start,      
            crossAxisAlignment: CrossAxisAlignment.center,    
                children: [
                  Padding(padding: EdgeInsets.only(right: 25,left: 60),child: Text(
                    'Utente:',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
                  ),),
                  
                  Text(
                    username,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  )
                ],
              ),
              Row(     
               mainAxisAlignment: MainAxisAlignment.start,          
                children: [
                  Padding(
                    padding: EdgeInsets.only(right: 50,left: 60),
                    child:Text(
                    'IsAdmin:',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
                  ),),
                  
                  SizedBox(width: 10,height: 10,child: const DecoratedBox(decoration: const BoxDecoration(
                    color: Colors.greenAccent
                  )),)
                ],
              ),
              Row(     
               mainAxisAlignment: MainAxisAlignment.center,          
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 50),
                    child:ElevatedButton(
                      child:Text('Log out',style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),  
                      onPressed: (){

                        //rimozione dati login dal DB
                        Stasher().deleteStash().then((value) => {
                          value ? print('Cancellazione file riuscita') : print('Cancellazione file non riuscita')
                        });

                        Navigator.of(context).pushNamedAndRemoveUntil('/welcome', (Route<dynamic> route) => false);
                      },                  
                  ),)
                ],
              ),
        ],
      ),),
        

      );
    }
  }