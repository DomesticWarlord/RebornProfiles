# [RebornProfiles][0]

[![Download][1]][2]
[![Discord][3]][4]
[![Donate][5]][6]


**RebornProfiles** is a collection of various OrderBot scripts for [RebornBuddy][7].

## Choose a profile

| Goal | Where to start |
| --- | --- |
| Main story | [Numbered MSQ profiles](Questing%20Profiles/MSQ/README.md). Load the expansion for your current quest. |
| Class or job quests | [Class Quests](Questing%20Profiles/Class%20Quests). Choose the job file and meet the story and role prerequisites for its capstone. |
| Role quests | [Role Quests](Questing%20Profiles/Class%20Quests/Role%20Quests). Equip the job you want to play and load the expansion. Switch jobs yourself between runs. |
| Flight | [Aether Currents](Questing%20Profiles/Aether%20Currents). Choose an expansion. Story progress controls access to zones and quests. |

These downloads run separately. The numbered story files never launch class, role or flight profiles. Complete duties, including solo and role-play battles, and any prompted follow, escort, stealth or puzzle objectives manually. Restart the same file after the quest advances. If the dialog offers **Continue Profile**, finish the requested travel or interaction first. Public XML excludes Panda Farmer behaviors.

Dedicated dungeon and farming files are separate tools. Blue Mage and relic farms can queue and repeat encounters. Use solo runs for partial farms. Check job, weapon, inventory, currency and reward settings before starting. Lisbeth and non-Lisbeth variants keep separate return paths. Do not merge their subfolders.

The unnumbered MSQ folders are historical archives. Their custom behaviors, Trust routes and older dependencies are separate from the numbered downloads. Year-specific events require an active event and matching quests. Files marked Test, Copy or These Are Not For You are experiments or historical variants.

## Installation

### Prerequisites

- [RebornBuddy][7] with active license (paid)
- [Lisbeth][9] only for profiles that use Lisbeth travel, crafting or orders (paid)
- [LlamaLibrary][10] (free)
- LlamaUtilities for leve pickups, leve turn-ins and LL quest actions
- Better combat routine, such as [Magitek][11] (free)

### Automatic Setup (recommended)

1. `updateBuddy` now comes pre-installed with RebornBuddy.
2. Once you have the bot up and running, select the `Plugins` tab across the top and find `updateBuddy` on the list of Plugins. Select it, and then hit the `Settings` button on the right side panel.
3. On the `Repos` tab across the top. Make sure the prerequisites and `RebornProfiles` are selected and `updateBuddy` will download/install/ and update those repos for you.

### Manual Setup

If you prefer manual setup instead of automatic,

1. Download the [latest version][2].
2. On the `.zip` file, right click > `Properties` > `Unblock` > `Apply`.
3. Unzip all contents into `RebornBuddy\Profiles\` so it looks like this:

```
RebornBuddy
└── Profiles
    └── RebornProfiles
        ├── README.md
        └── ...
```

4. Start RebornBuddy as normal.

## Usage

To load an OrderBot script:

1. Start RebornBuddy and set the BotBase dropdown to `Order Bot`.
2. Click `Load Profile` and navigate to `RebornBuddy\Profiles\RebornProfiles\`.
3. Select the desired `.xml` script from the appropriate subfolder.
4. Back in RebornBuddy, click `Start`.
5. Watch for notifications in the client and logs -- some profiles require intervention!

## Maintaining these files

Run the [profile checks](tools/Test-Profiles.ps1) in PowerShell 7 from a checkout before publishing.

```powershell
pwsh -File ./tools/Test-Profiles.ps1
```

The checks read the working tree and write CSV reports under the temporary RebornProfiles-validation folder. The standalone quest and current lists catch omissions during regeneration. Refresh FarmerTags.txt from the MSQ exporter when Farmer registrations change. The updater tracks DomesticWarlord/RebornProfiles on main so a fresh install uses the same branch as the download.

Preserve journal guards when converting plugin actions. A manual objective must not queue a duty, leave a party, run a battle hook or claim completion. The observed duty director can disappear during loading. Check it before the duty-end condition because the library can report a missing director as finished. Field-zone exits are travel, and solo partial farms may leave before a full clear. Keep shared variants in sync while preserving their return paths.

OrderBot can load a file while ignoring attributes. Review the host log for each profile after regeneration. Quest and object checks belong on an enclosing If when an action does not support Condition. MoveTo and FlyTo operate in the current territory, so keep the preceding zone travel. LisbethTravel uses SkipLanding instead of Land. LLUseSpell uses UseDistance and continues until its quest step or condition changes. WaitTimer expects seconds. Do not turn obsolete dialog hints into numeric menu clicks.

Validation checks XML, local references, named code, grind areas, tag exclusions and C# syntax. Exit and API findings require review. A clean static check does not prove the route works in game.

## Troubleshooting

For live volunteer support, join the [Project BR Discord][4] channel `#support`.

When asking for help, always include:

- which script you loaded,
- what you tried to do,
- what went wrong,
- relevant logs from the `RebornBuddy\Logs\` folder.

No need to ask if anyone's around or for permission to ask -- just go for it!

## Want more?

If you're interested in more of my work, check out [LlamaMagic](https://llamamagic.net/plugins/pandafarmer/). There you can find all of my more advanced plugins that give you an easy to use interface for my various OrderBot profiles. Including one click MSQ support. Duty Leveling for your various jobs. As well as farming nearly every Duty Support dungeon in the game. Check it out!

<!-- ## Looking to Donate? ❤️

[![Donate via Ko-Fi](https://i.imgur.com/bXUIjNA.png)][6] -->

[0]: https://github.com/DomesticWarlord/RebornProfiles "RebornProfiles on GitHub"
[1]: https://img.shields.io/badge/-Download-brightgreen
[2]: https://github.com/DomesticWarlord/RebornProfiles/archive/refs/heads/main.zip "Download"
[3]: https://img.shields.io/badge/Discord-7389D8?logo=discord&logoColor=ffffff&labelColor=6A7EC2
[4]: https://discord.gg/CucSWEhJSZ "Discord"
[5]: https://shields.io/badge/-Buy%20me%20a%20coffee-FF5E5B?logo=kofi&logoColor=ffffff&labelColor=FF5E5B
[6]: https://ko-fi.com/domesticwarlord86 "Donate via Ko-Fi"
[7]: https://www.rebornbuddy.com/ "RebornBuddy"
[8]: https://github.com/LlamaMagic/ExBuddy "ExBuddy"
[9]: https://www.siune.io/ "Lisbeth"
[10]: https://github.com/nt153133/__LlamaLibrary "LlamaLibrary"
[11]: https://discord.gg/rDsFbKr "Magitek Discord"
[12]: https://github.com/Zimgineering/repoBuddy "RepoBuddy"
