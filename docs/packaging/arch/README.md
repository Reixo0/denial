# Arch Linux packaging

Build Larks and create its two required desktop packages plus the optional
Plugin Manager package from the current
working tree:

```sh
tools/larks-pc arch-package
```

The packages are written below
`$XDG_CACHE_HOME/larks/pc-build/packages/` by default:

- `larks-flutter-engine` owns the pinned engine, ICU data, generation
  manifest, build metadata, and Flutter licenses;
- `larks` owns the compositor, AOT application, Flutter assets, session
  launcher, portals, and machine configuration;
- `larks-plugin-manager` owns the plugin app, backend, and release compiler
  kit. It depends on the matching `larks` package and the system `dart` package.

Install both in one transaction, with the engine package first:

```sh
sudo pacman -U \
  /path/to/larks-flutter-engine-1:*-1-x86_64.pkg.tar.zst \
  /path/to/larks-*.pkg.tar.zst
```

Install the optional Plugin Manager in the same transaction or later:

```sh
sudo pacman -U /path/to/larks-plugin-manager-*.pkg.tar.zst
```

All public archives take their version directly from the verified signed
Larks tag. The engine uses a one-time epoch so tag-derived versions upgrade
from the former Flutter-numbered package. Its independent virtual capability,
`larks-flutter-engine-abi=3.47.5.larks1`, still enforces runtime
compatibility.

Live Flutter UI editing tooling remains separate so normal installations do
not carry a development toolchain. It is paused for the release-only Flutter
3.47.5 generation. A future explicitly requested development-engine refresh
can build it with:

```sh
cargo xtask ui-development-package
```

This writes `larks-ui-development` to the same package directory. Install it
only after the matching required pair:

```sh
sudo pacman -U \
  /path/to/larks-ui-development-*.pkg.tar.zst
```

The legacy package requires its exact Flutter generation and contains the pinned
JIT and optimized AOT profile engines, Dart and Flutter tools, Larks's locked
UI dependency sources, a version-matched editable source snapshot and revision
metadata, native `larks-ui` client, browser DevTools for Inspector and
performance profiling, metadata, and licenses. Its build and validation
workflow is documented in [UI development](../../UI_DEVELOPMENT.md).

Development candidates use a VCS-derived version. A separately built,
version-neutral `main` production candidate is the only releasable payload.
After it passes, the public release workflow accepts a clean signed
`vMAJOR.MINOR.PATCH` tag on that exact commit, derives all three archive names
from the tag, emits `pkgrel=1`, and verifies that repackaging did not alter any
compiled file.

Pacman owns the compositor, native control client, Flutter bundle, Wayland
session, and portal configuration. `/etc/larks/outputs.conf` is the
administrator-controlled output template. On first launch, `larks-session`
copies it to `$XDG_CONFIG_HOME/larks/outputs.conf` (or
`$HOME/.config/larks/outputs.conf`) with user-only permissions. Larks and
display-control clients such as `nwg-displays` persist changes to that
per-user file through Larks's atomic output-control transaction.

`/etc/larks/session.conf` remains machine configuration. Both files below
`/etc/larks/` are package backup files and survive upgrades. An explicit
`LARKS_OUTPUT_CONFIG` override must name a readable regular file in a
directory writable by the session user; this is required for persistent
display changes. The package launcher selects the desktop shell by default.
Set `LARKS_SHELL_PROFILE=mobile` in `session.conf` only for an explicit
mobile-shell development session.

Run `larks-session --check` from an existing desktop for an installation and
hardware preflight. It initializes the per-user output configuration when it
does not exist. To start Larks, log out, choose **Larks** in the display
manager, and sign in. Once the session is running, use `larksctl status` for
a native compositor and Flutter UI health summary.

The packaged display-manager entry starts unlocked because that path already
authenticated the user. Direct or autologin startup must opt into the native
startup lock with `larks-session --start-locked`; the complete policy and
launcher examples are documented in
[Session startup and locking](../../SESSION_STARTUP.md).

## First-party repository

The public-beta workflow publishes a signed x86-64 repository at:

```text
https://denialwm.github.io/denial/x86_64
```

The repository is active. Each release contains the two required runtime
packages and the optional `larks-plugin-manager` package. A compatible future
generation may also restore the optional `larks-ui-development` package. The exact user setup is in
[INSTALL.md](INSTALL.md). The operator key boundary, backup, tag-signing,
rotation, and revocation procedure is in [SIGNING.md](SIGNING.md).

The completed local package validation is recorded in
[VALIDATION.md](VALIDATION.md). The public-beta contract and later hardening
stages are defined in [PUBLISHING.md](PUBLISHING.md). Trusted `dev` pushes
produce non-releasable development candidates. An exact merge into `main`
authorizes a fresh production build, whose independently checked payload is
later promoted by a signed tag, as documented in
[BRANCH_VALIDATION.md](BRANCH_VALIDATION.md).
