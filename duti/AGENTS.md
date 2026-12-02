# duti — default app / file associations

## Purpose

Sets default applications for file types and URL schemes via `duti`. Not a stow package; invoked by `install.sh`.

## Ownership

- `duti.sh` — applies the associations
- One settings file per app bundle id (e.g. `dev.zed.Zed`, `com.apple.Preview`, `cc.ffitch.shottr`)

## Local Contracts

- Run `duti.sh` to apply associations. It exits nonzero, without the success line, if `duti` is missing or any set fails.
- `duti.sh` resolves each extension to its UTI (no conformance filter) and passes the UTI to `duti`. Passing the bare extension makes `duti` resolve it under `public.content`, so types like `public.zip-archive` become `dyn.*` and macOS rejects them with `error -50`.
- Extensions with no registered UTI (still `dyn.*`) are skipped with a warning, not a failure; set those in Finder (Get Info > Open with > Change All).
- Add an association by creating a file named for the target app's bundle id. Only list extensions the app declares in its `Info.plist` (`CFBundleDocumentTypes`); macOS ignores the rest.

## Work Guidance

(none)

## Verification

`duti -x <ext>` confirms the handler after applying.

## Child DOX Index

No children.
