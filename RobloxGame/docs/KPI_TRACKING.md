# KPI Tracking

The only numbers that matter, with sane targets for a pet-simulator on Roblox.

| KPI                          | What it is                                  | Healthy target           | Where to read it |
|------------------------------|---------------------------------------------|--------------------------|------------------|
| **DAU**                      | Distinct daily players                      | 10k+ within 30 days      | Creator Dashboard |
| **D1 retention**             | % who return next day                       | ≥ 35%                    | Creator Dashboard / GameAnalytics |
| **D7 retention**             | % who return a week later                   | ≥ 12%                    | Creator Dashboard |
| **Conversion (any spend)**   | % of DAU who spend ≥ 1 Robux                | 2–5%                     | `product_purchase` log |
| **ARPDAU**                   | Daily Robux ÷ DAU (× DevEx rate)            | $0.05–$0.15 (USD eq)     | Creator Dashboard |
| **ARPPU**                    | Spend per paying user / day                 | $1.50–$5.00              | derived           |
| **Avg session length**       | Minutes per session                         | ≥ 15 min                 | Creator Dashboard |
| **Sessions / DAU / day**     | Stickiness                                  | ≥ 1.6                    | Creator Dashboard |
| **Whale share**              | % revenue from top 1% of payers             | 30–50% is normal         | derived           |
| **Battle Pass conversion**   | % of DAU buying premium per season          | 2–4%                     | `product_purchase` log |
| **Daily streak D7 rate**     | % of new players claiming day 7             | 8–15%                    | `daily_streak_claim` log |

## Events emitted (in `AnalyticsService:Log`)

- `session_start` — fires on join. Fields: `rebirths`.
- `session_end`   — fires on leave. Fields: `clicks`.
- `egg_hatched`   — every hatch. Fields: `egg`, `pet`, `variant`.
- `rebirth_complete` — fields: `rebirths`.
- `daily_streak_claim` — fields: `streak`.
- `product_purchase` — fields: `productId`, `priceRobux`, `currency`.

Replace the `print` in `AnalyticsService.lua` with an `HttpService:PostAsync` to your ingest (PlayFab, GameAnalytics, your own endpoint). This is required for any serious tuning.

## Diagnostic playbook

| Symptom                              | Likely cause                                    | Action |
|--------------------------------------|-------------------------------------------------|--------|
| High D1, low D7                      | Mid-game grind too steep                        | Lower `RebirthCostMultiplier` from 5 → 4 |
| High DAU, low ARPDAU                 | Currency too generous, no spend pressure        | Raise gem cost on Mystic+ eggs |
| Low D1                               | First-session loop is unclear                   | Add a 30-second tutorial popup; cheaper first egg |
| ARPDAU OK, conversion low            | Whale-heavy. Healthy but risky.                 | Add R$49 "starter pack" to broaden payer base |
| Battle Pass premium under 1%         | Free track too generous OR premium too weak     | Add 2 more exclusive pets to premium |
| Trade chat empty                     | No trading system                               | Build one. Single biggest retention lever you can add. |

## Monthly close

Every 30 days, compute:
- **LTV (30d)** = total Robux spent by cohort joining 30 days ago, divided by cohort size, times DevEx rate.
- **CAC** = sponsor spend ÷ new players acquired.
- LTV > 3× CAC = healthy. Scale spend. LTV < CAC = stop spending, fix retention first.
