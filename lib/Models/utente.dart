import 'dart:ffi';

//elimnato il final dalle variabilo per possibile conflitto se effettuo log out
//eliminata keyword 'const' da costruttore per stesso motivo

class Utente {
   String username;
   String password;
   String ip;
   bool admin;

  Utente({
    required this.username,
    required this.password,
    required this.ip,
    required this.admin
  }); 


  String get_ip(){
    return this.ip;
  }

  // Convert a Dog into a Map. The keys must correspond to the names of the
  // columns in the database.
  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'password': password,
      'ip':ip,
      'admin': admin.toString(),
    };
  }

  // Implement toString to make it easier to see information about
  // each dog when using the print statement.
  @override
  String toString() {
    //TODO: implementare encryption
    return '{"username": "$username", "password": "$password","ip": "$ip", "admin": "$admin"}';
  }
}