# Characters — UI redesign specification

The Characters archive is allowed to receive a complete visual redesign. Its
existing server contract, data model and gameplay actions remain protected.
The visual direction is Wuthering Waves: a large central 3D character stage,
minimal high-contrast panels, restrained metallic accents and compact tabs.

## Target composition

1. **Left roster rail:** character search, rarity/element filters, owned roster
   and selection state. Locked and owned characters must remain distinguishable.
2. **Central 3D stage:** the selected character is the visual focus. Use the
   existing ViewportFrame / WorldModel / Camera pipeline, not a 2D portrait as
   the main presentation. Character name, rarity, element and combat role sit
   around the stage without covering the model.
3. **Right information panel:** level, ascension, core stats, combat type and
   current progression context. Values must come from GetCharacterData and
   CharacterSystemConfig; never fabricate owned data.
4. **Section navigation:** Overview, Weapon, Forte, Resonance Chain, Echoes
   and Outfits remain available. Their detail panels may be visually rebuilt.
5. **Action area:** level-up, ascension, weapon actions, Forte upgrades,
   Resonance Chain and outfit actions continue to call the existing
   CharacterAction RemoteFunction with the existing server validation.

## Systems and information that must survive

- Owned character roster and ownership state.
- Character level, ascension, experience and stat calculations.
- Weapon collection, equipment, weapon levels, ranks and ascension.
- Forte skill levels and material costs.
- Six Resonance Chain nodes and their individual skill/stat effects.
- Echo slots and any data already returned by the server.
- Outfits/skins, ownership and acquisition source.
- Search, filters, character selection, close behavior and C-key fallback.
- Existing UIController open/close bridge and CharactersClosed notification.

## 3D model library dependency

The client already creates a ViewportFrame, WorldModel and Camera. It clones
models from ReplicatedStorage.StellarOdyssey.CharacterModels and frames them
using CharacterPresentation.SectionCamera.

The current repository does not contain that model folder or published rig
assets, and CharacterPresentation.Enabled is false. Therefore the 3D stage is
prepared but cannot display the actual cast until the character rigs are
added. Do not substitute generic dummy models or generated 2D art.

Model requirements:
- One Model per character, named with the exact character key used by
  AssetCatalog.CharacterInfo (for example Kafka or March7th).
- Rig parts must be descendants of the Model and form a valid character pose.
- Add a Humanoid or AnimationController with Animator if idle animation is
  required. Idle animation IDs are configured per section.
- Keep model assets under ReplicatedStorage.StellarOdyssey.CharacterModels.
- Set CharacterPresentation.Enabled = true only after the model library is
  present and at least one character rig has been checked in Studio.

## Integration boundaries

- Keep CharactersServer and PlayerData as the authoritative data/action layer.
- Do not create a second character inventory or duplicate progression store.
- Do not change RemoteFunction names or payload contracts without auditing
  both CharactersClient and CharactersServer.
- Keep the shared UI navigation adapter additive. Closing Characters from the
  close button must notify Main; closing it from navigation must not bounce
  the player back to Home unexpectedly.
- Test in a separate Roblox test universe because PlayerData uses persistent
  DataStore state.

## Delivery sequence

1. Verify the existing client/server data contract and current character fields.
2. Build the new layout around the existing 3D viewport and section controllers.
3. Register the character rigs and idle animations.
4. Reconnect each existing action to its unchanged server validation.
5. Test every section, ownership state, character switching and close route.

Until the rig assets are installed, keep the viewport implementation prepared
and show an explicit model-unavailable state rather than fake character art.