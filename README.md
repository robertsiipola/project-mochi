# Project Mochi

An open-world 3D platformer about a cat, made together. **Bell Hill** is a tiny playable experiment to find out what feels good before we decide how big the world should be.

![The cat and two routes to the hilltop bell](output/bell-hill.png)

## First session · 25 minutes

1. **Draw for 10 minutes.** Use the [one-page worksheet](output/pdf/Mochi-design-sheet.pdf). Each of you adds one feature to the cat. Draw a place the cat wants to reach and a way to get there. Save any decisions in [GAME_DESIGN.md](GAME_DESIGN.md).
2. **Play for 10 minutes.** In Finder, double-click **Play Mochi.command**. A Terminal window opens with the game. Try reaching the bell by both paths. Let the other person discover their own route. Switch roles.
3. **Choose one change in 5 minutes.** Ask each other which part you'd do again and what you wish the cat could do. Pick one thing to test, then play the same hill again.

| Action | Keyboard and mouse | PS5 DualSense |
| --- | --- | --- |
| Move | Arrow keys or WASD | Left stick or D-pad |
| Jump | Space | Cross (×) |
| Rotate the view | Drag left or right | Right stick left or right |
| Return to the start and reset the bell | R | Options |

## Play with a controller on Mac

The easiest way to start is to plug the DualSense directly into the Mac with a USB-C cable that carries data. For [Bluetooth pairing](https://support.apple.com/en-us/111100), unplug the controller and turn it off. Hold **PS + Create** until the light bar flashes, then select the controller in **System Settings → Bluetooth**. Create is the small button to the left of the touchpad.

Launch **Play Mochi.command** as usual. You can connect while playing, too. The hints change when you switch between the controller and keyboard. Tilt the left stick gently to walk or push it all the way to run. Close the game window to quit.

Other gamepads use the same positions if Godot detects them. On a Switch 2 Pro Controller, try **B** for jump and **+** for restart. If moving the stick doesn't bring up controller hints on this Mac, use the DualSense.

## Change something yourselves

Double-click **Edit Mochi.command**. In the Scene tree, click **Cat** and look in the Inspector for **Coat**, **Jump Height** and **Speed**. Try changing the coat color first. Save the scene and click the play triangle. The cat and decorations are built when the game runs.

Try a jump height of 2.1, then compare it with the original 1.75. Which makes it easier to land where you want? The original speed is 5.7. Choose one setting at a time so you can tell what helped.

## Work with Astra

Open this folder in Codex and select [GPT-6.3 Astra](https://help.openai.com/en/articles/20001275-chatgpt-work-and-codex) if available on your account. The game runs offline. It has no AI service or API key. Tell Astra the decision you made, the result you expect and what to leave alone.

> Read GAME_DESIGN.md. Try just this idea on Bell Hill — [our change]. We want to see [what should happen]. Keep both routes playable and expose one setting we can tune in Godot. Run the tests and tell us how to try the change together.

After each playtest, record what you want to keep. Save a local Git commit at each milestone. When the cat feels right, try one connected destination with a shortcut home. A map, quests and more islands can wait for that test.

## Setup and checks

This Mac has a project-local copy of **Godot 4.7.2 Standard** at `.tools/Godot.app`. Git ignores the editor and generated caches. Both launchers also look in Applications. All the art, animation, physics and chimes use built-in Godot features and GDScript. No add-ons, asset downloads, .NET SDK or separate code editor are required.

On a second computer, download [Godot 4.7.2 Standard](https://godotengine.org/download/archive/4.7.2-stable/) for that system, extract it, then use Godot's Import option to select [game/project.godot](game/project.godot). On Mac, place Godot.app in Applications to use the launchers. Matching [export templates](https://godotengine.org/download/macos/) are needed later to package a standalone game.

From the project folder on Mac, these checks import the project, exercise both routes and simulate gamepad inputs. The last check tests the game bindings without requiring a physical controller.

```sh
"./Play Mochi.command" --headless --import
"./Play Mochi.command" --headless --fixed-fps 60 --script ../tests/routes.gd
"./Play Mochi.command" --headless --fixed-fps 60 --script ../tests/controller.gd
```
