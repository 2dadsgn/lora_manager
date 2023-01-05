import 'init.dart';
import 'welcome.dart';

import './myHomepage.dart';
import './login.dart';
import 'package:flutter/material.dart';

import './loading.dart';
 
abstract class Routerr {
 static Route<dynamic> generateRoute(BuildContext context, RouteSettings settings) {
 
   switch (settings.name) {
     case '/login':
       return MaterialPageRoute(
         builder: (context) => login(),
         settings: settings);
       break;
 
     case '/home':
       return MaterialPageRoute<String>(
         builder: (context) => MyHomePage(),
         settings: settings);
       break;
      
      case '/welcome':
       return MaterialPageRoute<String>(
         builder: (context) => welcome(),
         settings: settings);
       break;
 
     default:
       return MaterialPageRoute(
         builder: (context) => init(),
         settings: settings);
       break;
   }
 }
}
