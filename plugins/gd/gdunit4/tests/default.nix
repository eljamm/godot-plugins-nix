{
  testLib,
  plugin,
}:
testLib.mkGodotCliChecks {
  name = "gdunit4";
  inherit plugin;
  fixtures = ./fixtures;

  testScript = ''
    run_expect_success "$work/pass.log" \
      "$godot" --headless --path "$project" \
      -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd \
      --ignoreHeadlessMode \
      -a res://test/test_pass.gd \
      -rd "$work/pass-reports"
    python3 ${testLib.checkJunit} "$work/pass-reports" 0 test_passes

    run_expect_failure "$work/fail.log" \
      "$godot" --headless --path "$project" \
      -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd \
      --ignoreHeadlessMode \
      -a res://test/test_fail.gd \
      -rd "$work/fail-reports"
    python3 ${testLib.checkJunit} "$work/fail-reports" 1 test_fails
  '';
}
