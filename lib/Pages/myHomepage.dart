import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';

import '../Models/utente.dart';

import 'package:newapp/Services/DataPull.dart';
import 'package:newapp/Screens/tabBuilder.dart';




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

  late Future<List<payload>> _lista;
  String _last_pull = '0';
  late DateTime _last_date; //viene inizializzato al build della home con inistate
  int _selectedIndex = 0;
  bool _stato_OSS = false;

  //lista dei widget per la tab dashboard
  List<Widget> grafici = [];

  




  @override
  void initState() {
    super.initState();
    //ritorna una lista di oggetti di tipo coppia con timestamp:temperatura (time:temp)
    DateTime now = new DateTime.now();
    DateTime data = new DateTime(now.year, now.month, now.day);

    //variabile per conservare il primo pull effettuato al login con inistate
    _last_date = new DateTime(now.year, now.month, now.day, now.hour, now.minute, now.second);

    final DateFormat formatter = DateFormat('yyyy-MM-dd');  

    print(formatter.format(data));  
    
    refreshDati(formatter.format(data));
  }


  //funzione richiamata in initState per inizializzare i widget di dati
  Future<void> refreshDati(String time) async{
    DateTime now = new DateTime.now();
    DateTime date = new DateTime(
        now.year, now.month, now.day, now.hour, now.minute, now.second);

    //calcola quanti secondi sono passati dall'ultimo pull
    _last_pull = '0';
    _last_date = new DateTime(
        now.year, now.month, now.day, now.hour, now.minute, now.second);

    //ottiene la lista dei dati da mosstra nei graifici
    _lista = pull_Indexes(time,10).getData();

    if (_lista != null) {
      _stato_OSS = true;
    }

    setState(() {
      today=time;
      buildDashboard();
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
      isTruelist = payload.getBools();

      print(isTruelist);

    //refresh della lista per reinserire grafici aggiornati
    grafici.clear();

    //se isTruelist[0] risulta vero allora sono presenti dato riguardo la temperatura
    if (isTruelist[0] ) {
      //agiunge il grafico per la temperatura alla lista
     

      grafici.add(Container(
          padding: EdgeInsets.all(padding_container),
          child: 
            FutureBuilder<List<payload>>(
            future: _lista,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
               
                return SfCartesianChart(
                                    
                  title: ChartTitle(
                      text:
                          'Grafico Temperatura'), //TODO rendere il testo generico per vari dati
                  legend: Legend(isVisible: true),
                  tooltipBehavior: TooltipBehavior(enable: true),
                  series: <ChartSeries>[
                    LineSeries<payload, num>(
                        dataSource: snapshot.data,
                        xValueMapper: (payload sales, _) => sales.time,
                        yValueMapper: (payload sales, _) => sales.temp,
                        dataLabelSettings: DataLabelSettings(isVisible: false),
                        enableTooltip: true)
                  ],
                                   
                  );               

              } else if (snapshot.hasError) {
                return Text('${snapshot.error}');
              }
              // By default, show a loading spinner.
              return const CircularProgressIndicator();
            },
          )
          ) );
          
    }
    ;

    if (isTruelist[1]) {
      //agiunge il grafico per la luce alla lista
      grafici.add(Container(
          padding: EdgeInsets.all(padding_container),
          child: FutureBuilder<List<payload>>(
            future: _lista,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return SfCartesianChart(
                  title: ChartTitle(
                      text:
                          'Grafico Luminosità'), //TODO rendere il testo generico per vari dati
                  legend: Legend(isVisible: true),
                  //tooltipBehavior: _tooltipBehavior,
                  series: <ChartSeries>[
                    LineSeries<payload, num>(
                        name: 'Sales',
                        dataSource: snapshot.data,
                        xValueMapper: (payload sales, _) => sales.time,
                        yValueMapper: (payload sales, _) => sales.luce,
                        dataLabelSettings: DataLabelSettings(isVisible: true),
                        enableTooltip: true)
                  ],
                  primaryXAxis: NumericAxis(
                    edgeLabelPlacement: EdgeLabelPlacement.shift,
                  ),
                );
              } else if (snapshot.hasError) {
                return Text('${snapshot.error}');
              }
              // By default, show a loading spinner.
              return const CircularProgressIndicator();
            },
          )));
    }


    if (isTruelist[2]) {
      //agiunge il grafico per la umidità alla lista
      grafici.add(Container(
          padding: EdgeInsets.all(padding_container),
          child: 
            FutureBuilder<List<payload>>(
            future: _lista,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
               
                return SfCartesianChart(
                                    
                  title: ChartTitle(
                      text:
                          'Grafico Umidità'), //TODO rendere il testo generico per vari dati
                  legend: Legend(isVisible: true),
                  tooltipBehavior: TooltipBehavior(enable: true),
                  series: <ChartSeries>[
                    LineSeries<payload, num>(
                        dataSource: snapshot.data,
                        xValueMapper: (payload sales, _) => sales.time,
                        yValueMapper: (payload sales, _) => sales.hum,
                        dataLabelSettings: DataLabelSettings(isVisible: false),
                        enableTooltip: true)
                  ],
                                   
                  );               

              } else if (snapshot.hasError) {
                return Text('${snapshot.error}');
              }
              // By default, show a loading spinner.
              return const CircularProgressIndicator();
            },
          )
          ) );
    }
      
    });

  }

  
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Home'),
      ),
      body:  buildTab(_selectedIndex,refreshDati,getLastPull,_stato_OSS,_last_pull,grafici,context),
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
