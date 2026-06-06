# AlConnect Project Structure

## Canonical Architecture

The codebase is now feature-oriented and uses `lib/features/**` as the canonical UI path.

```text
lib/
  main.dart
  bootstrap.dart
  app/
    app.dart
    bindings/
      app_bindings.dart
    routes/
      app_pages.dart
      app_router.dart
      app_routes.dart
    theme/
  core/
    api_client.dart
    constants/
    contracts/
  controllers/
  services/
  features/
    auth/
      data/
      presentation/
        pages/
    business/
      presentation/
    chat/
      presentation/
    connections/
      data/
      presentation/
    jobs/
      presentation/
    notifications/
      presentation/
    posts/
      presentation/
    profile/
      presentation/
    home/
      presentation/
  models/
  shared/
  widgets/
```

## Migration Status

- Legacy `lib/screens/**` has been removed.
- Feature presentation pages under `lib/features/**/presentation/pages/**` are now the single route/UI source.
- Duplicate feature service implementations under `features/*/data/services` were removed where `lib/services/**` already owns the implementation.
- Dependency wiring is centralized in `lib/app/bindings/app_bindings.dart`.

## Working Rules

1. **New UI goes only in features**
   - Place new pages in `lib/features/<feature>/presentation/pages/`.
   - Place feature-local widgets in `lib/features/<feature>/presentation/widgets/`.

2. **No direct construction in UI**
   - Do not create services/controllers with `ClassName()` inside pages.
   - Resolve from DI (`Get.find`) or pass through constructor injection.

3. **DI registration in one place**
   - Register app-wide dependencies only in `lib/app/bindings/app_bindings.dart`.

4. **Use contracts for boundaries**
   - Controllers depend on interfaces from `lib/core/contracts/service_contracts.dart`.
   - Implementations live in `lib/services/**` (or one chosen canonical feature data path).

5. **Keep imports canonical**
   - Avoid cross-importing legacy/duplicate paths.
   - Prefer `features -> core/services/models` direction; avoid cyclic dependencies.

## Next Recommended Improvements

1. Move remaining `lib/controllers/**` into feature-specific presentation controllers.
2. Move remaining shared `lib/services/**` into `features/<feature>/data/**` where ownership is clear.
3. Add a shared error mapper (`DioException -> AppError`) and standard result type.
4. Add minimum controller/service tests for auth, posts, and chat.
