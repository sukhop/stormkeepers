# Stormkeepers · Sunrise

Open the new place in Roblox Studio. In Explorer, **ReplicatedStorage → Release** reads `Stormkeepers / Sunrise / 5`. Press **Play**. Studio sessions use temporary saves.

## First five minutes

1. Finish the tutorial or use Skip. Walk through blue or gold crystals and return to the center to bank them. Collect the floating pink gems between the lanes. The first milestone gives four gems after five banked sparks. Claim it in **Menu → Progress**.
2. Press **P** or open **Menu → Pets**. Choose Pip and spend four gems. The hatch shows your exact pet bonus before and after. Each new egg of the same species adds one level up to ten. A new hatch equips that pet. Your manta stays with you.
3. Open **Gear** to improve your bag or speed. The pack and winged shoes on your avatar change with each purchase. The **Forge** sells three levels of permanent bag capacity, pickup range and bank bonuses. Higher tiers require 50 and 150 lifetime banked sparks.
4. Bank first, then open **Menu → Skyport → Travel** or use the purple arch. Five stalls serve pets, the gem forge, passes, gear and milestone rewards. The Skyport arch returns you to your island. The daylight cycle lasts 12 minutes.

## Egg progression

You always see which pet will hatch. The single hatch is available without a pass. Triple Hatch uses three times the displayed gem cost and needs three empty levels. Each level after the first adds three percentage points to the selected pet's bank bonus.

| Pet | Gem cost | Unlock | Level 1 |
|---|---:|---|---:|
| Pip | 4 | Starter | +10% |
| Mochi | 10 | Bank 25 sparks | +17% |
| Cinder | 20 | Ember Spires and 50 banked | +25% |
| Flurry | 34 | Aurora Crown and 100 banked | +35% |
| Luna | 55 | Rebirth 1 and 140 banked | +50% |
| Nova | 90 | Rebirth 4 and 250 banked | +75% |

Each island has seven personal gem pickups. They return after 42 seconds and grant one, two or three gems according to island. Banking earns an extra gem for every 12 lifetime sparks. Completing an island's trial for the first time each UTC day earns three gems. Rebirth keeps gems, pets, runes, discoveries and milestone progress. Coins, including purchased coins, standard gear and current island access reset.

## Training

Stay on an unlocked pad while connected for a coin payout every six seconds. Every tenth payout adds one gem. Stepping off, leaving Skyport or disconnecting stops training. Payouts use the pad multiplier and a base of two coins, plus two more per six rebirths.

| Free pad | Rebirths | Multiplier |
|---|---:|---:|
| Breeze | 1 | 1× |
| Cloud | 2 | 1.5× |
| Gale | 4 | 2× |
| Storm | 6 | 2.5× |
| Eclipse | 8 | 3× |
| Aurora | 10 | 4× |
| Infinite | 12+ | 4.5× and another 0.5× every two rebirths |

## Owner console

After the tutorial, press **F4** or use the crown in **Menu**. The first player in a local Studio test has console access. In a published experience owned by an individual, the creator has access automatically. For a group game, enter your numeric Roblox user ID in **ServerScriptService → OwnerUserId → Value** before publishing. Leave zero for creator-only access. A positive value grants that account access too.

- **Events** starts the manta bonus, doubles gem pickups for five minutes or ends bonus events.
- **Sky** sets dawn, noon, sunset or night and resumes the automatic cycle.
- **Players** selects an account by username and ID. Confirm gifts, rescue or removal before applying them. A removal ends that user's current session.
- **Server** sends preset meetup and trial announcements. Actions affect the current server. No training purchase grants moderation rights.

## Roblox account setup

All checkout IDs ship as zero. To sell these offers, publish privately under your Roblox account, create each offer in the same experience, set its price, then edit **ReplicatedStorage → Rules** and republish privately. Use [passes](https://create.roblox.com/docs/production/monetization/passes) for persistent benefits and [developer products](https://create.roblox.com/docs/production/monetization/developer-products) for repeatable coin packs.

| Rules field | Offer | Type |
|---|---|---|
| TripleHatchPassId | Three eggs at once | Pass |
| AdminPadPassId | Rebirth 3 and 4× training | Pass |
| HackerPadPassId | Rebirth 5 and 7× training | Pass |
| TitanPadPassId | Rebirth 9 and 12× training | Pass |
| PassId | Sunwing, 1.5× bank value | Pass |
| SatchelPassId | Cloud Bag, six extra slots | Pass |
| PocketProductId | 100 coins | Developer product |
| VaultProductId | 500 coins | Developer product |

Keep one receipt handler in Keeper. Use **Shop → Perks** to see the four new passes. No IDs, sales or purchases were created. All wheel spins remain free.

## Verification and attribution

Offline checks passed for 14,591 instances, all eight embedded scripts under Lua 5.4 with simulated Roblox services, 16 viewport sizes, personal pickups, economy, pass checks, duplicate receipts, save and rejoin, trial routes, rebirths, multiplayer events, training, hatching, admin permissions and the sky clock. The previews are Blender renders of the actual geometry with separate lighting.

Verify Studio Output, character attachments on R6 and R15, live sky and cloud rendering, mobile controls, controller focus, image permissions and low-end frame times. Run Server & Clients with a second player. Test the owner and ordinary player separately. Check saving, cancellation and receipt delivery in a private published test. The existing experience uses the StormKeepers_v1 store. Back up the live version first.

For direct Studio control, use ChatGPT desktop or Codex alongside [Studio](https://create.roblox.com/docs/studio/setup) on Windows or Mac. In Studio's Assistant settings, enable Studio as an MCP server and Quick Connect for ChatGPT (codex), then open a new chat.

This release adapts the free [UIverse kit collection](https://github.com/EvannT-acc/roblox-ui-kits) and its [credited assets](https://github.com/EvannT-acc/roblox-ui-kits/blob/main/CREDITS.md). The owner panel uses the kit's visual shell, crown, sidebar and controls. The hatch uses its reward effect. Two stalls use Creator Store geometry supplied with the egg kit. The other three stalls, six pet models and training court are original, editable Roblox parts. No third-party command engine, demo purchase scripts or remote loaders are included.
