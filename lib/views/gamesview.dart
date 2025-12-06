import 'package:flutter/material.dart';
import 'package:battleships/service/auth_setup.dart';

// ignore: camel_case_types
class gameview extends StatefulWidget {
  final String gameId;
  final Authentication authentication;

  const gameview({required this.gameId, required this.authentication, Key? key}) : super(key: key);

  @override
  // ignore: library_private_types_in_public_api
  _gameviewState createState() => _gameviewState();
}

// ignore: camel_case_types
class _gameviewState extends State<gameview> {
  late List<List<String>> gameBoard;
  bool isUserTurn = false;
  bool isGameWon = false;
  Map<String, dynamic>? gameDetails;

  @override
  void initState() {
    super.initState();
    gameBoard = List.generate(5, (index) => List.filled(5, ''));
    fetchGameDetails();
  }

  Future<void> fetchGameDetails() async {
    try {
      final gameDetails = await widget.authentication.getGameDetails(widget.gameId);
      setState(() {
        this.gameDetails = gameDetails;
      });

      if (gameDetails['success'] == false && gameDetails['message'] == 'Token expired') {
        await widget.authentication.logout();
        return;
      }

      final data = gameDetails['data'] as Map<String, dynamic>?;

      if (data != null) {
        final ships = data['ships'] as List<dynamic>?;
        if (ships != null) {
          setState(() {
            for (var ship in ships) {
              final row = ship[0].toUpperCase().codeUnitAt(0) - 'A'.codeUnitAt(0);
              final col = int.tryParse(ship.substring(1)) ?? -1;
              if (row >= 0 && row < 5 && col >= 1 && col <= 5) {
                gameBoard[row][col - 1] = 'X';
              }
            }
            final player1 = data['player1'];
            final player2 = data['player2'];
            final currentPlayer = widget.authentication.username;
            isUserTurn = (data['turn'] == 1 && currentPlayer == player1) || (data['turn'] == 2 && currentPlayer == player2);
            updateGameBoard(data);
          });
          if (!isGameWon) {
            final opponentShipsSunk = isOpponentShipsSunk(gameBoard);
            if (opponentShipsSunk) {
              setState(() {
                isGameWon = true;
              });
            }
          }
        } else {
          handleInvalidResponse('Invalid game details response: Missing or invalid "ships" field');
        }
      } else {
        handleInvalidResponse('Invalid game details response: Missing or invalid "data" field');
      }
    } catch (e) {
      if (e is TokenExpiredException) {
        await widget.authentication.logout();
      } else {
        handleError('Error fetching game details: $e');
      }
    }
  }

  void updateGameBoard(Map<String, dynamic> data) {
    final shots = data['shots'] ?? [];
    final hits = data['sunk'] ?? [];
    final sunkShips = data['wrecks'] ?? [];

    for (var shot in shots) {
      updateCellWithShot(shot, 'M');
    }
    for (var hit in hits) {
      updateCellWithShot(hit, 'H');
    }
    for (var sunkShip in sunkShips) {
      updateCellWithShot(sunkShip, 'S');
    }
  }

  void updateCellWithShot(String shot, String symbol) {
    final row = shot[0].toUpperCase().codeUnitAt(0) - 'A'.codeUnitAt(0);
    final col = int.tryParse(shot.substring(1)) ?? -1;
    if (row >= 0 && row < 5 && col >= 1 && col <= 5) {
      String currentValue = gameBoard[row][col - 1];
      if (currentValue == 'X' && symbol == 'H') {
        gameBoard[row][col - 1] = 'S'; // Ship hit
      } else {
        gameBoard[row][col - 1] = symbol; // Normal hit or miss
      }
    }
  }

  Future<void> playShot(int row, int col) async {
    try {
      if (!isUserTurn || gameBoard[row][col] == 'H' || gameBoard[row][col] == 'M' || gameBoard[row][col] == 'S') {
        showSnackbar('Shot already played in this cell.');
        return;
      }

      final rowLetter = String.fromCharCode('A'.codeUnitAt(0) + row);
      final colString = (col + 1).toString();
      final shotCoordinates = '$rowLetter$colString';

      final shotResponse = await widget.authentication.playShot(widget.gameId, shotCoordinates);
      final success = shotResponse['success'] as bool?;
      final sunkShip = shotResponse['sunk_ship'] as bool?;

      if (success == true) {
        setState(() {
          updateCellWithShot('$rowLetter${col + 1}', 'H');
          isUserTurn = shotResponse['isUserTurn'] as bool? ?? false;
        });
        if (sunkShip == true) {
          showOpponentShipSunkNotification();
        }
      }

      if (!isUserTurn) {
        await fetchGameDetails(); // Fetch new game state if it's no longer the user's turn
      }
    } catch (e) {
      handleError('Error playing shot: $e');
    }
  }

  void showOpponentShipSunkNotification() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Opponent Ship Sunk! You have successfully sunk one of your opponent\'s ships.'),
      )
    );
  }

  bool isOpponentShipsSunk(List<List<String>> gameBoard) {
    return !gameBoard.any((row) => row.any((cell) => cell == 'X'));
  }

  void handleNullResponse(String message) {
    showSnackbar('Null response: $message');
  }

  void handleInvalidResponse(String message) {
    showSnackbar('Invalid response: $message');
  }

  void handleError(String message) {
    showSnackbar('Error: $message');
  }

  void showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Color getColorForCellValue(String value) {
    switch (value) {
      case 'H':
      case 'S': return Colors.red[300]!;
      case 'M': return Colors.blue[300]!;
      case 'X': return Colors.teal[700]!;
      default: return Colors.grey[850]!;
    }
  }

  String getSymbolForCellValue(String value) {
    switch (value) {
      case 'H': return '💥';
      case 'M': return '⚪';
      case 'S': return '🔥';
      case 'X': return '🚢';
      default: return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Battleships - Game: ${widget.gameId}'),
        backgroundColor: Colors.grey[850],
        foregroundColor: const Color.fromARGB(255, 69, 120, 108),
      ),
      body: GridView.builder(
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
          final cellValue = gameBoard[row][col];
          return GridTile(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                color: getColorForCellValue(cellValue),
                border: Border.all(color: Colors.white24),
              ),
              child: InkWell(
                onTap: () => playShot(row, col),
                child: Center(
                  child: Text(
                    getSymbolForCellValue(cellValue),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
