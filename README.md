# Brazier Spots

A small addon for World of Warcraft: Forever that shows where the **Brazier of Invocation** works.

- **Tooltip:** the brazier's tooltip lists every spot and the boss it summons. The dungeon you are in is green.
- **On entering a dungeon:** if you own the brazier, a banner and a chat line name the room and the boss. They also tell you when the brazier is still in your bank.

You get the message once per run: it stays quiet after a `/reload`, and when you come back within 15 minutes, unless you reset the dungeon.

The list in the tooltip:

![Tooltip list with the five dungeons, rooms and bosses](images/tooltip.png)

The banner:

![Banner: Scholomance: Ras Frostwhisper's room summons Kormok](images/banner.png)

## Spots

| Dungeon | Room | Boss |
| --- | --- | --- |
| Lower Blackrock Spire | War Master Voone's room | Mor Grayhoof |
| Upper Blackrock Spire | The Beast's room | Lord Valthalak |
| Dire Maul East | Alzzin the Wildshaper's room | Isalien |
| Stratholme (Living) | Balnazzar's room | Jarien and Sothos |
| Scholomance | Ras Frostwhisper's room | Kormok |

Lower and Upper Blackrock Spire are the same instance to the game, so the message there names both spots.

## Install

1. Download this repository (**Code > Download ZIP**) and unpack it.
2. Name the folder `BrazierSpots` and put it into `World of Warcraft/_forever_/Interface/AddOns/`.
3. Restart the game, or type `/reload`.

## Commands

| Command | What it does |
| --- | --- |
| `/brazier` | In one of these dungeons: shows its message again. Anywhere else: lists all spots in chat. |
| `/brazier test` | Shows the Scholomance message as an example. |

`/brazier` outside these dungeons:

![Chat list of all five spots](images/chat.png)

The addon has no settings and saves nothing. Its text is English only.

## License

[MIT](LICENSE)
