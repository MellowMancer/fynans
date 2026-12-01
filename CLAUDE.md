# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

**Fynans** is a Flutter personal finance tracker app for Android. It reads bank transaction SMS messages, parses them automatically, and lets users manually add/categorize transactions. Data is stored locally with Hive. Device-local only (no cloud auth).

## Common Commands

```bash
# Install dependencies
flutter pub get

# Run on connected Android device
flutter run -d android

# Run with a specific device/emulator
flutter run

# Lint
flutter analyze

# Run tests
flutter test

# Run a single test file
flutter test test/widget_test.dart

# Regenerate Hive adapters (required after editing any @HiveType model)
dart run build_runner build --delete-conflicting-outputs
```

### Docker Dev Environment
The `Dockerfile` sets up a full Android + Flutter build environment (Flutter 3.32.7, Android SDK 34).

## Architecture

### Entry Point (`lib/main.dart`)
Initializes Hive and registers the `Transaction` adapter, opens the `'transactions'` box, and launches directly to `MainScreen`. No authentication — device-local storage only.

### Navigation Shell (`lib/main_screen.dart`)
A `BottomNavigationBar` with 2 tabs hosted in an `IndexedStack`:
1. **Expenses** — `TransactionsListScreen` (with `TransactionCubit` + `AdvancedViewBloc` provided)
2. **Analytics** — `AnalyticsScreen`

The drawer (`AppDrawer`) opens **Cards** (`CardsScreen`) and **Recipients**
(`RecipientsScreen`) as pages of their own, and holds the appearance, font and
Developer Mode settings.

### State Management (`lib/blocs/`)
Uses `flutter_bloc`:
- **`TransactionCubit`** — Fetches transactions for the selected month using `HiveService.listenToTransactionsForMonth()` (stream-based, reacts to Hive box changes). Emits `MonthlySummary`.
- **`AdvancedViewBloc`** — Handles filtering, hierarchical grouping of transactions into `HierarchyNode` trees. Grouping is done client-side after fetching. Events: `DataFetched`, `MonthChanged`, `HierarchyChanged`, `GroupFilterChanged`, `TagFilterChanged`, `PartyFilterChanged`. It also watches the `PayeeRepository` directory, so the Party level groups a recipient's spellings under its name (`recipientNameByParty`).
- **`RecipientNamesCubit`** — provided at the root; maps each stored spelling to its recipient's name, so `TransactionListItem` shows the name (the details keep the party text). The lookup is nullable: without the cubit, a card shows the party text. An expanded card with a party has a **Same as…** button (`same_as_sheet.dart`) that merges its recipient into a picked one; it shows only when a `PayeeRepository` is provided.

### Data Layer (`lib/services/hive_service.dart`)
`HiveService` is the sole data access layer over the Hive `'transactions'` box. All filtering (by month, group, tag, party) happens in Dart since Hive has no query engine. Key methods: `saveTransaction`, `deleteTransaction`, `listenToTransactionsForMonth` (stream), `fetchTransactionsForMonth` (future), `getAdvancedViews`, `getAnalyticsForMonth`.

### SMS Pipeline (`lib/services/`)
- **`ReadSmsService`** — Requests SMS permission, fetches the last 200 inbox messages, filters by `last_read_timestamp` stored in `SharedPreferences`.
- **`SmsParserService`** — Stateless parser. Checks sender against a whitelist of Indian bank sender IDs (ICICI, HDFC, SBI, etc.), applies inclusion/exclusion keyword rules, then extracts `amount`, `balance`, `accountNumber`, and `merchant` via regex. Returns a `ParsedTransactionDetails`.
- **`ParsedTransaction`** — Data class with `TransactionType` enum (debit, credit, declined, unknown).

### Theme (`lib/ui/theme/`)
Two tiers, and the split is what makes light/dark work:

1. **`AppPalette`** — the raw swatches, labelled by role (`primary`, `secondary`,
   `accent`, `background`, `background2`, `positive`, `negative`, plus derived
   ramps). Theme-independent and `const`. Widgets never read it directly.
2. **`AppColors`** — a `ThemeExtension` of *semantic* tokens (`canvas`, `ink`,
   `danger`…) with `light` and `dark` mappings. Widgets read `context.colors.x`.

Field names describe a **role, never an appearance** — `ink` is "the strongest
text colour", Gunmetal on light and Seashell on dark. There is deliberately no
`onDark` (on a dark theme that text is itself dark); it is `onAccent`.

`AppTypography` carries **metrics only** — a `const` TextStyle cannot vary by
theme, so colour comes from `context.type.h2`, which resolves against the active
`AppColors`. `AppTheme._build` is one builder called twice, so the two themes
cannot drift; `AppColors.lerp` animates the crossfade. Anything needing a colour
outside a widget (e.g. `TagHelper`) stores a *palette slot*, not a `Color`.

**Colour scheme: yellow and black.** `highlight` (mango) under `onFill`
(near-black) is the app's signature. A default `AppCard` is mango, and it maps
the tokens for its content to the mango's ink, so widgets inside need no colours
of their own (pass `background` to opt out). The accent is near-black with mango
text on light, and the reverse on dark. Transaction cards show the direction of
the money by form, not hue: yellow for money in, `outflowFill` with a thin mango
outline for money out (paper grey on light, near-black on dark),
an outlined `quietFill` card for money moved. Green and red stay reserved for
success and danger. Analytics, Cards and card detail wrap their bodies in
`AppCardScope(tone: AppCardTone.ink)`: their `AppCard`s are rounded and follow
the page's theme (near-black with mango accents on dark, paper grey on light),
and so do the sheets and dialogs opened from them. Inside them, money in is
mango (a pale mango tile on light) and money out is plain ink.

`test/ui/palette_contrast_test.dart` runs every rule against **both** themes: AA
ratios for text on each surface, CIE76 ΔE where a contrast ratio cannot see a
hue difference, no pure white or black, and the reserved-colour rule — Sage
Green and Lobster Pink mean credit/debit and success/danger, so `categorical`
must stay perceptually clear of them. Run it before changing any token.

### Fonts (`assets/fonts/`)
Two fonts are bundled: **Iosevka** (monospaced) and **Sunflower**
(proportional; `assets/fonts/Sunflower-*.ttf`, subset to Latin, ~25 KB per
weight). The user picks how they are used in the drawer's **Font** row: Mono
(Iosevka everywhere), Mono + Sans (the default: Sunflower for titles and body
text, Iosevka for amounts, dates and labels) or Sans (Sunflower everywhere).
The choice (`FontPreference`, stored through `SettingsRepository`) becomes an
`AppFonts` theme extension; `AppTypography` styles carry metrics only, and
`context.type` applies the sans or mono family per style. Every style falls back
to Iosevka (`AppTypography.symbols`) for the symbols Sunflower lacks
(₹, •, −, ↔, ·). The bundled Iosevka `.ttf`s are
not upstream releases: upstream ships `.ttc` collections (which Flutter cannot
load) at ~10 MB per weight. Each face was extracted from
`/usr/share/fonts/TTF/Iosevka-<Weight>.ttc` (face index 0 — the upright,
non-extended `Iosevka`) and subsetted to the codepoints the app can render,
giving ~420 KB per weight. To add a weight, repeat that extract-then-subset step
rather than dropping in a stock file. `test/ui/font_assets_test.dart` guards the
result: it fails if a declared asset goes missing or stops parsing as Iosevka.

### Models (`lib/models/`)
- **`Transaction`** (`@HiveType(typeId: 0)`) — Core model. Fields: `amount`, `date`, `tags` (List), `group` (List, comma-separated on input), `party`, `isCredit`, `note`. **Do not change `typeId` without a migration.**
- `transaction.g.dart` — Code-generated Hive adapter. Regenerate with `build_runner` after any `@HiveField` changes.
- **`GroupingOption`** (enum) — `group`, `tag`, `party`, `month`. Each value implements `getValues(Transaction)` for hierarchical grouping logic.
- `MonthlySummary`, `MonthlyAnalytics`, `AdvancedViewSummary` — Computed aggregates.

### UI (`lib/screens/`, `lib/widgets/`)
- `TransactionsListScreen` — Swipeable `PageView` of months (5-year range), toggles between **Simple** (flat list) and **Advanced** (hierarchical tree) view modes.
- `AddTransactionScreen` — Form with autocomplete for group and party fields sourced from existing Hive data.
- `AnalyticsScreen` — Bar chart (daily spending) + pie chart (spending by tag) using `fl_chart`.
- `TagHelper` (`lib/utils/tag_helper.dart`) — Centralized map of predefined tag names → icons/colors. Add new tags here.

