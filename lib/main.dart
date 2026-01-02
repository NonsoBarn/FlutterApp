import 'package:flutter/material.dart';

void main() {
  runApp(
    MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Hello World App'),
          backgroundColor: Colors.brown[700],
          centerTitle: true,
        ),
        body: const Home(),
      ),
    ),
  );
}

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.brown[200],
      padding: EdgeInsets.all(16.0),

      // padding: const EdgeInsets.only(top: 32.0, left: 16.0, right: 16.0, bottom: 16.0),
      child: Text(
        'Hello, World!',
        style: TextStyle(
          fontSize: 24,
          color: Colors.white,
          // decoration: TextDecoration.underline,
          // fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}
