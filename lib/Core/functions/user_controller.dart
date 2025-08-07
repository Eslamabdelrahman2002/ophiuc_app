import 'package:flutter/material.dart';

class UserProvider with ChangeNotifier {
  String _firstName = '';
  String _lastName = '';

  String get firstName => _firstName;
  String get lastName => _lastName;

  void setUser({required String fName, required String lName}) {
    _firstName = fName;
    _lastName = lName;
    notifyListeners();
  }
}
