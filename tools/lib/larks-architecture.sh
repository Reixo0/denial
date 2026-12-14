#!/usr/bin/env bash

# Canonical native-architecture mapping shared by Larks's build tools.
# Production callers deliberately configure this from uname(1): Larks does
# not claim that an unqualified native build is a cross build.

larks_arch_normalize() {
  case "${1:-}" in
    x86_64 | amd64 | x64)
      printf '%s\n' x86_64
      ;;
    aarch64 | arm64)
      printf '%s\n' aarch64
      ;;
    *)
      printf 'unsupported build architecture: %s (expected x86_64 or aarch64)\n' \
        "${1:-<empty>}" >&2
      return 1
      ;;
  esac
}

larks_arch_configure() {
  local detected="${1:-}"

  if [[ -z "$detected" ]]; then
    detected="$(uname -m)"
  fi
  LARKS_ARCH="$(larks_arch_normalize "$detected")" || return

  case "$LARKS_ARCH" in
    x86_64)
      LARKS_FLUTTER_ARCH=x64
      ;;
    aarch64)
      LARKS_FLUTTER_ARCH=arm64
      ;;
  esac

  LARKS_FLUTTER_PLATFORM="linux-$LARKS_FLUTTER_ARCH"

  export \
    LARKS_ARCH \
    LARKS_FLUTTER_ARCH \
    LARKS_FLUTTER_PLATFORM
}

larks_flutter_engine_target() {
  local mode="${1:-}"

  case "$mode" in
    debug | profile | release) ;;
    *)
      printf 'unsupported Flutter engine mode: %s\n' "${mode:-<empty>}" >&2
      return 1
      ;;
  esac
  [[ -n "${LARKS_FLUTTER_ARCH:-}" ]] \
    || { printf 'build architecture is not configured\n' >&2; return 1; }

  if [[ "$LARKS_FLUTTER_ARCH" == x64 ]]; then
    printf 'larks_host_%s\n' "$mode"
  else
    printf 'larks_host_%s_%s\n' "$mode" "$LARKS_FLUTTER_ARCH"
  fi
}
