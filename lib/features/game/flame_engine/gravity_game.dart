import 'dart:async';
import 'package:flame/events.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flame/components.dart';
import 'levels/level_data.dart';
import 'levels/level_manager.dart';
import 'components/ball.dart';
import 'components/hole.dart';
import 'components/trap.dart';

class GravityBallGame extends Forge2DGame with HasKeyboardHandlerComponents {
  final int currentLevel;
  final VoidCallback onLevelCompleted;
  final VoidCallback onLevelFailed;
  StreamSubscription<AccelerometerEvent>? _sensorSubscription;

  GravityBallGame({
    required this.currentLevel,
    required this.onLevelCompleted,
    required this.onLevelFailed,
  }) : super(gravity: Vector2.zero());

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await images.loadAll([
      'ball_premium.png',
      'wall_premium.png',
      'hole_premium.png',
      'hole_trap.png',
      'bg_wood.png',
    ]);
    List<String> currentMap = LevelData.getLevelMapCached(currentLevel);
    final mapWidth = currentMap[0].length * LevelManager.tileSize;
    final mapHeight = currentMap.length * LevelManager.tileSize;
    final bgSprite = Sprite(images.fromCache('bg_wood.png'));
    final bgComponent = SpriteComponent(
      sprite: bgSprite,
      size: Vector2(mapWidth, mapHeight),
      position: Vector2(-mapWidth / 2, -mapHeight / 2),
    );
    await world.add(bgComponent);
    List<BodyComponent> levelObjects = LevelManager.buildLevel(currentMap);
    await world.addAll(levelObjects);
    camera.viewfinder.visibleGameSize = Vector2(mapWidth * 1.1, mapHeight * 1.1);
    camera.viewfinder.position = Vector2.zero();
    camera.viewfinder.anchor = Anchor.center;
    _sensorSubscription = accelerometerEventStream().listen((event) {
      Vector2 newGravity = Vector2(event.x * -8.0, event.y * 8.0);
      world.gravity = newGravity;
    });

    world.physicsWorld.setContactListener(BallHazardContactListener(
      onLevelCompleted: onLevelCompleted,
      onLevelFailed: onLevelFailed,
    ));
  }

  @override
  void onRemove() {
    _sensorSubscription?.cancel();
    super.onRemove();
  }
}

class BallHazardContactListener extends ContactListener {
  final VoidCallback onLevelCompleted;
  final VoidCallback onLevelFailed;
  bool _hasTriggered = false;

  BallHazardContactListener({required this.onLevelCompleted, required this.onLevelFailed});

  @override
  void beginContact(Contact contact) {
    if (_hasTriggered) return;
    final fixtureA = contact.fixtureA;
    final fixtureB = contact.fixtureB;
    final bodyA = fixtureA.userData ?? fixtureA.body.userData;
    final bodyB = fixtureB.userData ?? fixtureB.body.userData;
    if ((bodyA is Ball && bodyB is Hole) ||
        (bodyA is Hole && bodyB is Ball)) {
      _hasTriggered = true;
      onLevelCompleted();
    }

    if ((bodyA is Ball && bodyB is Trap) ||
        (bodyA is Trap && bodyB is Ball)) {
      _hasTriggered = true;
      onLevelFailed();
    }
  }

  @override
  void endContact(Contact contact) {}

  @override
  void postSolve(Contact contact, ContactImpulse impulse) {}

  @override
  void preSolve(Contact contact, Manifold oldManifold) {}
}