# Pet Clicker Tycoon — A Roblox monetization template

A complete, Rojo-ready Roblox simulator/clicker built around the four monetization patterns proven to drive **$1M+/year** on the platform:

1. **Game Passes** — one-time purchases (2x Coins, Auto-Clicker, Lucky, VIP, +Equipped, 2x Gems)
2. **Developer Products** — *consumable*, recurring revenue (gem packs, coin packs, timed boosts, instant rebirth)
3. **Battle Pass** — 50-tier free + premium track that **resets every 35 days** → recurring purchase
4. **Daily Login Streak** — drives D1/D7 retention which is the single biggest LTV multiplier

## Why this design earns

- **Short loop**: Tap → coins → buy egg → hatch pet → equip → tap faster. ~10s loop, dopamine on every tap.
- **Gacha pull**: Eggs use weighted drop tables with **0.1% Rainbow** and **1% Golden** variants — the same pattern Pet Sim X used.
- **Forced gem economy**: Mid-tier eggs cost gems, top-tier eggs are gems-only. Players buy gem packs (consumable) → recurring revenue.
- **Prestige treadmill**: Rebirth cost grows 5× per tier. The InstantRebirth product (R$199) is bought repeatedly by whales.
- **Season FOMO**: Battle Pass premium track ends with a season-exclusive pet. Miss it → can never get it. Drives every-season repurchase.
- **Retention**: D7 daily reward is a Fox pet (an Uncommon). Players who reach D7 are 4–5× more likely to convert to a paying user.

## Quick math to a million dollars

| DAU    | ARPDAU | Annual revenue |
|--------|--------|----------------|
| 5,000  | $0.10  | ~$182k         |
| 15,000 | $0.10  | ~$547k         |
| 30,000 | $0.10  | **~$1.1M**     |
| 30,000 | $0.15  | ~$1.6M         |

Target ARPDAU is $0.05–$0.15 for this genre. The lever is **conversion** (% of DAU who buy anything in a session), not list price.

## Project layout

```
RobloxGame/
├── default.project.json              # Rojo project file
├── docs/
│   ├── SETUP.md                      # Studio + Rojo setup, Game Pass / Product creation
│   ├── MONETIZATION.md               # Strategy: pricing, progression curves, A/B targets
│   └── KPI_TRACKING.md               # What to measure, sane targets
└── src/
    ├── ReplicatedStorage/
    │   ├── Modules/                  # Config, Pets, Eggs, GamePasses, Products, BattlePass, DailyRewards, Format
    │   └── Remotes/                  # RemoteEvent/Function definitions
    ├── ServerScriptService/
    │   ├── Init.server.lua           # Wires remotes to services
    │   ├── ProcessReceipt.server.lua # Idempotent Robux receipt handler (CRITICAL)
    │   └── Services/                 # Data, Economy, Pet, Rebirth, GamePass, Product, BattlePass, DailyReward, Analytics
    └── StarterPlayer/
        └── StarterPlayerScripts/
            └── Init.client.lua       # Builds entire UI in code (Shop / Eggs / Pets / Daily / Rebirth)
```

## Run it locally

1. Install [Rojo](https://rojo.space) (`aftman` or `cargo install rojo` or VS Code extension).
2. From `RobloxGame/`: `rojo serve`
3. In Studio, install the Rojo plugin and click **Connect**.
4. Press Play. The game runs end-to-end with mock IDs (purchases will no-op until real IDs are filled in).

## Make it real

See `docs/SETUP.md` for the full path: publishing, creating Game Passes, creating Developer Products, filling in the ID fields, configuring DataStores in Game Settings, and pushing live.

## What's intentionally out of scope

- **3D world / map** — bring your own; the loop works in any environment.
- **Pet 3D models** — replace `rbxassetid://0` with your own assets.
- **Advanced anti-exploit** — basic rate limiting is included; production should add server-authoritative position checks and remote signing.
- **Trading / pet leveling / mounts** — easy to bolt on; the data schema supports them.

License: MIT. Use it, fork it, ship it.
