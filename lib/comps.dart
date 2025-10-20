import 'package:flutter/material.dart';

TextStyle getTextStyling(int index, BuildContext context) {
  if (index == 0) {
    return TextStyle(fontWeight: FontWeight.bold, fontSize: 60);
  } else if (index == 1) {
    return TextStyle(fontWeight: FontWeight.bold, fontSize: 20,);
  } else {
    return TextStyle();
  }
}

Widget Alert(String title, String cons) {
  Widget alert = AlertDialog(
    title: Text(title),
    content: Text(cons),
    actions: [
      TextButton(
        child: Text('Ok'),
        onPressed: () {
         },
      )
    ]
  );

  return alert;
}
