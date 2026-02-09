import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';

class FlappyGame extends FlameGame with TapDetector {
  // bird
  double birdY = 300;
  double velocity = 0;
  final double gravity = 900;
  final double jumpForce = -300;

  // pipe
  double pipeX = 400;
  double pipeGap = 180;
  double pipeHeight = 200;

  int score = 0;
  bool gameOver = false;

  late ui.Image birdImage;
  late ui.Image pipeImage;
  late ui.Image bgImage;

  @override
  Future<void> onLoad() async {
    birdImage = await images.load('seagull.png');
    pipeImage = await images.load('pipe.png');
    bgImage = await images.load('background.png');

    // preload audio biar tidak delay
    await FlameAudio.audioCache.loadAll([
      'sfx_wing.mp3',
      'sfx_point.mp3',
      'game_over.mp3',
    ]);
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (gameOver) return;

    velocity += gravity * dt;
    birdY += velocity * dt;

    pipeX -= 200 * dt;

    // tambah skor
    if (pipeX < -80) {
      pipeX = size.x;
      pipeHeight = Random().nextDouble() * 300 + 50;
      score++;

      FlameAudio.play('sfx_point.mp3');
    }

    // nabrak tanah / atas
    if (birdY < 0 || birdY > size.y - 40) {
      _setGameOver();
    }

    // nabrak pipa
    if (pipeX < 120 && pipeX + 80 > 80) {
      if (birdY < pipeHeight || birdY + 40 > pipeHeight + pipeGap) {
        _setGameOver();
      }
    }
  }

  void _setGameOver() {
    if (!gameOver) {
      gameOver = true;
      FlameAudio.play('game_over.mp3');
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // background
    canvas.drawImageRect(
      bgImage,
      Rect.fromLTWH(0, 0, bgImage.width.toDouble(), bgImage.height.toDouble()),
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint(),
    );

    // bird
    canvas.drawImageRect(
      birdImage,
      Rect.fromLTWH(
        0,
        0,
        birdImage.width.toDouble(),
        birdImage.height.toDouble(),
      ),
      Rect.fromLTWH(80, birdY, 60, 60),
      Paint(),
    );

    // pipe atas (dibalik)
    canvas.save();
    canvas.translate(pipeX + 40, pipeHeight);
    canvas.scale(1, -1);

    canvas.drawImageRect(
      pipeImage,
      Rect.fromLTWH(
        0,
        0,
        pipeImage.width.toDouble(),
        pipeImage.height.toDouble(),
      ),
      Rect.fromLTWH(-40, 0, 80, pipeHeight),
      Paint(),
    );
    canvas.restore();

    // pipe bawah
    canvas.drawImageRect(
      pipeImage,
      Rect.fromLTWH(
        0,
        0,
        pipeImage.width.toDouble(),
        pipeImage.height.toDouble(),
      ),
      Rect.fromLTWH(
        pipeX,
        pipeHeight + pipeGap,
        80,
        size.y - (pipeHeight + pipeGap),
      ),
      Paint(),
    );

    _drawText(canvas, 'Score: $score', 20, 20);

    if (gameOver) {
      _drawText(canvas, 'Game Over', size.x / 2 - 80, size.y / 2);
      _drawText(canvas, 'Tap to Restart', size.x / 2 - 100, size.y / 2 + 40);
    }
  }

  @override
  void onTapDown(TapDownInfo info) {
    if (gameOver) {
      resetGame();
    } else {
      velocity = jumpForce;
      FlameAudio.play('sfx_wing.mp3');
    }
  }

  void resetGame() {
    birdY = 300;
    velocity = 0;
    pipeX = size.x;
    score = 0;
    gameOver = false;
  }

  void _drawText(Canvas canvas, String text, double x, double y) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(x, y));
  }
}
