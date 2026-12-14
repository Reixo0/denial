{
  runCommand,
  package,
  pluginManager,
}:

runCommand "larks-path-contract" { } ''
  test -x ${package}/bin/larks-session
  test -x ${package}/bin/larksd
  test -x ${package}/bin/larks-settings
  test ! -e ${package}/bin/larks-plugin-manager
  test -x ${pluginManager}/bin/larks-plugins
  test -x ${pluginManager}/bin/larks-plugin-manager
  test -f ${pluginManager}/lib/larks/plugin-build-kit/kit.json
  test ! -e ${pluginManager}/lib/larks/plugin-build-kit/flutter/bin/cache/dart-sdk
  cmp ${pluginManager}/lib/larks/plugin-build-kit/runtime/.larks-ui-source.json \
    ${package}/lib/larks/flutter/.larks-ui-source.json
  ${pluginManager}/bin/larks-plugins --brief status > plugin-status.json
  grep --fixed-strings '"buildKitAvailable": true' plugin-status.json
  grep --fixed-strings '"available": true' plugin-status.json
  grep --fixed-strings 'package_prefix=' ${package}/bin/.larks-session-wrapped
  grep --fixed-strings 'DEFAULT_BUNDLE="$package_prefix/lib/larks/flutter"' \
    ${package}/bin/.larks-session-wrapped
  ! grep --recursive --fixed-strings '/usr/bin/larks' \
    ${package}/share/wayland-sessions \
    ${package}/share/applications \
    ${package}/share/dbus-1/services \
    ${package}/lib/systemd/user

  test_root="$TMPDIR/output-config"
  config_home="$test_root/config"
  state_home="$test_root/state"
  source_config="$test_root/declarative-outputs.conf"
  mkdir -p "$config_home/larks" "$state_home"
  printf 'eDP-1=0,0\n' >"$source_config"
  ln -s "$source_config" "$config_home/larks/outputs.conf"
  output_state="$(
    HOME="$test_root/home" \
      XDG_CONFIG_HOME="$config_home" \
      XDG_STATE_HOME="$state_home" \
      ${package}/bin/larks-session --print-output-config
  )"
  test "$output_state" = "$state_home/larks/outputs.conf"
  grep -Fqx 'eDP-1=0,0' "$output_state"

  printf 'runtime-change\n' >"$output_state"
  HOME="$test_root/home" \
    XDG_CONFIG_HOME="$config_home" \
    XDG_STATE_HOME="$state_home" \
    ${package}/bin/larks-session --print-output-config >/dev/null
  grep -Fqx 'runtime-change' "$output_state"

  rm "$output_state"
  HOME="$test_root/home" \
    XDG_CONFIG_HOME="$config_home" \
    XDG_STATE_HOME="$state_home" \
    ${package}/bin/larks-session --print-output-config >/dev/null
  grep -Fqx 'eDP-1=0,0' "$output_state"

  printf 'eDP-1=120,0\n' >"$source_config"
  HOME="$test_root/home" \
    XDG_CONFIG_HOME="$config_home" \
    XDG_STATE_HOME="$state_home" \
    ${package}/bin/larks-session --print-output-config >/dev/null
  grep -Fqx 'eDP-1=120,0' "$output_state"
  touch $out
''
