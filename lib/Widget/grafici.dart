//TODO
//creare un container generico che contenga un grafico


/*
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:newapp/Services/DataPull.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class grafico extends StatefulWidget {
  grafico(this.lista);

  final lista;

  @override
  State<grafico> createState() => _graficoState();
}

class _graficoState extends State<grafico> {
  
  @override
  Widget build(BuildContext context) {
    return Container(     
          padding: EdgeInsets.all(30),    
          child: SfCartesianChart(
      title: ChartTitle(text: 'Yearly sales analysis'), //TODO rendere il teto generico
      legend: Legend(isVisible: true),
      //tooltipBehavior: _tooltipBehavior,
      series: <ChartSeries>[
        LineSeries<payload, int>(
            name: 'Sales',
            dataSource: this.lista,
            xValueMapper: (payload valore, _) => valore.temp,
            yValueMapper: (payload time, _) => time.time,
            dataLabelSettings: DataLabelSettings(isVisible: true),
            enableTooltip: true)
      ],  
          )) ;
  }
}


*/

