# Stormkeepers · Sunrise

Open **dist/Stormkeepers-Sunrise-Lighting.rbxlx** directly in Studio to play. No plugin or build step is required to use that file. The rest of the project is for editing the same game as separate files.

## Where to work

| Location | What it controls |
|---|---|
| src/server/Keeper.server.lua | Rewards, training, passes, receipts, owner actions and multiplayer |
| src/server/Profiles.lua | Saves and migration |
| src/shared/Rules.lua | Prices, rebirths, pets, training, timing and Roblox offer IDs |
| src/shared/Interface.lua | Menus, tutorial and HUD |
| src/shared/SkillTree.lua | Draggable upgrade map, zoom and level previews |
| src/shared/AdminPanel.lua | Owner events and player controls |
| src/shared/TrainingCourt.lua | Skyport coaches, lifting poses and payout effects |
| src/shared/SkyHUD.lua and Skin.lua | Shop, wheel, controls and styling |
| src/shared/Presentation.lua | Sky cycle, companions, island weather, Forge gems and navigation |
| src/client/Flight.client.lua | Local startup and rendering |
| assets/worlds | Four separate editable island and Skyport models |
| assets/art and assets/ui | 3D templates, HUD, buttons and console artwork |
| place.xml | Services, lighting, camera, spawn, owner ID and source placeholders |
| files.json | Links between source paths and the objects in place.xml |

The shared folder maps to ReplicatedStorage. Only the client code loads the rendering and UI modules.

## Rebuild the complete place

1. Extract the entire ZIP. Keep the folder structure together.
2. Edit the Lua files or models. For example, change the cycle length in Rules.lua.
3. On Windows with Python 3.9 or newer, double-click **Build.cmd**. On Linux or macOS run `python3 build.py` from this folder. The full build uses only the Python standard library.
4. Open the regenerated file in **dist** and press **Play**. The builder writes over the previous output. Save any Studio-only edits separately first.

To keep changes made to a model in Studio, export the single updated root as a matching XML model (.rbxmx) under assets before rebuilding. Keep its object name and class. Preserve all gameplay object names and keep scripts in src. Changes saved only to the place do not automatically flow back to the source.

## Optional live code editing

With [Rojo 7](https://rojo.space/docs/v7/getting-started/installation/) and its Studio plugin, open the built place and run `rojo serve scripts.project.json` here. Connect the plugin and review the proposed changes. This mapping covers the eleven scripts. Rebuild and reopen the place to pick up model edits such as the cut gems in `assets/worlds/Skyport.rbxmx`.

## Lighting and checks

The earlier file left the lighting mode unspecified. This edition selects Realistic lighting with PrioritizeLightingQuality enabled and the matching Future value for older readers. These are higher-fidelity settings than Soft. Check the lighting at noon and at night on your target devices. If performance suffers, try Soft and disable PrioritizeLightingQuality in Studio. To make that change persist across source builds, set LightingStyle to 1, PrioritizeLightingQuality to false and Technology to 1 in place.xml.

See **Owner-Guide.md** for gameplay, ownership, pass setup and publishing checks.
