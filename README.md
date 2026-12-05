# Requiem

Requiem is an Apoli data pack based on the Requiem mod by Ladysnake. The first time you die, the game stops and asks what kind of soul you have. A mortal soul dies the normal way. A demon soul leaves its body as a ghost that flies, slips through walls and possesses mobs, and that can only get a human body back by curing an undead one from the inside. Names follow the mod, so the soul types are Mortal and Demon.

Origins is optional. With it installed, players pick their soul type from a Soul Type layer when they join, and the death menu never opens.

## Requirements

- Minecraft 1.20.1 or 1.21.1, on Fabric or NeoForge
- Apoli 1.147.0 or newer
- Origins, only for the Soul Type layer

Put the folder, or a zip of it, in the world's `datapacks` folder. The menu art, effect icons, overlays and shaders are in the pack's `assets` folder, and Apoli sends them to every player who joins, so nobody has to install a resource pack.

## The first death

When a player who hasn't picked a soul type would die, the death is held back. Time stops around them, mobs stop attacking, and the mod's remnant choice dialogue appears: plain text over the dimmed world, with the choices listed below it and an arrow next to the selected one. Hover a choice or move with the arrow keys, then click or press Enter. Esc doesn't close the dialogue, so the player has to answer it. Choosing an ordinary life gives a normal death and a mortal soul. Choosing to become a demon makes them die and come back on the spot as a ghost.

The choice is stored in the resource `requiem:soul/soul_type`, where 0 is undecided, 1 is mortal and 2 is demon. An operator can change it at any time:

```
resource set @s requiem:soul/soul_type 2
```

That command makes a player a demon, and their next death turns them into a ghost. The resource `requiem:soul/form` holds the body itself: 1 is a ghost and 0 is a body, so setting it to 1 pulls the soul out right away and 0 puts it back.

## Ghosts

A ghost flies, takes no damage except from the void, and is invisible to players and mobs. Mobs don't target it at all. Ghosts can see each other. A ghost can't pick up or use items, touch blocks, sleep or set off sculk, and its footsteps make no sound. Its screen has a blue tint with frost at the edges, and the health, hunger and armor bars are hidden.

### Freeform

Walk into a wall while holding the forward key. After about a second of gathering, with particles and rising sounds, the ghost can pass through for a little over half a second. Holding sneak during that window sinks it through the floor. A ghost still inside a block when the window closes keeps phasing until it gets out, and goes back to where it started if it can't. Bedrock, barriers, portals, end portal frames, structure blocks and command blocks can't be crossed.

### Possession

Look at a mob within 5 blocks and press attack or use. The soul is pulled into the body over a second and a half, and then the player controls it. The body's health becomes the player's health, and the player moves at the body's speed and has its armor. Damage the player takes goes to the body, and the body's own attacks are used in melee.

The body brings its traits along. Bats, bees, blazes, ghasts, phantoms, vexes, allays and parrots fly, spiders climb, fish and other swimmers swim faster, and chickens fall slowly. A vex passes through walls. A Warden is blind but sees moving creatures nearby, and undead bodies burn in daylight. Many bodies also change how the world looks, such as the creeper, spider and enderman views from vanilla, and others for bees, dolphins, fish, mooshrooms and animals that see fewer or more colors.

Some bodies have an ability on the use key. Blazes and ghasts shoot fireballs, llamas spit, snow golems throw snowballs, creepers explode, endermen teleport where they look, evokers summon a line of fangs, and the Warden fires a sonic boom.

Bodies that can hold items, such as zombies, skeletons, piglins, villagers, illagers, foxes and endermen, let the player pick items up and use them, so a demon can get back the things it dropped when it died. Other bodies can't touch items.

Players, armor stands, the Ender Dragon and the Wither can't be possessed. When a body dies, the ghost is thrown out and gains a level of Attrition. Golems and shulkers can be left with the Dissociation key, which is the comma key by default, and sneaking also leaves a shulker. Any body can be left that way while the player has Emancipation. Every other body keeps the ghost until it dies or is cured, and pressing the Dissociation key in one says so.

When the player leaves a body or the body dies, their whole inventory drops on the spot. The `requiem:possession_keep_inventory` gamerule changes that.

### Getting a body back

Possess a zombie, husk, drowned, zombie villager, zombified piglin, giant, skeleton, stray, wither skeleton or bogged. Give the player or the body Weakness, then eat a golden apple. After two to three minutes the body turns into the player's own body again. The soul is still a demon's, so the next death makes a ghost again.

### Death grip

Some deaths keep a demon's soul tied to a dead body, and the player comes back possessing it. Drowning in a dark ocean brings them back as a drowned, suffocating in sand as a husk, dying in lava in the Nether as a wither skeleton, and being killed by a zombie in the dark as a zombie.

## Status effects

| Effect | What it does |
| --- | --- |
| Attrition | Takes 20% of the maximum health for each level, up to level IV, and passes to a possessed body along with the player's other effects. A demon gains a level each time it comes back as a ghost or loses a body. It wears off 15 seconds after the player is back in a body of their own. |
| Emancipation | Lets the player leave any body with the Dissociation key, their own included, which drops their inventory and leaves them a ghost. |
| Reclamation | Lowers Attrition by its own level when it runs out. Leaving a body clears it. |
| Penance | Level I stops a body from being cured. Level II pulls a demon's soul out of its body and deals 8 damage to a mortal. Level III deals 12 damage to a mortal, throws a ghost out of its body and stops it from possessing. |

While a demon possesses a body, its soul slowly mends: each second there is a 1 in 200 chance that it loses a level of Attrition, which works out to about one level every three minutes.

## Gamerules

| Gamerule | Default | What it does |
| --- | --- | --- |
| `requiem:starting_remnant_type` | `0` | 0 asks each player on their first death. 1 makes every undecided player mortal, and 2 makes every undecided player a demon. |
| `requiem:disable_cure` | `false` | Turns off curing a body to get a human body back. |
| `requiem:soulless_possession_only` | `false` | Limits possession to golems, undead and phantoms, as in the original mod. |
| `requiem:possession_keep_inventory` | `0` | What happens to the inventory when possession ends. 0 drops it every time, 1 keeps it when the player leaves a living body and drops it when the body dies, and 2 always keeps it. |
| `requiem:hardcore` | `false` | Turn this on in hardcore worlds, because a data pack can't detect hardcore. Every death becomes final and skips the death menu, losing a possessed body kills the player, Attrition comes two levels at a time and kills past level IV, and souls stop mending. |

Set them like any other gamerule, for example `gamerule requiem:disable_cure true`.

## With Origins

The Soul Type layer offers Mortal and Demon. Picking one sets `requiem:soul/soul_type`, so the death menu never opens for that player. A Demon still starts in a body and becomes a ghost on its first death, as in the mod.

## Credits

The mechanics and the menu text come from Requiem by Ladysnake. The mod's code is GPL 2.0 and its art is all rights reserved, so the textures, shaders and menu art in this pack are new, and the sounds are vanilla ones.
