# Ayham's Room — 2D iOS Character Prototype

A lightweight SwiftUI bedroom interaction prototype for iPhone.

## Character animation update
- Includes a 3×3 atlas of nine illustrated full-body poses based on the supplied character art direction.
- The game switches pose artwork for resting, waking, smiling/waving, surprised, stretching and walking interactions.
- SwiftUI adds subtle breathing, scale and rotation effects; haptics and dialogue remain available.

## Important technical note
This is **pose-based 2D sprite animation**, not a skeletal/bone rig. The arms and legs are not independently rigged or continuously articulated. For true full-limb animation, the character needs a layered PSD/Spine/DragonBones rig (separate torso, upper/lower arms, hands, thighs, shins, feet, head and hair layers) or a professionally authored frame-by-frame animation. The included atlas is a practical lightweight upgrade, not a claim of full skeletal animation.

## Build
1. Open `AyhamsRoom.xcodeproj` in Xcode on macOS.
2. Set your own Team and Bundle Identifier in Signing & Capabilities.
3. Build and test on an iPhone.
4. The GitHub Actions workflow can build an unsigned IPA artifact. Signing/distribution requires your own Apple signing setup and secrets.

## Controls
- Drag to look around the room.
- Tap the character for a reaction.
- Use Wake, Say hello, Water, Stretch and Walk actions.
- Sound and haptics can be toggled in Settings.
