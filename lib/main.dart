import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'Pages/myHomepage.dart';
import './Pages/login.dart';

import './Pages/Router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  WidgetsFlutterBinding.ensureInitialized();

  //disabiltare se non si usa HTTPS e SSL
  ByteData data = await PlatformAssetBundle().load('Assets/ca/client.pem');
  SecurityContext.defaultContext.setTrustedCertificatesBytes(data.buffer.asUint8List());  

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required isLoggedIn});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LoRa Viewer',
      theme: ThemeData(        
        primarySwatch: Colors.blue,
      ),
    
      onGenerateRoute: (settings) => Routerr.generateRoute(context, settings),
    );
  }
}
