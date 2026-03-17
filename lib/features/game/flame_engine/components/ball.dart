import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import '../gravity_game.dart';
import '../levels/level_manager.dart';

class Ball extends BodyComponent<GravityBallGame> with ContactCallbacks {
  final Vector2 initialPosition;
  final double radius;
  late Sprite sprite;

  Ball({required this.initialPosition, this.radius = 1.5});

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    sprite = Sprite(game.images.fromCache('ball_premium.png'));
    paint = Paint()..color = Colors.black;
  }

  @override
  Body createBody() {
    final bodyDef = BodyDef(position: initialPosition, type: BodyType.dynamic);

    final shape = CircleShape()..radius = radius;
    final fixtureDef = FixtureDef(
      shape,
      restitution: 0.5,
      density: 1.0,
      friction: 0.3,
      userData: this,
    );

    return world.createBody(bodyDef)..createFixture(fixtureDef);
  }

  @override
  void render(Canvas canvas) {
    final size = LevelManager.tileSize;
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: size,
      height: size,
    );
    sprite.renderRect(canvas, rect);
  }
}
