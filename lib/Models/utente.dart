import 'dart:ffi';

class Utente {
  String username='';
   String password='';
  String ip='';
  bool admin=true;

  /*Utente({
    required this.username,
    required this.password,
    required this.ip,
    required this.admin
  });*/

  Utente();


  String get_ip(){
    return this.ip;
  }
}