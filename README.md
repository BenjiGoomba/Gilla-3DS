# Gilla 3DS Prototype

This repository now has two prototypes:

- **LÖVE Potion 2D** (`lovepotion/game/main.lua`) is the native homebrew-oriented version for Nintendo 3DS. It adapts the Unity prototype's full playable loop to 2D: walk/run/jump/climb in the mine lobby, two AI modes, seven visually distinct monsters with different abilities, bottom-screen monster/cosmetic inventory, captured-runner portrait and safe swipe tag-out, and a locally saved touchscreen outfit drawing.
- **Unity 3D** (`Assets/Scenes/Prototype.unity`) is the earlier desktop prototype. Unity does not export this project to 3DS.

The LÖVE version now follows the supplied Gilla reference in 2D: Gilla has a bright blue rounded body, oversized googly eyes, long animated arms, and no legs; AI Gillas use a rainbow of green, yellow, red, cyan, purple, and orange variants across the modes. The mine lobby has timber supports, rail tracks, lanterns, ore crates, and marked mode gates; the bottom-screen locker uses aged-metal and amber mine-terminal styling. The monster arena and race course share the same cave palette and industrial details. These are original procedural drawings, not copied maps, logos, textures, or meshes.

The lower part of the desktop window previews the 3DS bottom touchscreen. Its paged inventory includes The Grinner, The Robot, Rot, Crush, Pickaxe, Skewer, and Shapeshifter, plus Classic, Frost, and a custom outfit editor. Draw on the Gilla stencil with the palette, then save the design locally; the saved drawing appears on the character as a chest emblem and tints its outfit. Each monster uses its own face, body markings, color treatment, and moving limbs, guided by the supplied references: Grinner's pale body and red grin, Robot's rusted plating and chainsaw arm, Rot's mossy skin and skull-like sockets, Crush's heavy asymmetrical arms, Pickaxe's hunched mask and pickaxe, and Skewer's horns and spear. These are original procedural 2D drawings, not copied textures or 3D models. **Pickaxe is the only default monster with legs**; Gilla and the other default monsters are legless. Custom builds can select the Legs passive. The marked **Future** panel stays open for later features. All monsters are selectable in this prototype so their models and abilities can be tried without a progression system.

The bottom-screen **Workshop** lets you build and save up to 12 custom monsters by choosing a base model, attaching an accessory, painting the model and accessory, and equipping exactly three different passives. The 50 choices include the seven monsters' signature abilities, movement and jump upgrades, stealth, climbing, stun and range perks, and visual auras. Custom builds persist locally in `gilla-custom-monsters.txt`; select a saved build and tap **Delete** to remove it after confirming. Use the on-screen search keyboard in Monsters, Cosmetics, and Passives to filter each list. The three starter selections are Teleport, Legs, and +20 Move Speed.

Movement now accelerates and eases to a stop, with buffered/coyote-time jumps, sprint stamina, and a bottom-screen stamina meter. Race opponents have distinct speeds and jump timing and can finish the course; monster-mode runners use different evasion patterns and speeds. Walking/running animation, monster-specific arm motion, and custom leg stride are kept lightweight for the 3DS renderer.

## Run the 2D 3DS game

For desktop testing, install LÖVE and run `love lovepotion/game`. The game shows the simulated top and bottom screens side by side; use WASD/arrows, Space, and Z.

On a 3DS with compatible homebrew/custom firmware:

1. Download the Nintendo 3DS `.zip` from the [latest LÖVE Potion release](https://github.com/lovebrew/lovepotion/releases/latest) and copy its `lovepotion.3dsx` to `sdmc:/3ds/lovepotion/`.
2. Copy `lovepotion/game/main.lua` from this repository to `sdmc:/3ds/lovepotion/game/main.lua`.
3. Launch LÖVE Potion from the Homebrew Launcher.

This repository contains the Lua game source, not a prebuilt `.3dsx` or `.cia`. The port targets LÖVE Potion 3.0.2's 3DS APIs and input mappings.

### Build a 3DS package with devkitPro

The **Build 3DS package** GitHub Actions workflow uses the official `devkitpro/devkitarm` container to build the LÖVE Potion 3.0.2 runtime, then bundles it with this game's Lua source. Push the workflow to GitHub, open **Actions → Build 3DS package**, and choose **Run workflow**. Download the `gilla-3ds-devkitpro` artifact and extract its `3ds` folder to the root of the SD card. Launch `sdmc:/3ds/lovepotion/lovepotion.3dsx` from the Homebrew Launcher.

This builds the LÖVE Potion runtime with devkitPro; it does not compile Lua into a standalone native game or produce a `.cia`. The workflow has not yet been run in GitHub Actions, and actual 3DS hardware testing is still needed.

To open the earlier 3D prototype, use Unity **2022.3 LTS**, open `Assets/Scenes/Prototype.unity`, and press Play.

## LÖVE Potion controls

- **Circle Pad**: accelerate/move; **L/R**: pan the view left/right in steps; **Y**: sprint while stamina remains
- **A**: jump; near a lobby portal, start that mode
- **X**: toggle climbing near the marked wall; use the selected monster ability during the monster mode
- **B**: return to the lobby
- **Bottom touchscreen**: choose modes, search monsters/cosmetics/passives, build and save custom monsters, equip cosmetics, use abilities, swipe a captured runner's portrait to tag out safely, and draw/save a custom outfit
- **Desktop**: WASD/arrows move, Shift sprints while stamina remains, Q/C pan the view, Space jumps, E/X toggles climbing, Z uses the ability; the simulated top/bottom screens appear side by side

## Earlier Unity 3D prototype

The legacy Unity prototype can still be opened as described above. Its controls are:

- **WASD**: move; while climbing, W/S climb and A/D move sideways
- **Left Shift**: run
- **Space**: jump
- **E**: hold near the blue climbing wall in the lobby
- **V**: switch between third-person and first-person
- **Q**: use the selected monster ability in Be the Monster
- **Click the Game view**: capture the mouse for camera look; **Escape** releases it
- **Backspace**: return from a mode to the lobby
- **Bottom inventory**: tap Monsters/Cosmetics and then an item
- **Custom Outfit**: choose it in Cosmetics, draw on the Gilla stencil, then press Save

In **Don't Splash**, race the bots across the platforms and reach the gold finish before time runs out. In **Be the Monster**, grab each runner and use the bottom-screen **Use Ability** button or swipe across their portrait to tag them out safely. Tags create a brief, stylized red splatter on the ground; the game remains non-graphic, with no wounds or dismemberment.

The Unity characters are low-poly procedural prototypes made with built-in primitives. Its project caps play at 30 FPS, disables shadows, and limits pixel lights. The desktop UI only previews a bottom-screen layout; native dual-screen output is not implemented for Unity. Its generic joystick mapping and 3DS/CIA build path remain unverified.
