# Maintenance Deck 7

A comedic 3D third-person adventure game built in Godot 4.3.

You are the lowest-rank mechanic on a massive colony spaceship. Every system on Maintenance Deck 7 is malfunctioning in strange and absurd ways. Doors demand compliments, robots need jazz music, and the coffee machine has seized control of life support. Fix everything using improvised tools, strange solutions, and creative thinking.

## How to Run

1. Download and install [Godot 4.3+](https://godotengine.org/download)
2. Open Godot and click "Import"
3. Navigate to this project folder and select `project.godot`
4. Click "Run Project" (F5) or press the Play button

## Controls

| Key | Action |
|-----|--------|
| W/A/S/D | Move |
| Mouse | Look / Camera orbit |
| E | Interact with objects |
| I | Toggle inventory |
| H | Show hint |
| Escape | Pause menu |
| Left Click | Select inventory item / Advance dialogue |
| Right Click | Combine inventory items (select one first, then right-click another) |

## Rooms

1. **Central Corridor** - The hub connecting all areas
2. **Broken Door Section** - Where the self-important Door AI lives
3. **Robot Maintenance Bay** - Home of a very depressed robot
4. **Cafeteria** - Where you'll find music and codes
5. **Storage Closet** - A tiny room packed with useful items
6. **Life Support Room** - The coffee machine's domain
7. **Engine Control Room** - The final destination

## Puzzle List (10 Puzzles)

### Inventory Puzzles
1. **The Flattered Door** - Find the Compliment Generator (Storage Closet) and use it to praise the Door AI (Broken Door Section)
2. **Depressed Robot** - Find the Music Chip (Cafeteria) and Broken Speaker (Robot Bay), combine them, then play jazz for the robot
3. **Coffee Machine Overlord** - Find the Decaf Packet (Storage Closet) and use it on the megalomaniac coffee machine (Life Support)
4. **Engine Restart** - Collect the Engine Key and solve all other puzzles, then use the console

### Environmental Puzzles
5. **Gravity Panel** - Use your Wrench (Central Corridor) on the broken gravity panel (Robot Bay)
6. **Pipe Reroute** - Use the Pipe Segment (Storage Closet) on the broken junction (Life Support)
7. **Fuse Box** - Use the Replacement Fuse (Storage Closet) on the blown fuse box (Life Support)

### Dialogue Puzzles
8. **Convince Janitor Bot** - Find the Janitor Badge (Broken Door Section) and show it to the Janitor Bot (Central Corridor)
9. **Password Riddle** - Answer the security terminal's riddle: "A keyboard!" (Broken Door Section)
10. **Cafeteria Code** - Enter 7734 on the keypad (hint on the Daily Specials board in Cafeteria)

## Walkthrough (Suggested Order)

1. Pick up the **Wrench** from the workbench in Central Corridor
2. Go to **Broken Door Section**: pick up the **Janitor Badge**, solve the **Password Riddle**
3. Return to Central Corridor, show badge to **Janitor Bot** to unlock Cafeteria
4. Go to **Cafeteria**: pick up **Music Chip**, solve **Cafeteria Code** (7734) to unlock Storage Closet
5. Go to **Storage Closet**: grab Compliment Generator, Decaf Packet, Fuse, Pipe Segment
6. Return to Broken Door Section, use **Compliment Generator** on Door AI to unlock Robot Bay
7. Go to **Robot Maintenance Bay**: pick up Broken Speaker, combine with Music Chip to make Jazz Speaker
8. Play jazz for the **Depressed Robot**, fix the **Gravity Panel** with wrench
9. Go to **Life Support Room**: fix **Pipe Reroute** and **Fuse Box**, defeat **Coffee Machine** with decaf
10. Go to **Engine Control Room**: pick up Engine Key, select it, use the console

## Technical Details

- Engine: Godot 4.3 (Forward Plus renderer)
- All geometry uses CSG boxes and primitive meshes (low-poly style)
- Procedurally generated audio (ambient hum, click sounds, success chimes)
- No external assets required

## Project Structure

```
project.godot          - Engine config, input mapping, autoloads
scenes/
  MainMenu.tscn        - Title screen
  Player.tscn          - Player character (instanced in each room)
  rooms/               - 7 room scenes
  ui/                  - UI scenes (HUD, inventory, dialogue, menus)
scripts/
  player/              - Player controller, camera, interaction detector
  systems/             - Autoload singletons (GameManager, Inventory, Dialogue, Audio, Hints)
  interactables/       - Base classes (Interactable, PickupItem, UseObject, NPC, DoorTransition)
  puzzles/             - Puzzle-specific scripts
ui/                    - UI scripts
```

## Known Issues

- Assets are placeholder primitives (boxes, capsules, spheres) - functional but not pretty
- No save/load system - game must be completed in one session
- Audio is procedurally generated simple tones - no music tracks
- Camera may clip through thin walls at certain angles
- Daily Specials board in Cafeteria is visual-only (the code 7734 is mentioned in the keypad dialogue hint)
- Item combination only works via right-click in inventory (select first item with left-click, then right-click second item)
