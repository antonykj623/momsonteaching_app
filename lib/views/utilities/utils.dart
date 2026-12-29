import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
class Utils{

  static String token_key="token";
  static String user_type="usertype";
  static String user_id="user_id";
  static String user_email="user_email";


  Utils();



  String getCurrentDateYmd() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }



 void showAlertDialog(
      BuildContext context,
      String message, {
        String title = 'Moms on Teaching',
      })  {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            ElevatedButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );



  }

  void showLoaderDialog(BuildContext context) {
    AlertDialog alert = AlertDialog(
      content: Row(
        children: [
          const CircularProgressIndicator(),
          Container(
            margin: const EdgeInsets.only(left: 7),
            child: const Text("Loading..."),
          ),
        ],
      ),
    );
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

}

