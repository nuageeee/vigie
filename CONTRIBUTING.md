# Contributing to Vigie

Thanks for your interest! Bug reports, ideas, documentation fixes and code are all welcome. English and French are both fine.

## Before you start

- **Bugs and ideas:** open an [issue](https://github.com/nuageeee/vigie/issues/new/choose). For questions or to share how you use Vigie, use the [Discussions](https://github.com/nuageeee/vigie/discussions).
- **Security issues:** never in a public issue, see [SECURITY.md](SECURITY.md).
- **Bigger changes** (a new tab, a new data source, a dependency): open an issue first, so we can agree on the approach before you spend time on it.
- **Looking for a first task?** Have a look at the [`good first issue`](https://github.com/nuageeee/vigie/labels/good%20first%20issue) label.

## Development setup

The [development guide](docs/en/development.md) explains how to run Vigie from source, use hot reload, debug a blank screen and build the binary. The [architecture page](docs/en/architecture.md) explains how the code is organised.

## Conventions

- **Branches:** `feat/…`, `fix/…`, `chore/…` or `docs/…`, opened as a pull request against `main`.
- **Tests:** parsers and guards are tested (`dart test`). A new parser or a new guard comes with its tests.
- **Before pushing:** `dart format .`, `dart analyze` (no issues) and `dart test` (all green). The CI runs the same checks.
- **Code comments** are written in English.
- **Interface texts** live in `lib/src/ui/strings.dart`: add every new text in **both** French and English, in the matching section.
- **Changelog:** add a line under `## [Unreleased]` in `CHANGELOG.md` (Added, Changed, Fixed, Security…).

## Testing actions safely

Vigie can lock accounts, stop services and kill processes. Test root actions on a **throwaway machine** (a VM, a container, a test VPS), never on a production server.
