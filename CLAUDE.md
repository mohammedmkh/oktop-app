# CLAUDE.md — Engineering Constitution for `Oktop-app`

Flutter app. Read this fully before adding or changing anything. The goal: every new feature
looks like it was written by the same person as the existing ones.

**Reference feature: `lib/features/capture/`** (device-side flow: data sources, repository, use cases, Cubit,
pure tested logic). When in doubt, open it and copy its shape. The offline-first pattern in "Offline-first
features" below is how most other features work; the first one built that way (auth, task 3.1) becomes the
reference for it.

## Prime directive: use what exists, don't invent

The owner's method is fixed. The app is being rebuilt from scratch on top of `lib/core/` and the
patterns in `features/auth` — **the current screens/content don't matter, the foundation does.**

1. **Reuse `core/` first.** Before writing anything, look in `core/` (`ApiConsumer`, `CacheHelper`,
   `NetworkInfo`, `Failure`/exceptions, `params.dart`, `AppColors`/`AppStrings`/`CustomTextStyles`/
   `Assets`, `customNavigate`, `showToast`, `CustomBtn` ...). If something there does the job, use it.
2. **Never create a parallel mechanism.** No second HTTP client, error type, DI container, router,
   state-management approach, theme/color/string system, navigation helper, or base class "because
   it's cleaner". If you feel the urge to, stop and ask.
3. **Copy the shape of `features/auth`** for every new feature (see the recipe below). Same folders,
   same file names, same naming, same flow. Don't improvise a different structure or style.
4. **Touching `core/` is the exception, not the default.** Only add to it when the feature truly
   cannot work without it, and:
   - add the **smallest** thing that works (one method, one constant, one small widget);
   - extend in the existing style next to similar code (new endpoint → `end_points.dart`, new params
     → `params.dart`, new exception → `expentions.dart`, new color/string/style/asset → its `utils` file);
   - **never change the signature or behavior of existing core code** in a way that could break
     features; if a change is unavoidable, say exactly what and why before doing it;
   - tell the owner in your reply what you added to `core/` and why. Nothing silent.
5. **No over-engineering.** Solve the requested feature only. No generic abstractions, base classes,
   mixins, extensions, code generation, Equatable/freezed/injectable, interfaces for one
   implementation, extra layers, config systems, or "future-proofing". If three similar lines work,
   leave them. Prefer boring, repetitive code that matches the repo over clever code.
6. **No new packages** unless the feature is impossible without one; ask first.
7. When the request is ambiguous or seems to need a new pattern, **ask one short question** instead
   of guessing.

## Stack (do not swap without asking)

| Concern | Choice |
|---|---|
| State management | `flutter_bloc` — **Cubit** only (no full Bloc/events, no Provider, no setState for logic) |
| DI | `get_it` |
| Routing | `go_router` |
| HTTP | `dio`, always through the `ApiConsumer` abstraction |
| Error handling | `dartz` `Either<Failure, T>` |
| Local database | **Drift** (SQLite) in `core/database/local/`: the source of truth for the vendor's data |
| Small settings | `shared_preferences` through `CacheHelper`; **tokens** in `flutter_secure_storage` only |
| Text and RTL | `flutter gen-l10n` (`lib/l10n/app_ar.arb`); Arabic now, a new language = a new `.arb` file |
| Backend | REST API (NestJS project in `../backend`, contracts in `../backend/contracts/`). **No Firebase** (no Firestore, no Firebase Auth); Firebase Messaging returns only at the end, for push |

## Architecture: Clean Architecture, per feature

```
lib/
  core/            # shared, feature-agnostic. Never imports from features/.
    connection/    # NetworkInfo
    database/api/  # ApiConsumer (abstract), DioConsumer, end_points.dart
    database/cache/# CacheHelper
    errors/        # Failure, ServerException + subclasses, ErrorModel
    functions/     # navigation.dart, custom_toast.dart, small helpers
    models/        # shared base models
    params/        # ALL use-case parameter classes (params.dart)
    routes/        # app_router.dart (single GoRouter)
    services/      # service_locator.dart
    utils/         # app_colors, app_strings, app_text_styles, app_assets
    widgets/       # reusable widgets (CustomBtn, CustomHeaderText, ...)
  features/<feature>/
    data/
      datasources/   <x>_remote_data_source.dart, <x>_local_data_source.dart
      models/        <x>_model.dart            (extends the entity, adds fromJson/toJson)
      repositories/  <x>_repository_impl.dart
    domain/
      entities/      <x>_entity.dart           (plain Dart, no Flutter/JSON)
      repositories/  <x>_repository.dart       (abstract)
      usecases/      <verb>_usecase.dart
    presentation/
      <feature>_cubit/cubit/  <feature>_cubit.dart + <feature>_state.dart
      views/                  <name>_view.dart   (screens)
      widgets/                small single-purpose widgets
      <feature>_injection.dart
```

Dependency direction: `presentation → domain ← data`. `domain` imports nothing from `data`
or `presentation`. `core` imports nothing from `features`.

## Layer rules (follow the reference feature exactly)

**Data source** — talks to `ApiConsumer` (remote) or `CacheHelper` (local). Returns Models.
Throws exceptions; never returns `Either`. No try/catch needed for Dio — `DioConsumer` already
converts to typed `ServerException`s.

**Model** — `extends` the Entity. `factory X.fromJson(Map<String, dynamic>)` and `toJson()`.
Field names in JSON must match the backend's contract. Tolerate the `{ "data": {...} }` envelope
like `UserModel.fromJson` does.

**Repository impl** — the only place exceptions become `Failure`s:
```dart
if (await networkInfo.isConnected) {
  try {
    final result = await remoteDataSource.x(params);
    await localDataSource.cache(result);          // when the feature caches
    return Right(result);
  } on ServerException catch (e) {
    return Left(Failure(errMessage: e.errorModel.errorMessage));
  } catch (e) {
    return Left(Failure(errMessage: e.toString()));   // guard against unexpected errors
  }
} else {
  // read-type calls: fall back to cache (CacheExeption -> Failure)
  // write-type calls: Left(Failure(errMessage: "No internet connection"))
}
```

**Use case** — one class, one repository call, `call({required XParams params})` returns
`Future<Either<Failure, T>>`. No logic.

**Params** — every use-case input is a class in `core/params/params.dart` with a `toJson()` when
it is sent as a request body. Do not pass loose positional arguments to use cases.

**Cubit** — receives **use cases** (never repositories, Dio, or Firestore) via constructor.
Pattern: `emit(XLoadingState())` → `await useCase(params: ...)` → `result.fold(failure => emit(XFailureState(errMessage: ...)), data => emit(XSuccessState()))`.
UI-only state (form keys, obscure-password flag, checkbox) may live in the cubit as in `AuthCubit`.

**State** — plain classes in `<feature>_state.dart`: `class XState {}` base, then `final class`
per state, named `<Action>LoadingState / <Action>SuccessState / <Action>FailureState`
(failure carries `final String errMessage` with a `required` named ctor param).

**Views/widgets** — see UI rules below. No business logic, no direct data access.

## Dependency injection

- One `<feature>_injection.dart` per feature exposing `void init<Feature>Dependencies()`.
- Registration order inside it: data sources → repository (registered as the *abstract* type)
  → use cases → cubit. Use `registerLazySingleton` for all but the cubit; the **cubit is
  `registerFactory`**.
- Call it from `setupServiceLocator()` in `core/services/service_locator.dart`.
- Use the global `getIt` (from `service_locator.dart`) for lookup in app code.

## Routing & navigation

- All routes live in `core/routes/app_router.dart`, paths are camelCase strings: `"/signIn"`,
  `"/homeNavBar"`, `"/historicalPeriodsDetailsView"`.
- A screen that needs a cubit is wrapped at the route: `BlocProvider(create: (_) => getIt<XCubit>(), child: const XView())`.
- Pass objects with `extra` and read `state.extra as Model`.
- Navigate **only** via `customNavigate(context, path, {extra})` and
  `customReplacementNavigate(context, path)` from `core/functions/navigation.dart`.
  Never call `Navigator.push` or `context.go` directly.

## UI rules

- Screens are `StatelessWidget` composed of small widgets. Prefer `CustomScrollView` +
  `SliverToBoxAdapter` sections with `physics: BouncingScrollPhysics()`. A screen is a list of
  named sections (e.g. `HistoricalPeriodsSection`), each in its own file.
- One widget per file, file name = class name in snake_case. Widget classes are prefixed
  `Custom...` when generic/reusable (`CustomBtn`, `CustomTextFormField`).
- Use `const` constructors everywhere possible; `super.key`.
- Listen to cubits with `BlocConsumer` (listener: navigate / `showToast(state.errMessage)`;
  builder: swap button for `CircularProgressIndicator(color: AppColors.primaryColor)` while loading).
- Errors/feedback to the user: `showToast(...)` from `core/functions/custom_toast.dart`.
- **No hardcoded styling or text in widgets:**
  - Colors → `AppColors` (add new ones there).
  - Text styles → `CustomTextStyles`, named `<family><weight>style<size>` (e.g. `poppins500style18`);
    use `.copyWith(...)` for one-offs.
  - Strings → `AppStrings` (grouped with `//!Section` comments); Firestore/JSON keys → a dedicated
    constants class like `FireBaseStrings`.
  - Assets → constants in `Assets` (`app_assets.dart`); images live in `assets/images/`.
- Shared widgets used by 2+ features go to `core/widgets/`; otherwise keep them in the feature.
- Reuse before creating: check `core/widgets` and the feature's `widgets/` first.

## Naming & style

- Files: `snake_case.dart`. Classes: `PascalCase`. Cubit/State/UseCase/Params/Model/Entity
  suffixes are mandatory. Use-case files: `<verb>_usecase.dart`; class `<Verb>UseCase`.
- `//!Section` comments to label blocks inside long files (data sources, strings, route lists).
  Comments may be in Arabic or English; keep them short and about *why/what block*, not noise.
- Use the `package:oktop_app/...` absolute imports (never relative `../`).
- Run `flutter analyze` and `dart format .` before finishing; the lints are `flutter_lints`.
- Do not add packages without a clear need; if you must, say why.

## Recipe: adding a feature `x`

1. `domain/entities/x_entity.dart` → `domain/repositories/x_repository.dart` (abstract) →
   `domain/usecases/<verb>_usecase.dart`.
2. Add `XParams` to `core/params/params.dart`; add endpoints to `core/database/api/end_points.dart`.
3. `data/models/x_model.dart` → `data/datasources/x_remote_data_source.dart` (+ local if cached)
   → `data/repositories/x_repository_impl.dart` (with the network/try-catch pattern above).
4. `presentation/x_cubit/cubit/x_state.dart` + `x_cubit.dart`.
5. `presentation/x_injection.dart` and register `initXDependencies()` in `service_locator.dart`.
6. Views + widgets; add strings/colors/styles/assets to `core/utils`.
7. Add the route in `app_router.dart` (wrap with `BlocProvider` if it needs a cubit).
8. `flutter analyze` clean, app runs, and the feature is tested by hand on the happy path
   and the no-internet path.

## Offline-first features (most of this app)

The vendor works offline. The phone's local database is the **source of truth**; the server is a sync partner.

- **Reads** always come from the local database (Drift) and update on their own when it changes (streams).
- **Writes** go to the local database **and** an `outbox` row in **one transaction**; the screen never waits for the
  server. The `SyncEngine` pushes (oldest ≤ 100 unsent facts), handles `accepted` / `duplicate` / `rejected`, then pulls.
  Applying the same change twice is harmless (upsert by `id`).
- A repository of such a feature reads `LocalDataSource`. A `RemoteDataSource` exists only for what needs the network:
  login and refresh, uploading a photo, fetching a capture's result, and reads outside the local window. Those keep the
  `networkInfo` + `try/catch` → `Either<Failure, T>` shape.
- **Smart routing (one rule, one place):** a request whose date range is inside the local window (`localWindowDays`, from
  the server, 90 by default) is answered from the local database; older ones go to the API. Rows read online are **shown,
  not stored**. Offline and out of the window: say "this needs internet", never show a partial list as complete.
  **Prune** only rows that are synced, older than the window and not unsettled; never anything in the `outbox` or part of
  a page under review. A customer's balance comes with the contact and is **never recomputed** from local rows.
- **Ids** (`id`, `eventId`) are UUIDv7 generated on the phone: the id is the idempotency key. **Money** is an integer in
  the currency's smallest unit (never `double`), always with its currency; use the money helper to show it. **Dates** are
  `YYYY-MM-DD` business dates; instants are UTC ISO strings.
- **Errors from the server** are branched on `code` (never on the message); the text comes from the translation files.
- **Dynamic columns:** the ledger's columns decide the form, the list row and the photo review. Never hard-code a screen
  of fields; read `ledger_columns`. Extra text columns live in `fields`.
- **Text, colors and fonts:** no user-facing text in code (use `AppLocalizations`), no color or font in a widget (use the
  theme / `AppColors`), directional paddings and alignments only (RTL).
- **Code generation** is allowed only for Drift (`build_runner`). No freezed, injectable, json_serializable.
- **On-device logic** (image checks, routing rule, sync decisions) is written as pure functions with their thresholds in
  one constants file, and tested with real samples where it decides something (see `features/capture`).
- **Tests are light:** unit tests for sync/outbox, money, routing, pruning and pure logic; a short smoke checklist per task.
  No widget-test suites.

## Known deviations — do NOT replicate

- Filename typos exist (`expentions.dart`, `presentaion/`). Keep imports working; do not mass-rename unless asked, and
  do not copy the typos into new files.
- `Failure`/states are not `Equatable`. Keep as is unless asked.
- `features/capture` keeps its Arabic texts in `capture_messages.dart` until task 2.3 moves them to the translation files.

## Working agreement

- Match surrounding code over personal preference; ask before introducing new patterns or packages.
- Keep changes scoped to the feature requested; no drive-by refactors (list them instead).
- Never commit secrets (tokens, keys, passwords). The Android `applicationId` is `com.zadah.daftar` (shown as «زاده-دفتر»; set before the first install outside Google Play, never change it again); the Kotlin `namespace` (`com.example.dalel`) and any Firebase
  config stay untouched until the last phase (new Firebase project, push).
- Backend contract lives in `../backend` (NestJS). When wiring an endpoint, read the backend
  controller/DTO to match field names and response envelope instead of guessing.
