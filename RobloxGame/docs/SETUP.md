# Setup Guide

## 1. Install tooling

- **Roblox Studio** (latest)
- **Rojo** — `https://rojo.space/docs/installation/`
- (optional) **VS Code** with the Rojo and Luau extensions

## 2. Sync into Studio

```bash
cd RobloxGame
rojo serve
```

In Studio: install the Rojo plugin → **Connect**. The project structure appears.

## 3. Publish the place

1. **File → Publish to Roblox As...** → create a new place.
2. **Game Settings → Security**:
   - Enable **API Services** (DataStore won't work without it).
   - Enable **Allow Third Party Sales**.

## 4. Create Game Passes

For each entry in `src/ReplicatedStorage/Modules/GamePassData.lua`:

1. **Creator Dashboard → Your Game → Monetization → Passes → Create**
2. Set name, icon, price (match `priceRobux`).
3. Copy the **Pass ID** into `GamePassData.lua` (`id = ...`).

Repeat for: `2xCoins`, `2xGems`, `AutoClicker`, `Lucky`, `MoreEquipped`, `VIP`.

## 5. Create Developer Products

For each entry in `src/ReplicatedStorage/Modules/ProductData.lua`:

1. **Creator Dashboard → Monetization → Developer Products → Create**
2. Set name, price (Robux).
3. Copy the **Product ID** into `ProductData.lua` (`id = ...`).

Most important products to test first:
- `Gems_Medium` (R$499)
- `Gems_Large`  (R$999) — mark as POPULAR
- `Boost_2xCoins_15m` (R$49) — impulse buy
- `BattlePassPremium`  (R$799) — recurring per season

## 6. Verify ProcessReceipt

`ProcessReceipt.server.lua` MUST be the **only** script in the place that sets `MarketplaceService.ProcessReceipt`. Setting it in two scripts breaks Robux processing for all players in that server.

Test with a small product (R$49) on a published place:
1. Buy in-game.
2. Check Output for `[ANALYTICS] product_purchase ...`.
3. Confirm gems/boost actually granted on the player's data.
4. Rejoin the game — purchase should NOT re-grant (idempotency check).

## 7. Tune

After 24–48 hours of live data, open `src/ReplicatedStorage/Modules/Config.lua` and adjust:

- `RebirthCostMultiplier` — too high kills retention, too low kills product sales. 4–6 is the sweet spot.
- `OfflineEarningRate` — more = more comeback joy, but devalues paid boosts. 0.3–0.6 typical.
- `AutoClickerInterval` — lower = AutoClicker more valuable. Don't go below 0.25 (server load).

## 8. Add real assets

Replace every `rbxassetid://0` in `PetData.lua`, `GamePassData.lua`, `ProductData.lua` with real Roblox asset IDs (your own pet models, icons).

## 9. Don't ship without

- [ ] Real DataStore name in `Config.DataStoreName` (already set; bump on schema change)
- [ ] All Game Pass and Product IDs filled in
- [ ] At least one Roblox group attached for badges and DevEx routing
- [ ] An icon (512×512) and 4–8 thumbnails (1920×1080)
- [ ] Search-friendly title (e.g., "🥚 Pet Clicker Tycoon: Hatch Pets!")
- [ ] Sponsor budget ready ($50–$200/day for first week to seed DAU)
