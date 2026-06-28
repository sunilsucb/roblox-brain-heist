# BrainHeist

A Roblox starter project inspired by the buy/defend/steal loop popularized by games like *Steal a Brainrot*.

## What this is

- A starter, not a polished shipping game
- Same broad loop:
  - buy weird units from a conveyor
  - units generate passive cash
  - store them at your base
  - steal from unlocked enemy bases
  - rebirth for stronger progression
- Original placeholder names/assets so you are not just shipping a copy-paste clone

## What's included

- Rojo project file: `default.project.json`
- Shared config and unit definitions
- Server services for:
  - player state
  - base assignment + locking
  - conveyor purchases
  - passive income
  - stealing + banking stolen units
  - rebirth pad logic
- Basic HUD script

## Studio setup

1. Create a new baseplate in Roblox Studio.
2. Add Rojo if you use external sync.
3. Open this folder in your Rojo workflow.
4. In Workspace, create:
   - a folder named `Bases`
   - inside it, SpawnLocation parts named `Base1`, `Base2`, `Base3`, etc.
   - an optional part named `RebirthPad`
5. Run the game with 2+ test players.

## What you still need to add

- Real art, memes, audio, and animations
- Better base visuals and slot placement
- Tool combat / stun bat
- Proper notifications and VFX
- DataStore saving
- Anti-exploit checks
- Monetization / gamepasses
- Matchmaking and balancing

## My blunt advice

Do **not** ship it as an exact clone. Roblox copycats can pop short-term, but the better move is:

- keep the addictive loop
- change the theme
- invent your own cast
- add one mechanic the original does not have

Good directions:

- Steal a Startup
- Steal a Meme Zoo
- Steal a Crypto Creature
- Steal a School Chaos Pet

## Fast next step

If you want, I can do either of these next:

- make this into a cleaner Roblox Studio-ready v2 with remotes, UI, saving, and combat
- re-theme it into something funnier/original so it has a shot at actually standing out
