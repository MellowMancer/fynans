# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

**Fynans** is a Flutter personal finance tracker app for Android. It reads bank transaction SMS messages, parses them automatically, and lets users manually add/categorize transactions. Data is stored locally in an encrypted SQLite database (Drift + SQLCipher). Device-local only: no cloud sync and no `INTERNET` permission.

The code follows Clean Architecture, inner to outer: `lib/entities` (plain data) → `lib/use_cases` (pure Dart rules) → `lib/ports` (repository interfaces) → `lib/adapters` (Drift, SMS, and the cubits) → `lib/ui`. Inner layers never import outer ones. Tests swap the Drift repositories for fakes in `test/fakes/`.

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
flutter test test/ui/people_screen_test.dart

# Regenerate the Drift code (required after editing a table in app_database.dart)
dart run build_runner build
```

### Docker Dev Environment
The `Dockerfile` sets up a full Android + Flutter build environment (Flutter 3.32.7, Android SDK 34).

## Architecture

### Entry Point (`lib/main.dart`)
Opens the one encrypted database (`openEncryptedDatabase`), builds one Drift repository per port, and reads the theme, font and Developer Mode settings before the first frame. `MyApp` provides the repositories and the root cubits (`ThemeCubit`, `DeveloperModeCubit`, `FontCubit`, `PersonNamesCubit`) above `MaterialApp`, so pushed screens can read them. After the first frame, `SmsIntakeService.catchUp` reads new SMS from the inbox.

### Navigation Shell (`lib/ui/main_screen.dart`)
A `BottomNavigationBar` with 3 tabs hosted in an `IndexedStack`:
1. **Expenses** — `TransactionsListScreen` (with `AdvancedViewBloc` provided)
2. **Cards** — `CardsScreen`
3. **People** — `PeopleScreen`

Cards and People are built on their first visit. The tabs have no app bar
of their own: the main app bar names the open tab. Detail screens push on top
with a back arrow. The drawer (`AppDrawer`) holds Developer Mode and opens
**Settings** (`SettingsScreen`): appearance (light, dark or auto), the accent
colour and the font, each a cubit persisted through `SettingsRepository`. Planned: a Home tab, so the bar goes back to four tabs.

### State Management (`lib/adapters/blocs/`)
Uses `flutter_bloc`. A cubit holds one piece of screen state and is the only thing that changes it: widgets read `state` and call its methods, and it publishes a new state with `emit`. Screens create their own cubits with `BlocProvider`; the root ones are listed under Entry Point. A bloc (`AdvancedViewBloc`) does the same, but takes event objects instead of method calls. A cubit that follows one changing query (a month, a range) keeps it in a `LatestSubscription` (`lib/adapters/blocs/latest_subscription.dart`): `switchTo` cancels the old stream before it opens the new one, drops late events from the old one, and runs `onStart` (where the loading state is emitted) after the cancel. In a widget test, a fake repository's `cancel()` resumes on the real event loop, not in fake time: after a change that refetches, call `await tester.runAsync(() => Future<void>.delayed(Duration.zero))` before `pumpAndSettle`.

- **`AdvancedViewBloc`** — Drives the Expenses tab: streams the chosen range's transactions, filters them, and groups them into `HierarchyNode` trees on the client. The grouping starts empty, and an empty grouping lists the transactions flat (`FlatTransactionList`). Each snapshot also gives the charts their figures (`analyseSpending`), and the grouping drives them, in its order: the first time level (Day, Week or Month) is the bar unit (without one: by day, or by month for a range longer than a month); the first other level that is a category, or a shorter time unit (a week in a month), splits each bar; the pie splits by that category, else by the first category level, else by tag. The chart colours are a mango ramp toward the card's fill, with grey for Others and Uncategorized. Events: `DataFetched`, `PeriodChanged`, `HierarchyChanged`, `FilterChanged`. It also watches the `PayeeRepository` directory, so the People level groups a person's spellings under its name (`personNameByParty`).
- **`PersonNamesCubit`** — provided at the root; maps each stored spelling to its person's name, so `TransactionListItem` shows the name (the details keep the party text). The lookup is nullable: without the cubit, a card shows the party text. In an expanded card, the party is a link (›): it opens a sheet (`showPartySheet`, `same_as_sheet.dart`) with the party's person, **Open in People**, and **Same as another…**, which merges the party into a picked person. The link shows only when a `PayeeRepository` is provided.

### Data Layer (`lib/ports/`, `lib/adapters/data/`)
The ports are interfaces: `TransactionRepository`, `CardRepository`, `CardStatementRepository`, `DetectedCardRepository`, `PayeeRepository` and `SettingsRepository`. The Drift classes implement them over one database (`AppDatabase`, `app_database.dart`; schema version 6). `encrypted_database.dart` opens it with SQLCipher and a key kept in the Android Keystore (`KeystoreSecretKeyStore`), and refuses to run if the connection is not encrypted. Settings use SharedPreferences. Every repository exposes `watch…`/`listen…` streams, so screens update when the database changes. Each migration step is repeatable (`_addColumnOnce`, `_createTableOnce`) and runs in a transaction. Only schema version 1 was ever released, so merge unreleased steps before a release.

### SMS Pipeline (`lib/adapters/sms/`)
- **`SmsIntakeService`** — Reads new inbox SMS (`ReadSmsService`) and hands each to the ingestor.
- **`SmsParserService`** — Stateless parser. Uses the bank profiles in `profiles/banks/` to recognise senders, then extracts the amount, balance, account and card digits and the party.
- **`TransactionSmsIngestor`** — Saves a transaction SMS as a `Transaction`, or a statement SMS as a `CardStatement`. It matches the SMS to a registered card, and records an unmatched card or account as a `DetectedCard` for the Cards screen to suggest.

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

Sizes are tokens too (`app_spacing.dart`): `AppSpacing` for gaps and
insets, `AppRadius` for corners, `AppIconSize` (xs 12, sm 14, md 18, lg 22,
xl 24 for the app bar, bottom bar and add buttons, set in their themes) for
every icon, `AppSize.tab` for the tabs that hang on a card's edge, and `AppSize.formBar` for the app bar of a form screen. A size that belongs to one widget only (a chart's ring, a progress bar's width) is a named constant in that file. Do
not write a raw size in a widget; pick the nearest step. Controls (buttons, chips, the
segmented switch, text and dropdown fields) have no resting outline: they
sit on `controlFill`, a grey that `palette_contrast_test` keeps apart from
the page and the cards. An edge on a control means something: focus, a
selection or an error. `AppTypography.hero`
(44, bold) is the block-letter label over a hero card's top edge — one
per screen, for a short known word. `HeroLabel`
(`widgets/common/hero_label.dart`) draws it, with an icon, half over the top
edge of the card it wraps; the card starts its content `HeroLabel.overlap`
lower. Used on the person page (the type) and card detail (credit/debit).
The letters are outlines filled with the card's colour, so they read as
texture, and the card's own content leads (the person's name in `display`;
the card's issuer and number, then its figures). Keep it that way — the
largest solid text is what users read first.

`AppTypography` carries **metrics only** — a `const` TextStyle cannot vary by
theme, so colour comes from `context.type.h2`, which resolves against the active
`AppColors`. `AppTheme._build` is one builder called twice, so the two themes
cannot drift; `AppColors.lerp` animates the crossfade. Anything needing a colour
outside a widget (e.g. `TagHelper`) stores a *palette slot*, not a `Color`.

**Accent presets.** The accent is a choice in Settings (`AccentPreference`:
mango, the default, sky, lilac, teal, wallpaper, or custom: a hue picked
on a wheel, `showHueWheelSheet`; the cubit state is an `AccentChoice`, the
preference and the custom hue). For wallpaper, `main`
reads the wallpaper's hue at start-up (`dynamic_color`, Android 12 and
later; elsewhere the swatch is hidden and the choice falls back to mango), and
`AppAccent.fromHue` builds the shades from Material tonal steps, moving a hue
near the green or the red at least 35° away from it. The contrast test sweeps
the whole hue circle. `AppAccent` holds each preset's four
shades (base, pale tint, dark tint, deep text shade), and
`AppColors.lightFor`/`darkFor` put them into the accent tokens, so widgets
need no change. Never read `AppPalette.mango` in a widget; "mango" below means
the chosen accent. A new preset must pass `palette_contrast_test`, which runs
every rule for every preset in both themes and keeps each accent clear of the
green and the red. The launcher icon follows the accent: `AndroidManifest.xml` has one
activity-alias per accent (`.IconMango`, on at install, `.IconSky`…,
`.IconWallpaper`), and `MainActivity.kt` turns on the chosen one when the app
goes to the background (`onStop`), because a switch while the app shows can
close it. `AccentCubit` asks for it through the `AppIconSwitcher` port
(`MethodChannelAppIconSwitcher`, channel `fynans/app_icon`). The wallpaper
icon uses `@android:color/system_accent1_200`, so the launcher redraws it
from the wallpaper (Android 12+); the in-app green/red guard does not reach
it. A custom hue snaps to the nearest 15° for the icon
(`iconHueFor`, `.IconHue0` to `.IconHue345`); those icons' colours are
generated from `AppAccent.fromHue` by `test/android/hue_icons_test.dart`,
which fails if they drift: after a change to `fromHue`, run
`UPDATE_ICONS=1 flutter test test/android/hue_icons_test.dart`. **Gotcha:** `flutter run` starts the first launcher entry in the
manifest, `.IconMango`; while another accent's icon is on, that alias is off,
so `flutter run` installs the app but cannot start it. Pick Mango before a
debug run, or open the app from the launcher.

**Colour scheme: yellow and black.** `highlight` (mango) under `onFill`
(near-black) is the app's signature. A default `AppCard` is mango, and it maps
the tokens for its content to the mango's ink, so widgets inside need no colours
of their own (pass `background` to opt out). The accent is near-black with mango
text on light, and the reverse on dark. A closed transaction is a compact row
(`TransactionListItem`) in the card's form (mango for money in, outlined for
money out), with the kind in the notch: the tag's icon, tilted and cut off by
the right edge, the party and the time, and the amount in whole rupees
under them. A tap opens it into the full card. Transaction cards show the direction of
the money by form, not hue: yellow for money in, `outflowFill` with a thin mango
outline for money out (paper grey on light, near-black on dark),
an outlined `quietFill` card for money moved. The notched shape and its
bottom-right tab are one shared widget, `NotchedTabCard`
(`widgets/common/notched_tab_card.dart`), also used for the person rows (with
the closed card's 64 icon) and the Cards tab tiles (`notchAtTop`: Credit or
Debit in a top-right notch). Elsewhere, money
in is green (`MoneyTone.positive`) and money out is plain ink
(`MoneyTone.neutral`), the usual finance-app convention. Red is only for
warnings and danger (overdue, delete, a bill due), never for ordinary spending. An
`AppMetricTile` for money keeps a neutral fill and a grey label; only its figure
takes the tone, so a pair of tiles differs in one thing. A tile shows whole
rupees (`decimals: 0`); only a bill to pay (the payment-due banner) passes
`decimals: 2`. Paise otherwise show only in an open transaction card. The Expenses charts, Cards and card detail wrap their bodies in
`AppCardScope(tone: AppCardTone.ink)`: their `AppCard`s are rounded and follow
the page's theme (near-black with mango accents on dark, paper grey on light),
and so do the sheets and dialogs opened from them. Each such card has a single
mango edge on both themes and no inner frame. Inside them, money in
is green too (a credit card's Available and usage bar stay mango:
`MoneyTone.accent`, whose text is `accentText` — deep mango on light, where
plain mango is too pale to read), and money out is plain ink; only a mango `AppCard` shows money
in as ink, because green text on mango is hard to read.

`test/ui/palette_contrast_test.dart` runs every rule against **both** themes: AA
ratios for text on each surface, CIE76 ΔE where a contrast ratio cannot see a
hue difference, no pure white or black, and the reserved-colour rule — Sage
Green and Lobster Pink mean credit/debit and success/danger, so `categorical`
must stay perceptually clear of them. Run it before changing any token.

### Fonts (`assets/fonts/`)
Two fonts are bundled: **Iosevka** (monospaced) and **Sunflower**
(proportional; `assets/fonts/Sunflower-*.ttf`, subset to Latin, ~25 KB per
weight). The user picks how they are used in the drawer's **Font** row: Mono
(Iosevka everywhere), Mono + Sans (the default: Sunflower for titles, labels
and body text, Iosevka for amounts and values such as dates) — labels are in
sentence case, and only mono values (`MonoText`) are set in capitals or Sans (Sunflower everywhere).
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

### Entities (`lib/entities/`)
Plain data: `Transaction` (with `TransactionKind`: income, expense, refund, debt, transfer, repayment), `PaymentCard`, `CardStatement`, `DetectedCard`, `Payee` and `Person` (a stored payee, or one computed from the party texts; the UI calls them People, and a `PersonType` is individual, merchant or unsorted. The database keeps the older names: the `payees` table and the transactions' `party` column), `TransactionFilter`, `DateRange`, `Period` (the span the Expenses tab shows, and how it steps: a `CalendarPeriod` week, month, year or FY; a `MonthlyWindow`, days A to B of each month, which runs into the next month when A > B; or a `FixedPeriod` of picked dates, which steps by its own length), `GroupingOption`, and the computed summaries (`MonthlySummary`, `SpendingAnalytics`, `CardSummary`).

### UI (`lib/ui/`)
- `screens/` — one file per screen: the three tabs, plus add transaction, add card, card detail and person detail.
- `widgets/common/` — the shared kit (`AppCard`, `AppButton`, `AppPill`, `AppSegmented`, `NotchedTabCard`, `HeroLabel`…); import it through `common.dart`. Build new UI from these before writing a new widget. Every bottom sheet lays out with `AppSheet` (title, optional header, scrolling body, `AppSheetActions`); the theme gives it its colour and drag handle, so a `showModalBottomSheet` call sets neither. Search boxes are `AppSearchField` (trimmed text, a clear button); yes-or-no prompts are `AppPromptCard`.
- `widgets/` — feature widgets such as `TransactionListItem`, `CardTile` and the sheets. Every transaction list (Expenses, card detail, person detail) puts a `DayHeader` (Today, Yesterday, the date) before each day (`startsDay`, `withDayHeaders`) and uses `TransactionSwipeRow` with `underDayHeader`, so a row shows the time alone: a slide shows Edit, Delete and Cancel, and needs a `SlidableAutoCloseBehavior` above the list. A delete asks first, then shows a toast with Undo, which saves the row again (with a new id). Toasts are floating `SnackBar`s styled by the theme; a sideways swipe closes one early, and a toast with an action must set `persist: false` to close by itself. A person type's name comes from `personTypeLabel` (Person, Merchant, Unsorted) on every screen. The swipe row also gives a screen reader Edit and Delete as custom semantics actions, because `flutter_slidable` adds no semantics. An action that writes to the database and can fail runs through `runWithToast` (`lib/ui/utils/action_toast.dart`): a plain failure toast, never the error text, and a success toast only where the result is not visible (a merge).
- `TransactionsListScreen` — the Expenses tab: a header card (a `PeriodBar` — ‹ period ›, and the figures under it (`TransactionTotals`): the money spent, large, then a rule broken into one segment per figure, each figure under its segment in whole rupees — Inflow (green, on a green segment), Net (mango when positive, red when negative; its segment too) and Per day (over the days so far while the period runs, with the days left; over all its days once it is over) (`spendingPace`, a use case). Each has an icon, so its place, icon and colour say what it is before its label. A swipe moves the figures 1:1 with the finger, with a ghost card for the neighbouring period at its edge; the period changes on release, so the figures load while a spring settles the card from the release speed (the old card slides out with its figures), and the edge rubber-bands past today. The bar stays fixed, and a tap on the name opens `showPeriodSheet`. The state's `snapshotPeriod` lags `period` until the new figures arrive: the spent figure shows as a ghost and the old rows fade and sink with the drag (`PeriodBar.onDrag`; gone at half a card, back if the card springs back) and finish leaving on release; the screen holds the new rows back until the old ones are gone. Then the figures crossfade in, and the rows come in top to bottom (`StaggeredEntrance` with a `RowMotion`: an arrival controller and an exit controller in the screen, so an exit starts from what is on screen, even mid-arrival). Then one row with the grouping, the filter and an icons-only List / Charts switch), then the range's transactions (flat or as a grouped tree) or its charts (`SpendingCharts`).
- `CardDetailScreen` — the card's all-time figures (`CardTile`: a credit card's Available and Owed), then the same `PeriodBar` as Expenses, with the same figures for a debit card and the money spent alone for a credit card (`TransactionTotals` with `showStats: false`), for the card's own period (state in the screen; it starts on this month), then that period's transactions. The cubit already holds the card's transactions, so a period change needs no query.
- `TagHelper` (`lib/ui/utils/tag_helper.dart`) — the map of tag names to icons and colours. Add new tags here.
