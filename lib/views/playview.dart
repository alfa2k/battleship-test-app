import 'package:flutter/material.dart';

// ignore: camel_case_types
class playview extends StatefulWidget {
  final Function(List<String>) onStartGame;

  const playview({Key? key, required this.onStartGame}) : super(key: key);

  @override
  // ignore: library_private_types_in_public_api
  _playviewState createState() => _playviewState();
}

// ignore: camel_case_types
class _playviewState extends State<playview> {
  List<String> selectedShips = [];
  List<List<String>> board = List.generate(5, (index) => List.filled(5, ''));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        backgroundColor: Colors.grey[850],
        title: const Text('Place Your Ships', style: TextStyle(color: Color.fromARGB(255, 90, 161, 144))),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 4.0,
                mainAxisSpacing: 4.0,
                childAspectRatio: 1.0,
              ),
              itemCount: 25,
              itemBuilder: (context, index) {
                final row = index ~/ 5;
                final col = index % 5;
                final cellValue = board[row][col];
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (cellValue.isEmpty && selectedShips.length < 5) {
                        board[row][col] = 'X';
                        selectedShips.add('${String.fromCharCode(row + 65)}${col + 1}');
                      } else if (cellValue.isNotEmpty) {
                        board[row][col] = '';
                        selectedShips.remove('${String.fromCharCode(row + 65)}${col + 1}');
                      }
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: cellValue == 'X' ? Colors.tealAccent[700] : Colors.grey[850],
                      border: Border.all(color: Colors.white24),
                    ),
                    alignment: Alignment.center,
                    child: cellValue == 'X' ? const Icon(Icons.directions_boat, color: Colors.white) : null,
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple[300]),
              onPressed: () {
                if (selectedShips.length == 5) {
                  widget.onStartGame(selectedShips);
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please place 5 ships to start the game.'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                }
              },
              child: const Text('Start Game'),
            ),
          ),
        ],
      ),
    );
  }
}
