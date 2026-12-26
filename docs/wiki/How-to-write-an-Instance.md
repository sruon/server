# How to write an Instance

An instance is a private copy of a zone for one party, one alliance, or a group of players who share a run. This page covers how to write one for every instanced system in the game.

- [How it fits together](#how-it-fits-together)
- [A complete example](#a-complete-example)
- [Picking the type of an entrance](#picking-the-type-of-an-entrance)
- [Common tasks](#common-tasks)
- [Each system](#each-system)
- [Testing](#testing)
- [Startup errors](#startup-errors)

Many instances in the examples are marked `Bare`. Their entrance, floors and exits work, and their fights are placeholders.

## How it fits together

The YAML is the setup: who may enter, how long it lasts, where things are, and which mobs belong together. The script is what happens: which mobs come up when, what ends a floor, and where it leads.

| File | Holds | Needed |
|---|---|---|
| `data/zones/<zone>/instances.yaml` | Entrances, who may enter, time limit, mobs, places, exits | Always |
| `data/zones/<zone>/zone.yaml` | `type: [instanced]` | Always |
| `data/zones/<zone>/mobs.yaml` | The mobs. Each needs a `template` and an `at` | When it has mobs |
| `scripts/instances/<zone>/<name>.lua` | What it is, and what happens inside | Always |
| `scripts/globals/instance/kinds/<class>/init.lua` | What the instances of a system share | When there is any |

The server runs the entrance NPC, creates the run, keeps its time, goes through its steps, announces a wipe or a loss and takes players out. A script only says what is special about the instance.

### Classes

The first line of a script says what the instance is:

```lua
local content = InstanceAssault:new()
```

`InstanceAssault` has everything assaults share: the orders, the points, the Rune of Release. It is made from `Instance`, which has what every instance shares: taking the key item, and the messages for the time, a wipe and a loss. Content that shares nothing with others uses `Instance:new()`.

The script adds its own hooks to that:

```lua
function content:onCreated(instance, leader)
```

- `self` is the instance as the script and the YAML describe it, such as `self.slot` or `self.assault.mission`. It is the same for every run.
- `instance` is one run. What a run has to remember goes in `instance:getData()`.

The name of a hook says how it goes together with the one of its class:

| Hook | What happens |
|---|---|
| `on...`, such as `onCreated` | All of them run: `Instance`, then the class, then the script |
| `canJoin`, `canRegister`, `prepare` | The class and the script both have to say yes |
| `pickSteps` | The script gets what the class returned |
| `readOption`, `readTrade`, `eventParams` | The script's own, or else the one of its class |

A script never calls the hook of its class. It has already run, and calling it is an error.

The full list of hooks is at the top of [`scripts/globals/instance/base.lua`](https://github.com/LandSandBoat/server/blob/base/scripts/globals/instance/base.lua).

## A complete example

Troll Fugitives is an assault: everyone goes in with their orders, and the trolls have to fall. It takes four files.

**1. The zone is instanced.** `data/zones/lebros_cavern/zone.yaml`

```yaml
type: [instanced]
```

**2. The trolls have a place.** `data/zones/lebros_cavern/mobs.yaml`, under `spawns`

```yaml
  17035310:
    template: Broken_Troll_Soldier_pld
    script:   Broken_Troll_Soldier
    at:       [-367.600, -10.530, 230.561, 18]
    level:    [77, 80]
```

**3. The entrance and the instance.** `data/zones/lebros_cavern/instances.yaml`

```yaml
exit: {event: 102, manual_release: true, at: [681.950, -24.000, 369.936, 40]}

entrances:

  runic_seal:
    zone:   mount_zhayolm
    npc:    _1p3
    event:  203
    member: 208
    area:   2
    closed: nothing_happens
```

```yaml
  troll_fugitives:
    entrance:   runic_seal
    slot:       1
    time_limit: 30
    start:      [-459.912, -9.860, 342.319]
    assault:
      mission:         troll_fugitives
      suggested_level: 70
      points:          1000
      release_grid:    I-8
      rune_of_release: [-376.272, -9.893, 89.189, 0]
      ancient_lockbox: [-384.097, -10.000, 84.954, 49]
    groups:
      trolls: [Broken_Troll_Soldier]
```

**4. What happens.** `scripts/instances/Lebros_Cavern/troll_fugitives.lua`

```lua
local content = InstanceAssault:new()

content.steps =
{
    { name = 'trolls' },
}

return content
```

That is all of it. The Runic Seal needs no script. The step brings up the group with its name. Once the trolls are down there is no next step, so the run is won. The orders, the points and the lockbox are the same for every assault, so they are in its class.

### A new class

Write one when a second instance needs the same code. Each has a folder in `scripts/globals/instance/kinds/`, and the class is in its `init.lua`. What happens inside a run goes there, in more files when it gets long. What players do in town, such as picking up assault orders, stays outside.

```lua
---@class TInstanceDoomvoid : TInstance
InstanceDoomvoid = InstanceDoomvoid or Instance:extend()

function InstanceDoomvoid:onFirstEnter(player, instance)
    player:messageSpecial(zones[player:getZoneID()].text.TIME_TO_COMPLETE, instance:getTimeLimit() / 60)
end
```

Add its name to the globals in `tools/ci/sanity_checks/lua.sh`.

## Picking the type of an entrance

The client's event decides this, not the content. Look at what the entrance does on retail.

| Type | On retail | Used by |
|---|---|---|
| `queue` | The menu has an auto-transport option. The leader applies, waits, then enters | High-tier battlefields, Ambuscade, Odyssey, Omen, Dynamis - Divergence, Sortie, Master Trials, The Voracious Resurgence |
| `menu` (default) | The leader picks and the event waits until the area is ready | Assault, Salvage, Nyzul, missions, quests, Delve, Skirmish, Vagary, Incursion, Sinister Reign, Meeble Burrows, Maze Mongers, Campaign Ops |
| `instant` | No wait | Legion, the shared Dynamis - Divergence |

A `queue` entrance has three events. The other members get the one after `event`, and the leader gets the fourth after it when it is their turn. Every known queue is like that. Set `member` or `enter` for one that is not.

```yaml
  ambuscade_tome:
    zone:    mhaura
    npc:     Ambuscade_Tome
    type:    queue
    event:   374
    options: 3
    levels:  [119, 109]
```

`options` is how many choices the menu can hide. `levels` is what it shows as the content level.

In a `menu` entrance, some clients ask for the result through event updates. Those entrances need `ready_status`, which is 8 for all of them except the Runic Seal to Nyzul Isle, where it is 11.

`closed` is the message for a player who can enter nothing there. Without it, that is `nothing_out_of_ordinary`. Do not give the NPC a line in `DefaultActions.lua` as well. That one plays instead of the entrance.

The entrance's zone needs the messages of its type in `IDs.lua`. Copy the names from `Reisenjima` for `queue`, and from `Mount_Zhayolm` for `menu`. The numbers differ in every zone.

### How the menu finds the instance

- `slot`: the choice in the menu, 1 to 15. This is the usual way.
- `args`: event parameters, for an entrance without a numbered menu. When several instances are open to the player, the event gets the bits of all of them.
- `client_id`: the number the client sends back for the instance. What it sends along with it is in `instance:getSettings().variant`.

When the menu has numbers of its own, the class or the script reads them in `readOption(player, option)`. It returns the settings when the option is for this instance, and nil when it is not. `InstanceAmbuscade` does that. `eventParams(player)` is for an event that needs more than `args`.

## Common tasks

### Decide who may enter

| Rule | Where |
|---|---|
| A key item | `needs: {key_item: ...}`. It is taken from them on arrival, unless it says `consume: false`. Add `leader_only: true` when only the leader needs it |
| The whole alliance may go | `alliance: true` |
| A level | `min_level: 99` |
| A minimum number of players | `min_players: 3` |
| Opened by trading an item | `traded: true`, and `readTrade(player, trade)` in the script or the class |
| Strangers share a run | `shared: 36`, the number of players it holds |
| A mission, a quest, anything else for each player | `canJoin(player)` in the script or the class |
| Anything only the leader needs | `canRegister(player)` |

An instance without `needs`, `min_level` or a `canJoin` stays closed.

### Bring up mobs

- `mobs`: there from the start, like in any other zone. Those with `type: [scripted]` wait for a script.
- `groups`: down until the script brings them up, with a step or with `instance:spawnGroup(name)`. `instance:spawnGroup(name, count)` brings up that many of those that are down, at random. `onGroupDefeated(instance, group)` runs when all of a group is down.

Both list script names. A name takes every placed mob with that name. List ids to take only some:

```yaml
      north_east_boss:
        - Mamool_Ja_Savant: [17076315]
```

A mob with a `respawn` in `mobs.yaml` comes back in an instance too. For what happens to a single mob, there are `onMobSpawn(instance, mob)` and `onMobDefeated(instance, mob)`. They run for every mob, so check which one it is.

Someone who fights on the side of the players needs `allegiance: player` in their template. `self:letAlliesFight(instance, elapsed, seconds)`, called from `onTick`, lets them wait until a player draws, or until that many seconds went by.

### Shut and open doors

List the doors in the YAML. They have to be doors in `npcs.yaml`.

```yaml
    doors:
      shut: [_pi5, _pi6]
```

A step can open them with `opens`, and any hook with `self:openDoor(instance, name)`.

### React when a player uses something

`onTrigger(player, npc)` runs when someone uses an NPC, a door or a mob inside. The NPC's own script runs after it, unless the hook returns a number. Return 0 to keep a door shut.

```lua
function content:onTrigger(player, npc)
    if npc:getName() == 'Pesoso' then
        player:startEvent(7)
    end
end
```

What the players pick there arrives in `onEventUpdate` and `onEventFinish`.

`onEmote(player, emote, target)` runs when someone uses an emote, as in `wake_the_puppet`. `onFishingCheck(player, areaId)` returns what can bite, as in `desperately_seeking_cephalopods`. A mob that bites also needs a line in `sql/fishing_mob.sql`.

### Put things at random places

`places` has every place something can be at:

```yaml
    places:
      mines:
        - [-100.500, -16.000, -180.250]
        - [-60.000, -16.000, -140.750]
```

`self:scatter(instance, 'Qiqirn_Mine', 'mines')` in `onCreated` puts each of them at another one, and takes away those left over. `instance:getPlaces(name)` returns the list, for anything else. A patrol is a list of places in order.

### Have someone walk with the players

These are for `onTick`. `self:walkAfter(walker, player, distance)` lets a mob or an NPC follow a player. `self:march(instance, mobIds, at, seesFrom)` sends enemies to a place, and they fight whoever they meet. An NPC needs `initNpcAi()` in `onCreated` first.

### Go from wave to wave, or floor to floor

The script lists them in `steps`, in order. Each one brings up the group with its name, and takes the last one's away.

```lua
content.steps =
{
    { name = 'wave_1' },
    { name = 'wave_2', addedTime = utils.minutes(30) },
    { name = 'wave_3', addedTime = utils.minutes(30) },
}
```

| Field | What it does |
|---|---|
| `name` | The group that comes up. Exits and hooks use it too |
| `groups` | The groups that come up instead, when it is not the one with the step's name |
| `count` | How many have to fall. Without it, all of them |
| `warp` | The warp in the YAML that everyone is moved to |
| `opens` | A door that opens when it begins, or a list of them |
| `keep` | What the steps before brought up stays, and has to fall too |
| `timeLimit` | Seconds until the next step begins, whatever is still up |
| `delay` | Seconds between the end of the step before and this one |
| `addedTime` | Seconds it adds |
| `exits` | Where players can go next, by what they pick |
| `stage`, `progress` | What `instance:getStage()` and `instance:getProgress()` return, for mobs and doors that ask |

Without `exits`, the next step begins as soon as the step is done. After the last one the run is won.

With `exits`, the run waits for the players. The script calls `self:takeExit(instance, key)`, and the step for that key begins. A list of names means one of them at random. When nothing is left to go to, `exits` is empty and the script calls `instance:complete()`.

A step can have more fields, for the script's own hooks. Zhayolm Remnants has the doors that open with a floor in it.

When such a field names a warp, list it in `warpFields` of the class or the script, such as `InstanceOmen.warpFields = { 'arrival', 'light' }`. The server then checks it when it starts.

Mobs that do not count go in the instance's own `mobs`.

### Do more when a step begins or ends

- `pickSteps(instance, steps)` gets the steps of the script and returns those of this run. Use it when they depend on what the leader picked, or on luck.
- `onStep(instance, step)` runs when a step begins, for doors, NPCs and anything else.
- `onStepDone(instance, step)` runs when it is done.
- `self:stopSteps(instance)` takes everything down and ends the steps, while the run itself goes on.

A step is done when its mobs are down. For any other goal, set one in `onStep`. It is a function that is asked every second:

```lua
    self:setGoal(instance, function()
        return instance:getLocalVar('opened') >= 3
    end)
```

`self:areDown(mobIds, count)` makes such a function for certain mobs, and `self:getStepMobs(instance)` has the ids of the step's mobs.

### Win or lose for another reason

Call `instance:complete()` or `instance:fail()` from any hook. `onTick(instance, elapsed)` runs once for every second, so `elapsed == 90` and `elapsed % 30 == 0` never miss. `onProgress(instance, progress)` runs after a mob or NPC script calls `instance:setProgress()`.

The server fails a run by itself when the time is up, or three minutes after everyone fell.

### Pass what was picked to the run

`prepare(player, entry)` runs before the run is created. What it puts in `entry.settings` is in `instance:getSettings()` later. Returning false refuses the leader. Settings hold numbers only.

### Move players

Places are in `warps`. A step moves everyone with `warp`. A script moves one player with `player:setPos(instance:getWarp(name))`.

When the client's own event moves the player, return `self:warpTo(player, name)` from `onEventUpdate`. Without that return, the server takes the position the client sends.

### Set the music

An instance plays the music of its zone, from `music` in `zone.yaml`. Give it a `music` block of its own when it differs from the rest of the zone. `path_of_darkness` has one.

### Send players out

- `exit` has the event that plays, and the place they land. An `exit` at the top of the file is for every instance in it, and an instance only lists what is different.
- `win` and `fail` in it are for an event, or a place, that only one of the two has: `exit: {at: [1, 2, 3], fail: {event: 1}}`.
- With `manual_release: true` a win leaves players inside, for treasure or an exit NPC. `instance:release()` sends everyone out. Otherwise they stay until the time is up. `instance:setTimeLeft(seconds)` shortens it.

### Use a second set of mobs in the same zone

Some content replaces the client's list of mobs and NPCs in a zone. Set `overlay`, and put the lists in `data/zones/<zone>/overlays/<overlay>/`. Their templates come from the zone's own `mobs.yaml`.

## Each system

Every section says what to copy, what you write, and what the class already does.

### Assault

**Copy** `troll_fugitives`, the [complete example](#a-complete-example).

**You write** the `assault` block, a group with what has to fall, and a step for it.

Any other objective needs a script that calls `instance:complete()`. Start from the one that is most like it:

| Objective | Look at |
|---|---|
| Bring something to someone | `imperial_treasure_retrieval`, `breaking_morale` |
| Mine or harvest | `orichalcum_survey`, with `self:gather()` |
| Take someone along | `searat_salvation`, `apkallu_breeding` |
| Protect someone | `egg_conservation`, `operation_black_pearl` |
| Do not get caught | `building_bridges` |
| Find something hidden | `defuse_the_threat`, `lost_and_found` |
| Use switches | `evade_and_escape` |

When the points depend on how it went, leave `points` out of the YAML and write `getPoints(instance)`. It returns what each player gets before the bonuses, which is a third of the total on the wikis.

`onTick` stops when the run is won. What goes on after that, such as the second wave of `blitzkrieg`, needs `onTrigger`, `onMobDefeated` or a timer.

**The class does** the orders, the armband, the level cap, points, promotion, the Rune of Release and the lockbox. `self:giveTempItem(player, itemId)` hands out a temporary item with its message.

All assaults of an area use `slot: 1`. The orders decide which one opens.

### Salvage

**Copy** `zhayolm_remnants`.

**You write** a group and a step for each path of each floor. `stage` and `progress` are the floor and the path, `doors` are those that open with it, and the keys of `exits` are the events of the transporters:

```lua
    {
        name     = 'fourth_south',
        stage    = 4,
        progress = 1,
        groups   = { 'fourth_floor_south' },
        doors    = ID.npc.DOOR_4_1,
        exits    = { [207] = 'fifth_south', [208] = 'fifth_north' },
    },
```

Bosses that come after a group go in `onGroupDefeated`.

**The class does** the permit, the level, imbued items and the messages. Cells and doors are in `helpers.lua` next to it.

The other three Remnants do not use steps yet.

### Nyzul Isle Investigation

There is one instance, `nyzul_isle_investigation`, so there is nothing to copy for a second one.

Its floors do not use steps. The Rune of Transfer picks the next floor, its layout and its objective at random. The class picks the floor in `onEventUpdate` and `onProgress` checks the objective. All of it is in `scripts/globals/instance/kinds/nyzul/`.

**To add an objective**, change those files, not the instance.

### Missions and quests

**Copy** `path_of_darkness`. Battles of Wings of the Goddess have a class, see below.

**You write** who may enter, and what a win changes:

```lua
function content:canJoin(player)
    return player:getCurrentMission(xi.mission.log_id.TOAU) >= xi.mission.id.toau.PATH_OF_DARKNESS
end

function content:canRegister(player)
    return player:getCurrentMission(xi.mission.log_id.TOAU) == xi.mission.id.toau.PATH_OF_DARKNESS and
        player:hasKeyItem(xi.keyItem.NYZUL_ISLE_ROUTE) and
        player:getMissionStatus(xi.mission.log_id.TOAU) == 1
end
```

`canJoin` lets others help after they finished it. `canRegister` makes sure the leader is on it. `onComplete` moves everyone's mission or quest forward. Cutscenes before and after stay in the Interaction Framework.

When a number of foes is enough, a step has it. This is all that decides Light in the Darkness:

```lua
content.steps =
{
    { name = 'quadav', count = 7 },
}
```

### Wings of the Goddess

**Copy** `into_the_beasts_maw` for a mission, `blood_of_heroes` for a quest.

**You write** which one it is, how far players are before and after, and the steps:

```lua
content.quest         = xi.quest.id.crystalWar.BLOOD_OF_HEROES
content.var           = 'Prog'
content.before        = 3
content.after         = 4
content.isKeyTomorrow = true
content.mustLive      = { 'Excenmille' }
content.alliesWait    = 150
```

The YAML has the key item of the leader:

```yaml
    needs: {key_item: vial_of_military_prism_powder, leader_only: true}
```

**The class does** who may enter, takes the key item, moves the story on after a win, and loses the run with those who must live. The script of the mission or quest does not handle event 10000.

For more than a fight, look at `prelude_to_a_storm` (rooms, and someone to report to), `dungeons_and_dancers` (a maze), `fire_in_the_hole` (someone to walk with) and `sins_of_the_mothers` (people who follow).

### The Voracious Resurgence

**Copy** `moglesse_oblige` for a plain fight. `niis_last_stand` has its own overlay, on the same entrance as Omen, and only the slot tells the two apart. `voracious_beast_chaos` is a fight with phases and people who join one after the other.

**You write** the steps. The missions do not exist yet, so for now `min_level: 99` decides who may enter. Without any condition, an instance stays closed.

### Doomvoid

**Copy** `doomvoid` in `data/zones/everbloom_hollow/instances.yaml`. It has no entrance, so `exit` needs a zone.

**You write** the arena, and the zone in the list of `scripts/globals/sandworm.lua`. The Sandworm starts the run:

```lua
    xi.instance.createFor(player, doomvoid[zoneId].arena, 'doomvoid', function(instance)
```

Use the same call for anything else that starts without an entrance.

**The class does** the choice between the area's NM and the Lambton Worm.

### High-Tier Mission Battlefields

This is only for those entered from a Veridical Conflux. Those in a normal battlefield zone use the [Battlefield Framework](Battlefield-Framework-Documentation).

**Copy** `maiden_of_the_dusk`.

**You write** the YAML with the phantom gem in `needs`, and the fight. The difficulty is in `instance:getSettings().difficulty`, from 1 for very difficult to 5 for very easy.

**The class does** the shard to leave with and the time for treasure after a win. It only lets very easy through until the others exist.

### Master Trials

**Copy** `wings_of_war` for one in a queue menu, `black_and_white` for one that a trade opens. Most Master Trials are in normal battlefield zones and are not instances.

```yaml
  black_and_white:
    entrance:   runic_seal
    slot:       7
    traded:     true
```

**You write** the YAML and the fight. For a trade, also the item:

```lua
function content:readTrade(player, trade)
    if npcUtil.tradeHasExactly(trade, xi.item.TREATISE_ON_MONOCHROMACY) then
        return {}
    end
end
```

The items are only taken when the whole party can go.

**The class does** the job master check.

### Ambuscade

There are two instances for each month, one for each volume of the primer. Slot 1 is expert, slot 2 normal.

**You write** the foes of the month in an overlay, such as `ambuscade_2026_12`, and a script for each of the two. The client only knows the ids of its own month. Take out last month's when you update.

**The class does** the numbers of the menu, the level for the difficulty, hallmarks, badges and the primer. `self:addBonus(instance, amount)` adds hallmarks, and `self:getDifficulty(instance)` is 1 for the hardest.

### Omen

**Copy** a step of `omen`. A new path is a few more steps, not a new instance. The paths of Kin, Gin, Kei and Fu still need their foes' places, and so do the Glassy Thinker and Ou.

**You write** a group for each floor, the warps where players and the light appear, and a step:

```lua
    {
        name      = 'kyou_path',
        stage     = 8,
        floor     = 7,
        arrival   = 'kyou_path',
        addedTime = minutes(20),
        charges   = 5,
        time      = minutes(5),
        light     = 'room_light',
        merit     = 50,
        exits     = { [1] = 'kyou' },
    },
```

`stage` is the number of the floor in the event of the light, and `floor` its number in the event that takes everyone there. The keys of `exits` are the lights in the menu. A floor with one foe has `foe` instead of `charges`: its message, and the number in it.

**The class does** the light, the objective of each floor, the charges and the cards. A new charge is a line in `charges.lua`, and a call to `count` where it happens.

### Odyssey

**Copy** `sheol_a`, with a slot and an overlay of its own.

**You write** the mobs, and a warp for each conflux and translocator. Every floor is up at once, so there are no steps.

**The class does** izzat, the camps of beastmen, chests, junctions, the vortex and the moglophone. The confluxes and translocators are in the script of Sheol A. Move them to the class when Sheol B is added.

### Dynamis - Divergence

**Copy** `divergence` for a party's own run, `divergence_shared` for the one strangers share.

**You write** a step for each wave with its boss:

```lua
    { name = 'wave_1', boss = 'Overseers_Tombstone' },
```

The statues are in the group of the wave. The mobs of a statue have `type: [scripted]`.

**The class does** the squads and the time. The shared run has `shared: 64` in the YAML and no key item.

### Sortie

There is one instance, `sortie`, and its script only creates the class. The upper half is there. The basements are not.

**To add a sector**, add it to `sectors` in the class. What players have to do for its chests is in `goals.lua`, next to it.

### Delve

**Copy** `delve_ceizak`.

**You write** a step for each part of the fracture. `opens` has the door to it, and `keep` leaves up what is left from before:

```lua
    {
        name       = 'second',
        groups     = { 'mastop', 'taxet' },
        opens      = '_pi6',
        keep       = true,
        keyItem    = xi.keyItem.SEMI_PURE_CELADON_YGGZI,
        plasm      = 750,
        trashPlasm = 50,
    },
```

**The class does** plasm, the key items, the energy that pulses every three minutes, and the end.

### Skirmish

**Copy** `skirmish_cirdas` when players clear an area, `skirmish_yorcia` when they defend one.

**You write** the map and rank as the client numbers them, the goals, the rewards, and what counts, with `self:addProgress(instance, amount)`.

**The class does** the objectives on screen and the reward for each part of them.

### Vagary

**Copy** `vagary_perfidien`. It has no class of its own.

### Incursion

There is one instance, `incursion`, and it has no end besides its time limit.

**To change a boss**, change its group in the YAML. The class picks two adherents for each, and the last boss by the level.

### Sinister Reign

There is one instance, `sinister_reign`.

**To add a foe**, add a group and a step with its name, and a line to `foes` in the class. The order there is the one of the client's menu.

**The class does** three foes in a row or a single one, and which are open to the leader.

### Meeble Burrows

**Copy** `adjunct_sauromugue`. There is one instance for each course, and a run is one of its expeditions.

**You write** a group, a warp and a step for each expedition, in order. The step names its goal, and what it takes to reach each of the three:

```lua
    {
        name   = 'expedition_1',
        warp   = 'expedition_1',
        opens  = '_3lm',
        goal   = 'VANQUISH',
        text   = 'VANQUISH_ALL',
        counts = { 10, 20, 22 },
        marks  = { 700, 1500, 2000 },
    },
```

The goals are in `goals.lua` next to the class, with the fields of each: vanquish, examine, arrive, feed, alternate, pairs, survive, points and the boss. A new kind of goal is a new entry there. What only one expedition has, such as the waves of `instructor_sauromugue`, stays in the script of the course.

The YAML has the places of the handbook and the strongboxes for each expedition. The second number of `args` is the course. Courses are in different zones, so list the entrance the same way in each zone's file.

**The class does** the registration, the pick of the expedition, the whistles, the messages, and the marks and worms for those who leave with one. The grimoire is not there yet.

### Moblin Maze Mongers

**Copy** `sanitization_gamma`.

**You write** the YAML with the voucher's number as the `slot`, `traded: true`, and the overlay of that maze. Each floor is a step. The last one is only there with the rune Trial by Numbers.

**The class does** the tabula: its voucher and its runes. A new rune is a new setting in `readTrade`.

### Legion

**Copy** `legion`.

**You write** a group for each wave of a hall. The script has a step for each, with a `delay` of a minute between them. `shared: 36` lets a second pass for the same hall join the run:

```yaml
    slot:       1
    traded:     true
    min_level:  10
    alliance:   true
    shared:     36
```

Runs are only shared when their settings are the same, so the hall is a setting. The script returns `{ hall = 1 }` from `readTrade`.

### Campaign Ops

**Copy** `brave_dawn_i`.

**You write** the YAML and the steps. The first number of `args` is the op. Whether the player has the op goes in `canJoin`. Today it only checks the level, and there is no reward.

## Testing

`!instance <zone id> <name>` takes a GM inside without the entrance. For example, `!instance 63 troll_fugitives`. Those that need to know what the leader picked only work through their entrance.

Every instance needs a test in `scripts/tests/systems`:

```lua
    it('Troll Fugitives is won by killing the trolls', function()
        local instance = enter('troll_fugitives')
        local trolls   = findAlive(instance, 'Broken_Troll_Soldier')

        killAll(instance, trolls)
        assert(instance:completed(), 'Not won')
    end)
```

Give the suite `after_each(scriptErrors.assertNoneInInstances)`, as the others have. Without it, a script error does not fail the test.

Test that the wrong players are turned away, not only that the right ones get in. Use `xi.test.world:skipTime(1)` in a loop for time to pass, as each call is one tick.

See [Testing](Testing) for how to run them.

## Startup errors

The server does not start when an instance is wrong. It names the file and what is wrong. It checks that:

- every instance has a script that returns an `Instance`, and every script of the zone has an instance in the YAML
- an assault has its `assault` block
- the entrance is listed, its NPC exists, and an entrance that several zones list is the same in all of them
- no two instances share a slot of an entrance, except assaults
- mobs and NPCs exist, and no mob is both in `mobs` and in a group
- steps have different names, only name groups, warps and exits that exist, and can end

It does not check that the zone of the entrance has the messages, or that an entry in that zone's `DefaultActions.lua` answers before the entrance does. Look there first when an entrance does nothing.
