import 'dart:convert';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_client/flappy.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

void main() => runApp(GameWidget(game: FlappyGame()));

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Game',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const GameScreen(title: 'Game Screen'),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.title});
  final String title;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final WebSocketChannel channel;
  Map<String, dynamic> players = {};

  @override
  void initState() {
    super.initState();
    channel = WebSocketChannel.connect(Uri.parse('ws://192.168.220.199:8080'));

    channel.stream.listen((data) {
      final msg = jsonDecode(data);
      if (msg['type'] == 'state') {
        print('Players: ${msg['players']}');
        setState(() {
          players = (msg['players'] as Map).cast<String, dynamic>();
        });
      }
    });
  }

  void move(double dx, double dy) {
    channel.sink.add(jsonEncode({'type': 'move', 'dx': dx, 'dy': dy}));
  }


  @override
  void dispose() {
    channel.sink.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Stack(
        children: players.entries.map((entry) {
          final player = entry.value;
          return Positioned(
            left: player['x'].toDouble(),
            top: player['y'].toDouble(),
            child: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
            ),
          );
        }).toList(),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () => move(0, -5),
              icon: const Icon(Icons.arrow_upward),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () => move(-5, 0),
                  icon: const Icon(Icons.arrow_back),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => move(0, 5),
                  icon: const Icon(Icons.arrow_downward),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => move(5, 0),
                  icon: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
