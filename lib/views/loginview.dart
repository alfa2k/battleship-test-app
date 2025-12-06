import 'package:battleships/service/auth_setup.dart';
import 'package:battleships/views/homeview.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ignore: camel_case_types
class logview extends StatefulWidget {
  const logview({Key? key}) : super(key: key);

  @override
  State<logview> createState() => _logviewState();
}

// ignore: camel_case_types
class _logviewState extends State<logview> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final Authentication authentication = Authentication();
  // ignore: unused_field
  bool _loading = false;


  void _authenticate(bool isLogin) async {
  setState(() {
    _loading = true;
  });

  final String username = usernameController.text.trim();
  final String password = passwordController.text.trim();

  final authResult = await authentication.authenticate(username, password, isLogin);

  setState(() {
    _loading = false;
  });

  // ignore: use_build_context_synchronously
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(authResult['message']),
      duration: const Duration(seconds: 3),
      backgroundColor: authResult['success'] ? Colors.green : Colors.redAccent,
      action: SnackBarAction(
        label: 'OK',
        onPressed: () {},
        textColor: Colors.white,
      ),
    ),
  );

  if (authResult['success']) {
    // ignore: use_build_context_synchronously
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => homeview(authentication: authentication),
      ),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Colors.transparent, // iOS
    ));

    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.directions_boat, size: 100.0, color: Color.fromARGB(255, 64, 115, 103)),
              const SizedBox(height: 20.0),
              const Text("Battleships Game", style: TextStyle(fontSize: 24.0, color: Colors.white)),
              const SizedBox(height: 20.0),
              Card(
                color: Colors.grey[800],
                child: TextField(
                  controller: usernameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    labelStyle: TextStyle(color: Color.fromARGB(255, 185, 223, 214)),
                    contentPadding: EdgeInsets.symmetric(horizontal: 25),
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
              Card(
                color: Colors.grey[800],
                child: TextField(
                  controller: passwordController,
                  obscureText: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    labelStyle: TextStyle(color: Color.fromARGB(255, 185, 223, 214)),
                    contentPadding: EdgeInsets.symmetric(horizontal: 25),
                  ),
                ),
              ),
              const SizedBox(height: 28.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 62, 96, 91)),
                    onPressed: () => _authenticate(true),
                    child: const Text('Log In'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 77, 61, 105)),
                    onPressed: () => _authenticate(false),
                    child: const Text('Register'),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
