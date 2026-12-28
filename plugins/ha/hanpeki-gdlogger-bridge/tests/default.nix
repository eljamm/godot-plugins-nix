{
  testLib,
  plugin,
  gdlogger,
  hanpeki,
}:
testLib.mkGodotCliChecks {
  name = "hanpeki-gdlogger-bridge";
  inherit plugin;
  extraPlugins = [
    gdlogger
    hanpeki
  ];
  fixtures = ./fixtures;

  testScript = ''
    run_expect_success "$work/bridge.log" \
      "$godot" --headless --path "$project"

    if ! grep -q '__BRIDGE_TEST_PASS__' "$work/bridge.log"; then
      cat "$work/bridge.log" >&2
      echo "bridge test did not report PASS" >&2
      exit 1
    fi
    if grep -qE '(^|: )(USER )?ERROR:|SCRIPT ERROR' "$work/bridge.log"; then
      cat "$work/bridge.log" >&2
      echo "Godot reported errors" >&2
      exit 1
    fi
  '';
}
