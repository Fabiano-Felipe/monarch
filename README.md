# Titan Clash

A portrait-mode Android platformer built on the Godot 4 2D Platformer demo (MIT licence).
Pick one of four kaiju titans and fight through three stages to reach the final boss.

---

## 1 · Opening the project in Godot 4.3

1. Download **Godot 4.3** (standard, not Mono) from <https://godotengine.org/download>.
2. Launch Godot → **Import** → browse to this folder → select `project.godot` → **Import & Edit**.
3. The editor will reimport all assets (PNGs, OGGs). Wait for the progress bar to finish.
4. Press **F5** to run. The game starts at `MainMenu.tscn`.

> **Desktop preview window** is 540 × 960 (half of the 1080 × 1920 portrait target).
> Resize freely — `canvas_items` stretch with `keep` aspect keeps everything proportional.

---

## 2 · Registering GameManager as Autoload

`GameManager.gd` is already registered in `project.godot`:

```
[autoload]
GameManager="*res://autoload/GameManager.gd"
```

To verify manually:

1. **Project → Project Settings → Autoload** tab.
2. Confirm two rows exist:

   | Node Name     | Path                            |
   |---------------|---------------------------------|
   | `Music`       | `res://music.tscn`              |
   | `GameManager` | `res://autoload/GameManager.gd` |

3. If `GameManager` is missing: click the folder icon, browse to
   `res://autoload/GameManager.gd`, set **Node Name** = `GameManager`, click **Add**.

---

## 3 · Audio file replacement guide

All files are valid OGG placeholders (copied from the bundled `music.ogg`).
Drop your real recordings over these paths — Godot reimports on next project open.

### SFX — `audio/sfx/`

| Filename | Trigger |
|----------|---------|
| `jump.ogg` | Player jumps |
| `land_soft.ogg` | Player lands after a short fall |
| `land_heavy.ogg` | Player lands after a long fall (also triggers camera shake) |
| `attack_beam.ogg` | Godzilla atomic beam fires |
| `attack_axe.ogg` | King Kong axe slam |
| `attack_whip.ogg` | Skar King whip strike |
| `attack_frost.ogg` | Shimo frost breath |
| `enemy_hit.ogg` | Enemy takes damage |
| `enemy_death.ogg` | Enemy destroyed |
| `player_hit.ogg` | Titan takes damage |
| `player_death.ogg` | Titan health reaches 0 |
| `canister_collect.ogg` | Monarch energy canister collected |
| `stage_clear.ogg` | Boss defeated, Results screen opens |
| `boss_roar.ogg` | Boss enters AGGRO state |
| `boss_death.ogg` | Boss dies |
| `menu_select.ogg` | UI card highlighted |
| `menu_confirm.ogg` | UI button pressed |

### Music — `audio/music/`

| Filename | Used in |
|----------|---------|
| `music_menu.ogg` | MainMenu scene |
| `music_stage1.ogg` | Hollow Earth (Stage 1) |
| `music_stage2.ogg` | Destroyed Tokyo (Stage 2) |
| `music_stage3.ogg` | Arctic Wasteland (Stage 3) |
| `music_boss.ogg` | Boss fight (triggered when `BossTrigger` fires) |

To wire music playback add `AudioStreamPlayer` nodes to each stage scene, or route
through the existing `Music` autoload (`music.tscn`).

---

## 4 · Sprite slot reference

All four PNGs use a **3 columns × 2 rows** grid.
The animation → grid mapping is identical for every titan.

| Animation | Row | Col | Loop | FPS | Behaviour |
|-----------|-----|-----|------|-----|-----------|
| `idle`   | 0 | 0 | yes | 1  | Default standing pose |
| `walk`   | 0 | 1 | yes | 8  | Movement cycle |
| `side`   | 0 | 2 | no  | 1  | Back/profile reference |
| `attack` | 1 | 0 | no  | 12 | Plays once, holds last frame |
| `hit`    | 1 | 1 | no  | 10 | Plays once (0.5 s stagger) |
| `death`  | 1 | 2 | no  | 6  | Plays once, holds last frame |

### Godzilla — `Assets/godzilla.png` (1408 × 768 · frame 469 × 384 · **5 px inset**)

| Animation | `AtlasTexture.region` |
|-----------|----------------------|
| idle   | `Rect2(5, 5, 459, 374)` |
| walk   | `Rect2(474, 5, 459, 374)` |
| side   | `Rect2(943, 5, 459, 374)` |
| attack | `Rect2(5, 389, 459, 374)` |
| hit    | `Rect2(474, 389, 459, 374)` |
| death  | `Rect2(943, 389, 459, 374)` |

> 5 px inset guards against pixel bleed from tail overlap on the walk cell.
> Atomic-beam VFX is pre-composited into the attack frame.

### King Kong — `Assets/king-kong.png` (2816 × 1536 · frame 938 × 768)

| Animation | `AtlasTexture.region` |
|-----------|----------------------|
| idle   | `Rect2(0, 0, 938, 768)` |
| walk   | `Rect2(938, 0, 938, 768)` |
| side   | `Rect2(1876, 0, 938, 768)` |
| attack | `Rect2(0, 768, 938, 768)` |
| hit    | `Rect2(938, 768, 938, 768)` |
| death  | `Rect2(1876, 768, 938, 768)` |

> Golden fire-arc VFX is pre-composited into the attack frame.

### Skar King — `Assets/scar-king.png` (2816 × 1536 · frame 938 × 768)

Background `#2d2d2d` removed at runtime by `titans/skar_king_bg_remove.gdshader`.
**Do not pre-process this PNG externally.**

| Animation | `AtlasTexture.region` |
|-----------|----------------------|
| idle   | `Rect2(0, 0, 938, 768)` |
| walk   | `Rect2(938, 0, 938, 768)` |
| side   | `Rect2(1876, 0, 938, 768)` |
| attack | `Rect2(0, 768, 938, 768)` |
| hit    | `Rect2(938, 768, 938, 768)` |
| death  | `Rect2(1876, 768, 938, 768)` |

### Shimo — `Assets/shimo.png` (2770 × 1454 · frame 923 × 727)

Watermark text sits below y = 1454 — outside all frame boundaries, safe to ignore.

| Animation | `AtlasTexture.region` |
|-----------|----------------------|
| idle   | `Rect2(0, 0, 923, 727)` |
| walk   | `Rect2(923, 0, 923, 727)` |
| side   | `Rect2(1846, 0, 923, 727)` |
| attack | `Rect2(0, 727, 923, 727)` |
| hit    | `Rect2(923, 727, 923, 727)` |
| death  | `Rect2(1846, 727, 923, 727)` |

---

## 5 · Generating a signing keystore

Run once on any machine with a JDK installed (Android Studio ships one):

```bash
keytool -genkey -v \
  -keystore titan_clash_release.keystore \
  -alias titan_clash \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -storepass YOUR_STORE_PASSWORD \
  -keypass  YOUR_KEY_PASSWORD \
  -dname "CN=Labirinto, OU=Games, O=Labirinto, L=City, ST=State, C=BR"
```

Keep `titan_clash_release.keystore` and both passwords safe.
**Never commit the keystore or passwords to version control.**

Verify the APK signature after export:

```bash
apksigner verify --verbose TitanClash.apk
```

---

## 6 · Android export — step by step

### Prerequisites

| Requirement | Where to get it |
|-------------|-----------------|
| Android SDK (API 34) | Android Studio → SDK Manager |
| Build Tools | Bundled with Android Studio |
| JDK 17+ | Android Studio ships one at `<studio>/jbr` |
| Godot Android export templates | **Editor → Manage Export Templates → Download** |

### One-time editor setup

1. **Editor → Editor Settings → Export → Android**
   Set **Android SDK Path** to your SDK root (e.g. `~/Android/Sdk`).

2. **Project → Export → Android** — Keystore section:

   | Field | Value |
   |-------|-------|
   | `keystore/release` | Full path to `titan_clash_release.keystore` |
   | `keystore/release_user` | `titan_clash` |
   | `keystore/release_password` | Your store password |

### Exporting the APK

1. **Project → Export**.
2. Select the **Android** preset (pre-configured in `export_presets.cfg`).
3. Click **Export Project** → name it `TitanClash.apk` → **Save**.
4. Transfer to your device and install
   (enable *Install from unknown sources* in Android Settings if needed).

### One-click deploy to a USB-connected device

1. Enable **USB Debugging** on the device (Developer Options).
2. Connect via USB; confirm the ADB prompt on the device.
3. In the Godot editor, click the **Android icon** in the top-right toolbar.
4. The editor builds, installs, and launches the game automatically.

### Build configuration summary (`export_presets.cfg`)

| Key | Value |
|-----|-------|
| `package/unique_name` | `com.labirinto.titanclash` |
| `package/name` | `Titan Clash` |
| `version/name` | `1.0` |
| `version/code` | `1` |
| `screen/orientation` | `1` (portrait) |
| `custom_build/min_sdk` | `"24"` (Android 7.0) |
| `custom_build/target_sdk` | `"34"` (Android 14) |
| `architectures/arm64-v8a` | `true` |
| `screen/immersive_mode` | `true` |

---

## 7 · Project file map

```
autoload/
  GameManager.gd          Singleton — score, lives, stage, canister tracking

player/
  TitanPlayer.gd          Player controller — routes attacks by selected_titan
  TitanPlayer.tscn        CharacterBody2D + all VFX nodes + touch buttons

titans/
  TitanBase.gd            Physics, health, animation state machine (base class)
  Godzilla.gd             Standalone class (beam, 25 % damage resist)
  KingKong.gd             Standalone class (axe slam, double jump)
  SkarKing.gd             Standalone class (whip pull, wall cling/jump)
  Shimo.gd                Standalone class (frost breath, glide, ice patches)
  IcePatch.gd / .tscn     Shimo passive — slowing ground hazard
  skar_king_bg_remove.gdshader  Colour-key shader for Skar King PNG
  godzilla_frames.tres    SpriteFrames with AtlasTexture regions
  king_kong_frames.tres
  scar_king_frames.tres
  shimo_frames.tres

scenes/
  MainMenu.tscn / .gd     Lightning title animation + parallax background
  CharacterSelect.tscn / .gd  4 titan cards → GameManager.selected_titan
  StageSelect.tscn / .gd  3 stage cards with lock/unlock
  HUD.tscn / .gd          Health pips, score, lives, canister counter
  StageBase.gd            Shared scaffold for procedural stages
  Stage2.tscn / .gd       Destroyed Tokyo — concrete + neon platforms
  Stage3.tscn / .gd       Arctic Wasteland — ice physics + snow particles
  BossTitan.tscn / .gd    AI titan (inherits TitanPlayer, AI state machine)
  GameOver.tscn / .gd     Death screen + retry / main menu
  Results.tscn / .gd      Score / canisters / time + next stage

level/
  level.tscn              Stage 1 — Hollow Earth TileMap level
  BossTrigger.tscn / .gd  Area2D that spawns the boss
  coin.tscn               Monarch energy canister collectible

enemy/
  enemy.tscn / .gd        Patrol AI + damage / stagger / freeze / pull / slow

audio/
  sfx/                    17 SFX placeholder OGGs
  music/                  5 music placeholder OGGs

Assets/
  godzilla.png            1408 × 768, frame 469 × 384, 5 px inset
  king-kong.png           2816 × 1536, frame 938 × 768
  scar-king.png           2816 × 1536, frame 938 × 768 (shader bg removal)
  shimo.png               2770 × 1454, frame 923 × 727

export_presets.cfg        Android export — com.labirinto.titanclash, portrait, minSDK 24
```

---

## 8 · Titan stats

| Titan | Speed | Power | Range | Defense | `walk_speed` | `attack_cooldown` | Passive |
|-------|:-----:|:-----:|:-----:|:-------:|:------------:|:-----------------:|---------|
| Godzilla  | 2 | 5 | 5 | 4 | 120 | 2.0 s | 25 % incoming damage reduction |
| King Kong | 5 | 4 | 2 | 3 | 200 | 1.0 s | Double jump · 1.4 × air control |
| Skar King | 4 | 3 | 4 | 2 | 170 | 1.2 s | Wall cling · wall jump · wall slide |
| Shimo     | 3 | 4 | 4 | 3 | 150 | 1.5 s | 0.7 × fall gravity · ice patches every 1.5 s |

---

## 9 · Licence

Original Godot 2D Platformer demo — **MIT** © Juan Linietsky, Ariel Manzur and contributors.
Titan Clash additions — **MIT** © Labirinto 2026.
Titan sprite sheets — all rights reserved by their respective copyright holders;
used here under personal/non-commercial basis only.
