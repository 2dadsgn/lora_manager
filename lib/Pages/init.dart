import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:newapp/Models/utente.dart';
import 'package:newapp/Services/Stasher.dart';
import 'package:shared_preferences/shared_preferences.dart';



class init extends StatefulWidget {
  const init({super.key});

  @override
  State<init> createState() => _initState();

  
}

class _initState extends State<init> {


  

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    startTimer();
    
  }

 /* Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
              image: AssetImage('images/intecs.png'),
              fit: BoxFit.fitWidth),
        ),
      ),
    );*/
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body:Padding(padding:EdgeInsets.only(left:60,right: 60),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
        children:  [
          Padding(padding: EdgeInsets.only(bottom: 50),
          child: Image.asset('images/intecs.png',width: 200,),
          ),
          Row(     
            mainAxisAlignment: MainAxisAlignment.start,      
            crossAxisAlignment: CrossAxisAlignment.center,    
                children: [
                  Padding(padding: EdgeInsets.only(left: 125),
                  child: CircularProgressIndicator(),),
                  
      
                ],
              ),
      ],),
        

      ));
  }





  void startTimer() {
    Timer(Duration(seconds: 3), () {
      navigateUser(); //It will redirect  after 3 seconds
    });
  }

  void navigateUser() async{
    //SharedPreferences prefs = await SharedPreferences.getInstance();
    //var status = prefs.getBool('isLoggedIn') ?? false;
    //print(status);

    Stasher().exist().then((value) => {
      if (value){
        Navigator.of(context).pushNamedAndRemoveUntil('/home', (Route<dynamic> route) => false)
      }
      else{
        Navigator.of(context).pushNamedAndRemoveUntil('/welcome', (Route<dynamic> route) => false)
      }
    });




  }




}