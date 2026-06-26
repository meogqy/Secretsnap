# SwiftData & Swift 6 Concurrency

SecretSnap uses SwiftData for the vault catalog (`PhotoItem`, `AlbumItem`, `AlbumPhotoRef`). Swift 6 strict concurrency surfaces **Sendable warnings inside the `@Query` macro** (non-Sendable `KeyPath` in generated predicates). Apple may narrow these over time; we do not block the migration on a future SDK.

## Defensive layers (in order)

### 1. `@preconcurrency import SwiftData`

Every file that touches SwiftData uses:

```swift
@preconcurrency import SwiftData
```

This tells the compiler to treat SwiftData’s module surface as pre-concurrency, suppressing many cross-isolation warnings from macro expansion and framework APIs.

**Rule:** Never use plain `import SwiftData` in app code.

### 2. `VaultQueryRepository` + DTO snapshots

When `@Query` warnings persist—or a view uses a **filtered** query (`#Predicate`)—fetch through the repository instead of declaring `@Query` in the view.

| Component | Role |
|-----------|------|
| `VaultQueryDTOs.swift` | `Sendable` snapshots (`PhotoItemSnapshot`, etc.) copied once per fetch |
| `VaultQueryRepository.swift` | `@MainActor` repository owning `FetchDescriptor` / `#Predicate` usage |
| `VaultStoreNotifications.dataDidChange` | Lightweight refresh signal after imports/deletes |

**Why not `@Query` everywhere?**  
`@Query` is ideal for live SwiftUI updates but expands `#Predicate` macros in each view file, multiplying Swift 6 noise. The repository **collapses predicates to one compilation unit** and returns **Sendable DTOs** safe to pass across `Task` boundaries.

**Performance:** Snapshots are plain structs (strings + numbers). A fetch + `map` is O(n) with the same cost as `@Query`’s initial load; we avoid retaining `PhotoItem` models in observation graphs when only display fields are needed (e.g. footprint map).

### 3. Views still using `@Query`

Simple unfiltered queries (e.g. gallery `allPhotos`) may keep `@Query` with `@preconcurrency import SwiftData`. Migrate to the repository if warnings return after Xcode upgrades.

## Migrated views (repository path)

- `AssetFootprintMapView` — geo-tagged photos
- `FootprintLocationGridView` — geo-tagged photos
- `AlbumsView` — footprint entry card (`geoPhotos` query removed)

## Refresh strategy

Repository-backed views reload:

1. On appear (`.task`)
2. On `VaultStoreNotifications.dataDidChange` (posted after vault mutations in `PhotoRepository`)

This matches user-visible freshness without `@Query` observation overhead on map screens.

## Technical debt guardrails

- **Do not** pass `PhotoItem` / `AlbumItem` into `Task.detached` or nonisolated closures—use snapshots or fetch by UUID on the main actor.
- **Do not** add new `#Predicate` `@Query` properties in views—add a repository method first.
- When Apple ships Sendable-safe SwiftData query APIs, revisit repository-only screens; DTOs remain useful for exports and background work.
