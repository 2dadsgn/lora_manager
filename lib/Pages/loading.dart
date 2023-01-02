import 'dart:async';

import 'package:flutter/material.dart';



class loading extends StatefulWidget {
  const loading({super.key});

  @override
  State<loading> createState() => _loadingState();
}

class _loadingState extends State<loading> {

 
  @override
  initState() {
    // ignore: avoid_print
    print("initState Called");
  }

  @protected
  Future runInitTasks() async {
    /// Run each initializer method sequentially

    const oneSec = Duration(seconds:5);
    Timer.periodic(oneSec, (Timer t) => Navigator.pushReplacementNamed(context, '/home'));
  }

  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
