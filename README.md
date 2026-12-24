# Holo Live: Stage Defense

Hololive-themed tower defense built in **Godot 4**.

Defend the concert stage from waves of chat, antis, and superchat whales using your favorite Hololive idols as towers.

## Status

Fresh project skeleton. Ready for Phase 1 development.

## How to open

1. Install [Godot 4.3+](https://godotengine.org/download)
2. Open this folder as a project
3. Press F5 / Play

## Project Structure

```
res://
├── data/
│   ├── towers/          # TowerData .tres files
│   ├── enemies/         # EnemyData .tres files
│   └── waves/           # WaveData .tres files
├── scenes/
│   ├── main.tscn
│   ├── tower/
│   ├── enemy/
│   └── ui/
├── scripts/
│   ├── autoload/
│   ├── resources/
│   └── ...
├── assets/
└── tests/
```

## Build Plan

### Phase 1 – Core Data
- [x] TowerData / EnemyData / WaveData resource classes
- [ ] Populate starter towers (Gura, Calli, Pekora, Ina, Ame, Kiara...)
- [ ] Populate starter enemies + first waves

### Phase 2 – Map & Pathing
- TileMapLayer stage + Path2D lanes

### Phase 3 – Towers & Combat
- Tower scene, targeting modes, projectiles, specials

### Phase 4 – Economy & Waves
- Holo Power, lives, wave manager, clear bonuses

### Phase 5 – UI
- HUD, build bar, tower info panel

### Phase 6+ – Polish & Content

## Exporting to APK

1. Project → Export → Add → Android
2. Install Android export templates
3. Export debug APK for testing
