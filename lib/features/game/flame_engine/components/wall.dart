import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import '../gravity_game.dart';

class Wall extends BodyComponent<GravityBallGame> {
  final Vector2 initialPosition;
  final Vector2 initialSize;
  late Sprite sprite;

  Wall({required this.initialPosition, required this.initialSize});

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    sprite = Sprite(game.images.fromCache('wall_premium.png'));
  }

  @override
  Body createBody() {
    final bodyDef = BodyDef(
      position: initialPosition,
      type: BodyType.static,
    );

    final shape = PolygonShape()..setAsBoxXY(initialSize.x / 2, initialSize.y / 2);

    final fixtureDef = FixtureDef(shape, friction: 0.3);

    return world.createBody(bodyDef)..createFixture(fixtureDef);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas); 
    final rect = Rect.fromCenter(center: Offset.zero, width: initialSize.x, height: initialSize.y);
    sprite.renderRect(canvas, rect);
  }
}
