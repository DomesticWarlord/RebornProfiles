# Panda Farmer WPF • Public main story profiles

Play through the main scenario with OrderBot from A Realm Reborn through Dawntrail 7.56. Load each file directly in OrderBot. The public profiles exclude Panda Farmer tags.

> [!IMPORTANT]
> Stay nearby while the profile runs. Duties, follow and stealth objectives, leveling and some prerequisites need your input. These revisions have been checked against the quest sources and parsed as XML. Full gameplay verification is still pending.

## Choose your expansion

Download the numbered XML for your current story quest. The unnumbered Endwalker and Dawntrail folders are historical archives with different requirements.

| Expansion | Last quest ID |
| --- | --- |
| [2.x A Realm Reborn](2.x%20A%20Realm%20Reborn/2.x%20A%20Realm%20Reborn.xml) | 65964 |
| [3.x Heavensward](3.x%20Heavensward/3.x%20Heavensward.xml) | 67895 |
| [4.x Stormblood](4.x%20Stormblood/4.x%20Stormblood.xml) | 68721 |
| [5.x Shadowbringers](5.x%20Shadowbringers/5.x%20Shadowbringers.xml) | 69602 |
| [6.x Endwalker](6.x%20Endwalker/6.x%20Endwalker.xml) | 70289 |
| [7.x Dawntrail](7.x%20Dawntrail/7.x%20Dawntrail.xml) | 71014 |

## Get started

1. Install RebornBuddy and LlamaLibrary. Choose a combat routine for your job.
2. Keep the numbered profiles separate from the archived profiles. Do not install the Angels MSQ quest behaviors for these files.
3. Restart RebornBuddy and select OrderBot. Use a combat class or job suited to your current quest. For a new character, stay on your starting class through the opening city quests.
4. Review the settings below, load the numbered XML through OrderBot and press **Start**. Load the next expansion yourself when you finish the current one.

## Editable settings

Edit the values in quotation marks near the top of the XML before loading it. Reload the file after changing a value.

| Setting | Default | Effect |
| --- | --- | --- |
| `SkipCutscenes` | `False` | Change to `True` to skip eligible scenes. Some scenes must play for the story to advance. |
| `AutoEquip` | `False` | Change to `True` to open gear coffers and equip upgrades at supported checkpoints. Quest costumes and required item interactions have their own steps. |
| `GrandCompanyChoice` | `1` | ARR only. Choose `0` for the Twin Adder, `1` for the Maelstrom or `2` for the Immortal Flames. An existing enlistment quest takes priority. |

## When the profile pauses

- **Solo or role-play battle** — Complete the battle in game and restart the same expansion file. A battle with multiple phases has one prompt at the entry step.
- **Follow, escort, stealth or puzzle** — Advance the journal objective manually, then restart. For underwater travel, swim outside the village before pressing **Continue Profile**.

- **Dungeon, trial or raid** — Complete the named duty yourself, leave the instance and restart the same XML. The profile checks your actual quest progress. This includes the ARR hard trials and Crystal Tower raids.
- **Level or equipment** — Earn the required levels or obtain the gear yourself. For an opening-city gear inspection, complete the inspection manually if prompted. Restart the profile afterward.
- **Other prerequisites** — Unlock the Gold Saucer before the Stormblood visit and complete one level 80 role quest line for Shadowbringers when prompted. Handle class and job quests, your chocobo and flight unlocks separately.
- **Inventory or dialogue** — Follow the prompt. When the dialog offers **Continue Profile**, finish the requested action first. A long cutscene can also temporarily pause progress.

If you see an unknown tag or a code compilation error, check the plugin folders and dependencies, restart RebornBuddy and reload the numbered XML. When reporting a problem, include the expansion, quest name, objective and relevant log lines. Remove personal details and product keys.

## What the subscription adds

The public files cover story travel and quest interactions. Panda Farmer's paid workflow adds configurable generation, supported solo, role-play and party duty automation including Duty Support, leveling and gear recovery, class and job quests, aether currents, optional unlocks and inventory management. Changing the public XML settings only affects the options listed above.
