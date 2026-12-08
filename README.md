# EscapeRoom
A point and click puzzle video game about escaping a room.

You wake up in a dark room with a locked door. Look around, collect items, fix what's broken, and find the code to get out.

### 🎮 [Play it in your browser](https://ruolinlai.github.io/EscapeRoom/)

![The room with the lights off](screenshots/room%28light_off%29.png)

## Features

- **Explore a full room**: walk between four walls, and look up at the ceiling or down at the floor.
- **Inventory system**: items you pick up go into the slots on the right side of the screen. Click an item to select it, then click something in the room to use it.
- **Circuit puzzle**: repair a broken circuit board by connecting the right wires to bring the power back.
- **Password lock**: work out the 4-digit code to open the door.

## Screenshots

| Circuit board puzzle | Escaped! |
| :---: | :---: |
| ![Circuit board puzzle](screenshots/circuit_board.png) | ![Success screen](screenshots/game_success.png) |

## How to Play

| Action | Controls |
| --- | --- |
| Look around | Click the arrows on screen, or use the arrow keys |
| Interact with objects | Left-click |
| Select / deselect an item | Click it in the inventory (it glows when selected) |
| Use an item | Select it, then click the object you want to use it on |
| Close a close-up view | Click the **X** in the top-left corner |

Messages at the top of the screen tell you when something is locked, broken, or has no power, which is often a hint about what to do next.

<details>
<summary><b>Walkthrough (spoilers!)</b></summary>

1. Find the **key** in the room and pick it up.
2. Select the key and use it on the locked **cabinet** to open it.
3. Take the **wire** from inside the cabinet.
4. Select the wire and use it on the broken **circuit board**.
5. In the circuit view, draw the correct single connection between the nodes and press **OK**. The lights and the TV turn back on.
6. With the power back, look around for clues to the door code.
7. Enter the 4-digit code on the door's keypad and walk out.

</details>

## Running the Game

The easiest way to play is the [browser version](https://ruolinlai.github.io/EscapeRoom/). No download needed.

To run it from source instead: the game is built with [Godot Engine](https://godotengine.org/) **4.7**.

1. Download and install Godot 4.7 (or newer).
2. Clone this repository:
   ```bash
   git clone https://github.com/RuolinLai/EscapeRoom.git
   ```
3. Open Godot, click **Import**, and select `new-game-project/project.godot`.
4. Press **F5** (or the ▶ Play button) to run the game.

## Project Structure

```
docs/           # Web build of the game, published with GitHub Pages
new-game-project/
├── assets/     # Room backgrounds, objects, items, and UI images
├── scenes/     # Godot scenes (.tscn): walls, ceiling, floor, puzzles, UI
└── scripts/    # GDScript logic
    ├── game.gd                 # Room navigation and inventory
    ├── global.gd               # Shared game state (items, progress)
    ├── line_manager.gd         # Circuit wiring puzzle
    ├── password_scene.gd       # Door keypad
    └── NotificationManager.gd  # On-screen messages
```
