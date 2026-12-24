# Holo Live: Stage Defense

Hololive-themed tower defense built in **Godot 4**.

Defend the concert stage from waves of chat, antis, superchat whales and flying hate using Myth + friends as towers.

## Current Features (Playable Vertical Slice)

- 6 playable towers: **Gura, Calli, Pekora, Ina, Ame, Kiara**
- 5 enemy types: Chat Spammer, Anti, Superchat Whale, Raid Party, Flying Hate
- 5 waves with increasing pressure
- Path following enemies
- Tower placement (click button → click map)
- Targeting (First / furthest along path)
- Projectiles + splash + slow (Pekora)
- Economy (Holo Power) + Audience (lives)
- Basic HUD

## How to Play

1. Open the project in **Godot 4.3+**
2. Press **F5**
3. Click a talent button at the bottom
4. Click on the map to place them (spend Holo Power)
5. Press **Start Wave**
6. Survive!

Right-click to deselect the current tower.

## Export to APK

1. Project → Export → Add → Android
2. Download Android export templates if needed
3. Set package name / version
4. Export → APK (debug is fine for testing)

## Project Structure

```
res://
├── data/towers/     # .tres TowerData
├── data/enemies/    # .tres EnemyData
├── scenes/          # main, tower, enemy, projectile
├── scripts/         # all game logic
└── ...
```

## Next Ideas

- Real sprites / pixel art for idols & enemies
- Tower upgrades & sell
- More targeting modes
- Boss waves
- Sound & juice
- More gens (Council, Advent, Promise...)

Built with love (and a lot of chaos) for Hololive fans.
