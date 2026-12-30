# gem_shops

EWE-Inventory-styled shop resource covering all 45 GTA V store locations from `qb-shops` (9× 24/7 Supermarkets, 5× LTD Gasoline, 5× Rob's Liquor, 3× Hardware Stores, 11× Ammu-Nation, Smoke On The Water, Sea Word, Leisure Shop, Police/EMS/Mechanic supplies, Prison Canteen, and Black Market).

## Features

- **Matches `ewe-inventory` Visual Language:** Uses the exact `Inter` font, dark slate palette (`#18181d` / `#232329`), live EWE accent colour (`exports['ewe-ui']:GetPrimaryColour()`), gradient item tiles, floating hover tooltips, and live cash checkout basket.
- **Native `ewe-inventory` Integration:**
  - Uses built-in items (`apple`, `water`, `cellphone`, `sim_card`, `laptop`, `pistol`, `rifle`, `ammo_9mm`, `ammo_rifle`, `suppressor`, `armour`, backpacks) with their stock `ewe-inventory` item images.
  - Dynamically registers all extra shop items (`sandwich`, `cola`, `lockpick`, `zip_tie`, `sticky_bomb`, `repairkit`, `bandage`, etc.) via `RegisterItem` on start and `ewe-inventory:ready`.
  - Reads and deducts physical `cash` across pockets and equipped backpack, pre-checking `CanCarryItem` and refunding automatically if space runs out mid-basket.
- **Seamless `gem_robbery` Integration:**
  - Shares the 9 vanilla 24/7 Supermarket clerks with `gem_robbery` (zero duplicate peds or duplicate map blips).
  - Hides `"Open Shop"` when a player is armed at a 24/7, during an active robbery, or during a 2–4h SQL robbery lockdown; auto-closes the UI if a robbery starts while browsing.
- **Diverse Uniformed Retail Clerks:** Uses randomized male/female freemode peds wearing colour-matched retail uniforms for convenience and liquor stores instead of `mp_m_shopkeep_01`.
- **`gem_interaction` Powered:** Low-resmon proximity ped streaming (`42m` in / `58m` out) with bone-anchored prompts and wall-occlusion LOS.

## Dependencies

- `gem_interaction` (required)
- `ewe-inventory` (required for cash & item storage)
- `ewe-core` (optional, for job checks on police/ambulance/mechanic shops)
- `ewe-ui` (optional, for accent colour & notifications)
- `gem_robbery` (optional, automatic 24/7 clerk/blip/lockdown sync)
