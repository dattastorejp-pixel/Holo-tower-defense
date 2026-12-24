# Holo Live: Stage Defense

Hololive-themed tower defense built in **Godot 4**.

Defend the concert stage from waves of chat, antis, superchat whales and flying hate using Myth + friends as towers.

## Current Features (Playable Vertical Slice)

- 6 playable towers: **Gura, Calli, Pekora, Ina, Ame, Kiara**
- 5 enemy types: Chat Spammer, Anti, Superchat Whale, Raid Party, Flying Hate
- 5 waves with increasing pressure
- Path following enemies
- Tower placement (click button → click map)
- Targeting (First)
- Projectiles + splash + slow (Pekora)
- Economy (Holo Power) + Audience (lives)
- Basic HUD
- **GitHub Actions workflow to build Android debug APK**

## How to Play (Desktop)

1. Open the project in **Godot 4.3+**
2. Press **F5**
3. Click a talent button at the bottom
4. Click on the map to place them
5. Press **Start Wave**

Right-click to deselect the current tower.

## Build APK with GitHub Actions

1. Go to the **Actions** tab of this repository
2. Select **Build Android APK**
3. Click **Run workflow**
4. When it finishes, download the artifact `HoloLiveStageDefense-debug-apk`
5. Install the APK on your phone (enable “Install from unknown sources”)

The workflow also runs automatically on every push to `main`.

> Note: First run may take several minutes while it downloads Godot + export templates. Subsequent runs are faster thanks to caching.

## Manual Export (local)

1. Project → Export → Add → Android
2. Use the existing `export_presets.cfg` or create a new one
3. Export debug APK

## Project Structure

```
res://
├── data/towers/     # .tres TowerData
├── data/enemies/    # .tres EnemyData
├── scenes/          # main, tower, enemy, projectile
├── scripts/         # all game logic
├── .github/workflows/build-android.yml
└── export_presets.cfg
```

## Next Ideas

- Real sprites / pixel art for idols & enemies
- Tower upgrades & sell
- More targeting modes
- Boss waves
- Sound & juice
- More gens (Council, Advent, Promise...)

Built with chaos for Hololive fans.
