# Gacha Legends — project status

> Last documentation update: 2026-12-14  
> Working branch: `ui/home-button-navigation`  
> Repository: [azvirastallone-ctrl/SUMMONSISTEM](https://github.com/azvirastallone-ctrl/SUMMONSISTEM)

This file records the current development handoff. It distinguishes code present in GitHub from features that have actually been validated in Roblox Studio. A file existing in the repository does **not** mean it has been installed or tested in Studio.

## Working agreement

- Prepare and review changes in GitHub first.
- Work on `ui/home-button-navigation`; do not push directly to `main` or merge branches unless explicitly approved.
- Fetch the latest file and blob SHA before every edit.
- Make focused commits with descriptive messages.
- Preserve existing gameplay systems and data contracts. Do not replace working systems just to simplify integration.
- Install and test one phase at a time in a separate Roblox test experience.
- Mark a feature Studio-tested only after the developer has run it in Studio and reported the result.

## Current branch snapshot

- The branch contains the shared UI foundation, phone-style Home hub, navigation and adapters for legacy Characters, Summon and Shop interfaces.
- The UI documentation also records Game Modes, Enchantment, Missions and Battle Pass work, plus design/status pages for future destinations.
- Existing Characters and Summon systems are protected. Characters remains the source of truth for owned troops, equipment and character progression. Summon retains its existing banner, pity, guarantee, history and reward flow.
- Mission and Battle Pass code/configuration exists, but gameplay event hooks and reward/purchase claim flows remain incomplete as documented in `UI/README.md`.
- The repository includes `UI/PhonePropFactory.luau`, a provisional procedural smartphone prop intended for an R6 character's `Right Arm`. It has not yet been integrated into HomeScreen/Main and has not been validated in Roblox Studio.
- The phone's cinematic open/idle/close animations, camera framing and movement lock are planned, not implemented. Animation asset IDs have not been supplied or published.

## Phone prop — current handoff

**File:** `UI/PhonePropFactory.luau`  
**Studio destination when ready for the isolated prop test:** `ReplicatedStorage > GachaLegendsUI > PhonePropFactory` (ModuleScript)

The module builds a temporary Gacha Legends smartphone from Parts, welds its pieces to a GripRoot, and welds that root to the R6 `Right Arm`. It exposes:

- `PhonePropFactory.Create(character, gripOffset)`
- `PhonePropFactory.Remove(character)`
- `PhonePropFactory.GetDefaultGripOffset()`

The default grip offset is provisional and must be visually tuned in Studio. The prop should first be tested by itself. Do not integrate it into the phone UI or add animation/camera control until the prop's placement and attachment are confirmed.

### Prop test checklist

- [ ] Install the ModuleScript at the path above.
- [ ] Confirm the place uses an R6 avatar.
- [ ] Confirm the prop is generated without errors.
- [ ] Confirm it is attached to `Right Arm`.
- [ ] Confirm every part stays welded while the character moves.
- [ ] Check screen orientation, back details and hand alignment.
- [ ] Adjust the grip offset only after reviewing an in-Studio screenshot.
- [ ] Remove any temporary test LocalScript after validation.

## Planned cinematic phone sequence

After the prop passes its isolated test:

1. Create/publish three animations authored for R6: `Phone_Open`, `Phone_Idle` (looped), and `Phone_Close`.
2. Record the real Roblox animation asset IDs; never use placeholder or invented IDs.
3. Implement a separate cinematic controller for animation, camera and movement handling.
4. Preserve and restore the player's prior camera and control state on close, death, respawn, errors and navigation to another app.
5. Ensure the avatar preview in HomeScreen includes/synchronizes the prop if the prop is visible in the viewport.
6. Validate repeated open/close, respawn, death and app-navigation flows in Studio.

The intended motion is a cinematic one-handed phone draw using the R6 right arm. The camera should frame the character while the phone hub is open. Movement should be locked only while appropriate and restored safely afterward.

## Next actions

1. **Immediate:** run the isolated R6 phone prop test in Studio; report screenshots and any Output errors.
2. Tune the prop offset/orientation based on the actual test result.
3. Only after prop approval, create and publish the three R6 animations.
4. Implement the cinematic controller as a separate module and integrate it with the existing HomeScreen lifecycle and Main navigation.
5. Validate the complete phone experience in Studio.
6. Continue the documented UI validation and remaining gameplay integrations in `UI/README.md` and `UI/TEST_PLAN.md`.

## What is not being claimed

- The provisional phone prop has not been Studio-tested.
- The phone prop is not yet installed or wired into HomeScreen.
- Cinematic phone animations, camera control and movement locking are not implemented.
- No claim is made that every feature listed in the UI roadmap is fully playable.
- This documentation update does not change `main`, install anything into the user's local Roblox Studio, or run a Studio test.
