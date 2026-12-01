# Master 32-Color Palette — *Crypt of the Forgotten*

**Milestone:** M3 — Visual Development & Quality Control  
**Owner:** Pixel Art Director  
**Machine-Readable Source of Truth:** `design/art/art_spec.json` (`"palette"` array, 32 unique `#RRGGBB` colors)

---

## Owner Summary

Restricting the entire game to **32 hand-tuned colors** is one of the best ways to guarantee visual unity. Instead of every artist guessing slightly different grays or golds—which makes a dungeon look patchy and amateurish—every floor tile, enemy, torch, potion, and menu button draws from the exact same 32-color paintbox. Dark tones lean slightly violet-blue so shadows feel atmospheric rather than flat pure black (`#000000`), while warm lantern golds, crimson hearts, emerald poison, and violet magic pop sharply whenever gameplay demands attention.

---

## 1. Master Palette Table (All 32 Locked Colors)

| # | Hex | Swatch Name | Ramp / Group | Primary Visual Role |
| :---: | :---: | :--- | :--- | :--- |
| **01** | `#120E18` | **Obsidian Ink** | Stone & Shadow (1/7) | Master `1 px` sprite outline, deepest pit/void black, doorway interior shadow |
| **02** | `#1E1A2B` | **Abyssal Slate** | Stone & Shadow (2/7) | UI panel backing, deep Floor 1 shadow, wall recess, dark armor crevice |
| **03** | `#2F2B3F` | **Crypt Basalt** | Stone & Shadow (3/7) | Floor 1 base stone tile, mortar lines, gargoyle shadow |
| **04** | `#4A465C` | **Weathered Ash-Stone** | Stone & Shadow (4/7) | Floor 1 primary wall front face, floor tile midtone |
| **05** | `#6D6A7D` | **Chiseled Granite** | Stone & Shadow (5/7) | Floor 1 wall top cap, gargoyle stone body, push-block midtone |
| **06** | `#9694A3` | **Pale Limestone** | Stone & Shadow (6/7) | Stone bevel highlight, skeleton bone shadow, silver key shadow |
| **07** | `#C5C2C8` | **Crypt Chalk** | Stone & Shadow (7/7) | Crisp stone edge glint, skeleton bone midtone, Floor 1 stairs rim |
| **08** | `#162C36` | **Deep Cistern** | Flooded Teal (1/5) | Floor 2 deep water trench, damp shadow, slime dark outline fill |
| **09** | `#234B54` | **Mossy Slate** | Flooded Teal (2/5) | Floor 2 algae-stained stone wall & wet floor base |
| **10** | `#357376` | **Flooded Verdigris** | Flooded Teal (3/5) | Shallow cistern water body, tarnished bronze patina, Floor 2 trim |
| **11** | `#56A39B` | **Reliquary Teal** | Flooded Teal (4/5) | Water ripple highlight, mana crystal midtone, heal shrine water |
| **12** | `#93DCD0` | **Aqua Glint** | Flooded Teal (5/5) | Bright water sparkle, `UI_HUD_MANA` & `CON_MANA_FLASK` core highlight |
| **13** | `#5C4E4A` | **Aged Umber-Bone** | Marble & Bone (1/4) | Warm bone shadow, leather trim shadow, Floor 3 marble mortar |
| **14** | `#8F7C6F` | **Warm Travertine** | Marble & Bone (2/4) | Floor 3 marble shadow, aged parchment, light wood midtone |
| **15** | `#C9B79C` | **Sanctum Ivory** | Marble & Bone (3/4) | Floor 3 primary marble floor, skeleton skull highlight, warm UI border |
| **16** | `#F2E8D5` | **Pure Parchment** | Marble & Bone (4/4) | Brightest neutral highlight, `UI_FONT_BITMAP` text, eye glints, slash edge |
| **17** | `#42241B` | **Charred Oak** | Brass, Wood & Flame (1/6) | Dark timber shadow, hero boots/belt, crate recess |
| **18** | `#6E3E26` | **Crypt Timber** | Brass, Wood & Flame (2/6) | `DOR_WOOD_OPEN`, `PRP_CRATE`, `ARM_LEATHER_MAIL` midtone |
| **19** | `#A3632C` | **Burnished Bronze** | Brass, Wood & Flame (3/6) | Lantern housing, wood highlight, brass shadow, bronze lock trim |
| **20** | `#D9932B` | **Royal Gold** | Brass, Wood & Flame (4/6) | `KEY_BOSS_CROWN`, `CON_GOLD_COIN`, ornate chest trim, Malakor armor trim |
| **21** | `#F5C742` | **Lantern Amber** | Brass, Wood & Flame (5/6) | Torch/brazier flame, gold highlight, stamina bar, `VFX_TORCH_FLAME` |
| **22** | `#FFF08A` | **Sun-Spark Core** | Brass, Wood & Flame (6/6) | Hottest flame core, parry/telegraph flash, `VFX_HIT_SPARK` center |
| **23** | `#4B5B6E` | **Tempered Iron** | Iron & Steel (1/3) | `DOR_IRON_LOCKED` iron bars, `ENM_WARDEN_KNIGHT` shadow armor |
| **24** | `#7B92A8` | **Forged Steel** | Iron & Steel (2/3) | Sword blades, `SHD_IRON_BUCKLER`, `ARM_WARDEN_PLATE`, silver key |
| **25** | `#BDD3E0` | **Moon-Steel Edge** | Iron & Steel (3/3) | Razor blade gleam, `DOR_SILVER_LOCKED` shine, `CON_ANCIENT_SHARD` glint |
| **26** | `#5E1724` | **Dried Claret** | Crimson & Heart (1/3) | Dark crimson cloak shadow, Floor 3 royal carpet, dried blood |
| **27** | `#A62436` | **Relic Crimson** | Crimson & Heart (2/3) | `PLR_HERO` tunic/scarf, `UI_HUD_HEART` base, `CON_HEAL_VIAL` |
| **28** | `#EB4B56` | **Heart Ruby** | Crimson & Heart (3/3) | Full heart specular glint, gargoyle/boss telegraph eye, ember glow |
| **29** | `#5A2E7A` | **Spectral Violet** | Necrotic Violet (1/2) | `ENM_WRAITH` cloak midtone, `VFX_DARK_BOLT` outer aura, seal glow |
| **30** | `#A85EE0` | **Arcane Amethyst** | Necrotic Violet (2/2) | Wraith eye/spell core, `VFX_DARK_BOLT` center, `DOR_SEAL_GATE` runes |
| **31** | `#2D8A46` | **Venom Moss** | Emerald & Acid (1/2) | `ENM_SLIME_OOZE` body, `CON_ANTIDOTE_HERB` leaves, crypt moss |
| **32** | `#6BE063` | **Alchemical Lime** | Emerald & Acid (2/2) | Slime acid bubble highlight, `TRP_POISON_VENT` mist, `VFX_HEAL_GLOW` |

---

## 2. Hue-Shifting & Shared-Dark Design Rules

To make 32 colors perform like 50+, every ramp shares cool or warm bridge tones:
- **Shadow Bridging**:
  - **Crypt Stone & Steel**: `#120E18` -> `#1E1A2B` -> `#4B5B6E` -> `#7B92A8` -> `#BDD3E0`
  - **Necrotic Violet**: `#120E18` -> `#1E1A2B` -> `#5A2E7A` -> `#A85EE0` -> `#F2E8D5`
  - **Crimson Cloth/Hearts**: `#120E18` -> `#5E1724` -> `#A62436` -> `#EB4B56` -> `#FFF08A` (tiny 1–2 px specular sparkle)
  - **Emerald Slime/Poison**: `#162C36` -> `#234B54` -> `#2D8A46` -> `#6BE063` -> `#FFF08A`
  - **Bone & Skull**: `#120E18` -> `#5C4E4A` -> `#9694A3` -> `#C9B79C` -> `#F2E8D5`
- **Contrast Separation Guarantee**:
  - **Floors** stay inside `#162C36`, `#1E1A2B`, `#234B54`, `#2F2B3F`, `#4A465C`, `#5C4E4A`, `#8F7C6F`, `#C9B79C` (Floor 3 carpets use `#5E1724`).
  - **Playable Entities & Hazards** reserve the brightest saturations (`#F5C742`, `#FFF08A`, `#EB4B56`, `#6BE063`, `#A85EE0`, `#93DCD0`, `#BDD3E0`) so combat cues never blend into floor stone.

---

## 3. Compliance Verification Rule

`tools/validate_assets.py` reads the `"palette"` list in `design/art/art_spec.json` and checks **every non-transparent pixel** of every production PNG in `assets/` (excluding `assets/concepts/`). Any pixel RGB outside these exact 32 hex values causes an immediate `[FAIL]` error.
