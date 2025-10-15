import 'package:flutter/material.dart';

void showSnackbar(context, color, message){
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(message.toString()),
    backgroundColor: color,
    duration: const Duration(seconds: 2),
    action: SnackBarAction(
        label: "OK",
        onPressed: (){},
      textColor: Colors.black,
    ),

  ));
}