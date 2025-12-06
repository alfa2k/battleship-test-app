import 'package:battleships/views/playview.dart';
import 'package:battleships/views/gamesview.dart';
import 'package:battleships/views/loginview.dart';
import 'package:battleships/service/auth_setup.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ignore: camel_case_types
class homeview extends StatefulWidget {
  final Authentication authentication;

  const homeview({Key? key, required this.authentication}) : super(key: key);

  @override
  State<homeview> createState() => _homeviewState();
}

// ignore: camel_case_types
class _homeviewState extends State<homeview> {
  late List<Map<String, dynamic>> allGames;
  late List<Map<String, dynamic>> activeGames = [];
  late List<Map<String, dynamic>> completedGames = [];

  bool showActiveGames = true;

  @override
  void initState() {
    super.initState();
    allGames = [];
    fetchGames();
  }

  Future<void> fetchGames() async {
    try {
      final gamesResponse = await widget.authentication.getGames();
      handleGamesResponse(gamesResponse);
    } catch (e) {
      showFetchErrorSnackbar('Network error: $e');
    }
  }

  void handleGamesResponse(Map<String, dynamic> response) {
    if (response.containsKey('success') && response['success']) {
      final dynamic responseData = response['data']['games'];
      if (responseData is List) {
        setState(() {
          allGames = List<Map<String, dynamic>>.from(responseData);
          activeGames = allGames.where((game) => game['status'] == 0 || game['status'] == 3).toList();
          completedGames = allGames.where((game) => game['status'] == 1 || game['status'] == 2).toList();
        });
      } else {
        showFetchErrorSnackbar('Invalid response format for games');
      }
    } else {
      showFetchErrorSnackbar(response['message'] ?? 'Unknown error');
    }
  }

  void showFetchErrorSnackbar(String errorMessage) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  Future<void> startNewGame(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => playview(
          onStartGame: (ships) async {
            final response = await widget.authentication.createGame(ships);
            if (response['success']) {
              await fetchGames();
            } else {
              showFetchErrorSnackbar(response['message']);
            }
          },
        ),
      ),
    );
  }

  void logout(BuildContext context) {
    widget.authentication.logout();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const logview(),
      ),
    );
  }

  void toggleGamesView() {
  setState(() {
    showActiveGames = !showActiveGames;
  });
}


  Future<void> _showAiSelectionDialog(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[800],
          title: const Text('Choose AI Opponent', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text('Random', style: TextStyle(color: Colors.tealAccent[200])),
                onTap: () {
                  Navigator.pop(context);
                  _startGameWithAi(ai: 'random');
                },
              ),
              ListTile(
                title: Text('Perfect', style: TextStyle(color: Colors.tealAccent[200])),
                onTap: () {
                  Navigator.pop(context);
                  _startGameWithAi(ai: 'perfect');
                },
              ),
              ListTile(
                title: Text('One Ship (A1)', style: TextStyle(color: Colors.tealAccent[200])),
                onTap: () {
                  Navigator.pop(context);
                  _startGameWithAi(ai: 'oneship');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _startGameWithAi({required String ai}) async {
    // ignore: unused_local_variable
    final List<String>? ships = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => playview(
          onStartGame: (ships) async {
            final response = await widget.authentication.createGame(ships, ai: ai);
            if (response['success']) {
              await fetchGames();
            } else {
              showFetchErrorSnackbar(response['message']);
            }
          },
        ),
      ),
    );
  }

@override
Widget build(BuildContext context) {
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
    statusBarColor: Colors.transparent,
  ));

  return Scaffold(
    appBar: AppBar(
      backgroundColor: Colors.grey[850],
      title: const Text('Battleships', style: TextStyle(color: Color.fromARGB(255, 78, 141, 126))),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: () => fetchGames(),
        ),
      ],
    ),
    drawer: Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color.fromARGB(255, 45, 110, 104),
            ),
            child: Text(
              'Battleships\nLogged In as ${widget.authentication.username}',
              style: const TextStyle(color: Colors.white, fontSize: 20),
            ),
          ),
          ListTile(
            leading: Icon(Icons.gamepad, color: Colors.teal[200]),
            title: const Text('New Game', style: TextStyle(color: Colors.white)),
            onTap: () => startNewGame(context),
          ),
          ListTile(
            leading: Icon(Icons.smart_toy_outlined, color: Colors.teal[200]),
            title: const Text('Play with AI', style: TextStyle(color: Colors.white)),
            onTap: () => _showAiSelectionDialog(context),
          ),
          ListTile(
            leading: Icon(Icons.swap_calls, color: Colors.teal[200]),
            title: Text(showActiveGames ? 'Show Completed Games' : 'Show Active Games', style: const TextStyle(color: Colors.white)),
            onTap: () {
              toggleGamesView();
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text('Log Out', style: TextStyle(color: Colors.white)),
            onTap: () => logout(context),
          ),
        ],
      ),
    ),
    body: ListView.builder(
      itemCount: showActiveGames ? activeGames.length : completedGames.length,
      itemBuilder: (context, index) {
        final game = showActiveGames ? activeGames[index] : completedGames[index];
        return Padding(
          padding: const EdgeInsets.all(5.5),  // Adjust the padding value as needed
          child: Card(
            color: Colors.grey[800],
            child: ListTile(
              leading: Icon(Icons.sailing, color: Colors.teal[200]),
              title: Text('Game #${game['id']}', style: const TextStyle(color: Colors.white)),
              subtitle: Text(
                showActiveGames ? 'In Progress' : (game['status'] == 1 ? 'Won' : 'Lost'),
                style: TextStyle(color: Colors.tealAccent[200]),
              ),
              trailing: showActiveGames ? IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: () => deleteGame(game['id'].toString()),
              ) : null,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => gameview(
                      gameId: game['id'].toString(),
                      authentication: widget.authentication,
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    ),
  );
}

Future<void> deleteGame(String gameId) async {
  bool confirm = await showDeleteConfirmDialog();
  if (!confirm) return;

  final response = await widget.authentication.cancelGame(gameId);
  if (response['success']) {
    setState(() {
      allGames.removeWhere((game) => game['id'].toString() == gameId);
    });
    // ignore: use_build_context_synchronously
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Game #$gameId deleted successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  } else {
    showErrorSnackbar('Failed to delete game #$gameId: ${response['message']}');
  }
}

Future<bool> showDeleteConfirmDialog() async {
  return (await showDialog(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: const Text('Confirm Deletion'),
      content: const Text('Are you sure you want to delete this game? This action cannot be undone.'),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context). pop(false),
          child: const Text('Cancel'),
        ),
      ],
    ),
  )) ?? false;  // Handling null by assuming "Cancel" if dialog is dismissed
}

void showErrorSnackbar(String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: Colors.redAccent,
    ),
  );
}


  // ignore: unused_element
  String _getGameSubtitle(Map<String, dynamic> game) {
    if (game['status'] == 0) {
      return 'Waiting for opponent';
    } else if (game['status'] == 3) {
      return 'In Progress';
    } else {
      return game['status'] == 1 ? 'Completed - Lost' : 'Completed - Won';
    }
  }
}
