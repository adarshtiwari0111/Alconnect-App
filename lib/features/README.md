## Feature-First Template

Create new features under `lib/features/<feature_name>/`.

Recommended layout:

```text
lib/features/<feature_name>/
  data/
    datasources/
    models/
    repositories/
  domain/
    entities/
    repositories/
    usecases/
  presentation/
    controllers/
    pages/
    widgets/
```

Use this for all new features instead of adding more files to the legacy top-level
`screens/`, `controllers/`, or `services/` folders.
