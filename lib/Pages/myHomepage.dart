import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:newapp/Pages/loading.dart';
import 'package:newapp/Services/Stasher.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';

import '../Models/utente.dart';

import 'package:newapp/Services/DataPull.dart';
import 'package:newapp/Screens/tabBuilder.dart';

import '../Services/Database.dart';




class MyHomePage extends StatefulWidget {
  final String _routeName = '/home';

  static final hpkey = GlobalKey<_MyHomePageState>();

  String getroute() {
    return _routeName;
  }

  @override
  State<MyHomePage> createState() => _MyHomePageState();

  //costruttore
  const MyHomePage({super.key});
}

class _MyHomePageState extends State<MyHomePage> {

  String today='';

  late DateTime graph_Date; //data dei grafici visualizzati
  late String graph_Date_string; 

  late Future<List<payload>> _lista;
  String _last_pull = '0';
  late DateTime _last_date; //viene inizializzato al build della home con inistate
  int _selectedIndex = 0;
  bool _stato_OSS = false;

  //lista dei widget per la tab dashboard
  List<Widget> grafici = [];

  late String username;
  late String password;
  late String ip;

  bool stato = false;


  void _getUtente()async{
    String stringaUtente =await Stasher().readStash();
    print(stringaUtente);
    username = jsonDecode(stringaUtente)['username'];
    password = jsonDecode(stringaUtente)['password'];
    ip = jsonDecode(stringaUtente)['ip'];

    print('ip:$ip username:$username password $password');

  }

  @override
  void initState() {
    super.initState();
    //ritorna una lista di oggetti di tipo coppia con timestamp:temperatura (time:temp)
    DateTime now = new DateTime.now();
    DateTime data = new DateTime(now.year, now.month, now.day);

    graph_Date = new DateTime.now();

    //variabile per conservare il primo pull effettuato al login con inistate
    _last_date = new DateTime(now.year, now.month, now.day, now.hour, now.minute, now.second);

    final DateFormat formatter = DateFormat('yyyy-MM-dd'); 
   

    print(formatter.format(data));  

    //TODO: pesca dal DB

    WidgetsBinding.instance.addPostFrameCallback((_){
      _getUtente();
    });    
    

    //il timer serve a non fare partire immediatamente la richiesta di refresh dati
    Timer(Duration(seconds: 1), () {
       //It will redirect  after 1 seconds
       refreshDati(0);
       
    }); 
    
    //assegna la data alla variabile data dei grafici
    final DateFormat formatter1 = DateFormat('dd-MM-yyyy'); 
    graph_Date_string = formatter1.format(graph_Date);

    const oneSec = Duration(seconds:5);
    Timer.periodic(oneSec, (Timer t) => getLastPull());
    
    
  }

  Future refresh() async{
    DateTime now = new DateTime.now();
    
    final DateFormat formatter = DateFormat('yyyy-MM-dd');
    String formatted = formatter.format(graph_Date); 
    //ottiene la lista dei dati da mosstra nei graifici
    _lista = pull_Indexes(formatted,100,username,password,ip).getData(0);

    //calcola quanti secondi sono passati dall'ultimo pull
    _last_pull = '0';
    _last_date = new DateTime(
        now.year, now.month, now.day, now.hour, now.minute, now.second);

     setState(() {
      final DateFormat formatter = DateFormat('dd-MM-yyyy');
      graph_Date_string= formatter.format(graph_Date); 
      buildDashboard();
      stato=true;
    });


  }

  void cambiaData(int step){
    refreshDati(step);
  }


  //funzione richiamata in initState per inizializzare i widget di dati
  Future<void> refreshDati(int step) async{
    DateTime now = new DateTime.now();
    DateTime date = new DateTime(
        now.year, now.month, now.day, now.hour, now.minute, now.second);

    //calcola quanti secondi sono passati dall'ultimo pull
    _last_pull = '0';
    _last_date = new DateTime(
        now.year, now.month, now.day, now.hour, now.minute, now.second);

    
    if(step==0){
      //data attuale
      graph_Date = DateTime.now();
    }
    else if(step < 0){
      //si vuole tornare al giorno precedente
      graph_Date = graph_Date.subtract(Duration(days:1));

    }
    else{
      //si vuole tornare al giorno successivo
      graph_Date = graph_Date.add(Duration(days:1));
    }
    

    //formattazione per il passaggio in orario yyy-mm-dd
    final DateFormat formatter = DateFormat('yyyy-MM-dd');
    String formatted = formatter.format(graph_Date); 

    //ottiene la lista dei dati da mosstra nei graifici
    _lista = pull_Indexes(formatted,100,username,password,ip).getData(0);

    //check sul contenuto della lista se  è nullo allora lo stato del server è offline
    if (_lista != null) {
      _stato_OSS = true;
    }

    setState(() {
      final DateFormat formatter = DateFormat('dd-MM-yyyy');
      graph_Date_string= formatter.format(graph_Date); 
      print(graph_Date_string);
      
      buildDashboard();
      stato=true;
    });

    print("chiamata refresh dati ");
  }

  //funzione richiamata solo nella tab HOME per mostrare secondi da ultimo PULL DATI
  void getLastPull() {
    DateTime now = new DateTime.now();
    DateTime date = new DateTime(
        now.year, now.month, now.day, now.hour, now.minute, now.second);
    setState(() {
      _last_pull =
          ((date.millisecondsSinceEpoch - _last_date.millisecondsSinceEpoch) /
                  1000)
              .toString();
    });
  }



  void buildDashboard() {
    //TODO deve determinare quanti tipi di dati sono stati ritrovati e iterare sulla base del loro numero
    //implementato temporaneamente con dei valori bool nella lista

    //global padding for graphs
    double padding_container = 20;

    //il refresh dei dati viene effettuato nel tabbuilder

    List<bool> isTruelist = [false,false,false];

    _lista.then((value) {
      
      isTruelist = [value[0].getBool(),value[1].getBool(),value[2].getBool()];


      print(isTruelist);

      //refresh della lista per reinserire grafici aggiornati
      grafici.clear();

      //struttura per la tab in alto della scelta data
     /* grafici.add(Row(     
            mainAxisAlignment: MainAxisAlignment.start,      
            crossAxisAlignment: CrossAxisAlignment.center,    
                children: [                 
                  
                  Padding(padding: EdgeInsets.only(right: 0,left: 70,bottom: 20,top: 50),
                  child: Row(
                    children: [

                      Padding(padding: EdgeInsets.only(right: 10),
                      child:ElevatedButton(onPressed: (){refreshDati(-1);}, child: Text('<')),),
                      
                      Text(
                    graph_Date_string,
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
                  ),
                  Padding(padding: EdgeInsets.only(left: 10),
                      child:ElevatedButton(onPressed: (){refreshDati(1);}, child: Text('>')),),
                    ],
                  )
                  ),
                  
                ],
              ),);
*/

      //se isTruelist[0] risulta vero allora sono presenti dato riguardo la temperatura
      if (isTruelist[0] ) {
        //agiunge il grafico per la temperatura alla lista
        grafici.add(Container(
          padding: EdgeInsets.all(padding_container),
          child:               
                SfCartesianChart(
                                    
                  title: ChartTitle(
                      text:
                          'Grafico Temperatura'), //TODO rendere il testo generico per vari dati
                  legend: Legend(isVisible: true),
                  tooltipBehavior: TooltipBehavior(enable: true),
                  series: <ChartSeries>[
                    LineSeries<dato, num>(
                        dataSource: value[0].lista,
                        xValueMapper: (dato lista, _) => lista.time,
                        yValueMapper: (dato lista, _) => lista.val,
                        dataLabelSettings: DataLabelSettings(isVisible: false),
                        enableTooltip: true)
                  ],
                                   

                ),
          )
        );
          
      };
      

      if (isTruelist[1]) {
        //agiunge il grafico per la umidità alla lista
        grafici.add(Container(
          padding: EdgeInsets.all(padding_container),
          child:               
                SfCartesianChart(
                                    
                  title: ChartTitle(
                      text:
                          'Grafico Umidità'), 
                  legend: Legend(isVisible: true),
                  tooltipBehavior: TooltipBehavior(enable: true),
                  series: <ChartSeries>[
                    LineSeries<dato, num>(
                        dataSource: value[1].lista, //sorgente
                        xValueMapper: (dato lista, _) => lista.time,
                        yValueMapper: (dato lista, _) => lista.val,
                        dataLabelSettings: DataLabelSettings(isVisible: false),
                        enableTooltip: true)
                  ],
                ),
          )
        );
      }


     if (isTruelist[2]) {
      //agiunge il grafico per la luminosità alla lista
        //agiunge il grafico per la temperatura alla lista
        grafici.add(Container(
          padding: EdgeInsets.all(padding_container),
          child:               
                SfCartesianChart(
                                    
                  title: ChartTitle(
                      text:
                          'Grafico Luminsoità'), 
                  legend: Legend(isVisible: true),
                  tooltipBehavior: TooltipBehavior(enable: true),
                  series: <ChartSeries>[
                    LineSeries<dato, num>(
                        dataSource: value[2].lista, //sorgente
                        xValueMapper: (dato lista, _) => lista.time,
                        yValueMapper: (dato lista, _) => lista.val,
                        dataLabelSettings: DataLabelSettings(isVisible: true),
                        enableTooltip: true)
                  ],                                  

                ),
          )
        );
      }
      
      
    });

  }

  
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Home'),
      ),
      body: stato ?  buildTab(_selectedIndex,refresh,getLastPull,_stato_OSS,_last_pull,grafici,context,username) : Scaffold(
        body:Padding(padding:EdgeInsets.only(left:60,right: 60),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
        children:  [
          Row(     
            mainAxisAlignment: MainAxisAlignment.start,      
            crossAxisAlignment: CrossAxisAlignment.center,    
                children: [
                  Padding(padding: EdgeInsets.only(left: 125),
                  child: CircularProgressIndicator(),),
                  
      
                ],
              ),
      ],),
        

      )),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.shifting,
        selectedItemColor: Colors.amber[800],
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.perm_identity),
            label: 'User',
          )
        ],
      ),
    );
  }
}
