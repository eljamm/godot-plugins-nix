{
  testLib,
  plugin,
}:
testLib.mkGodotCliChecks {
  name = "gut";
  inherit plugin;
  fixtures = ./fixtures;

  testScript = ''
    run_expect_success "$work/pass.log" \
      "$godot" --headless --path "$project" \
      -s res://addons/gut/gut_cmdln.gd \
      "-gtest=res://test/test_pass.gd" -gexit -gconfig= \
      "-gjunit_xml_file=$work/pass.xml"
    python3 ${testLib.checkJunit} "$work/pass.xml" 0 test_passes

    run_expect_failure "$work/fail.log" \
      "$godot" --headless --path "$project" \
      -s res://addons/gut/gut_cmdln.gd \
      "-gtest=res://test/test_fail.gd" -gexit -gconfig= \
      "-gjunit_xml_file=$work/fail.xml"
    python3 ${testLib.checkJunit} "$work/fail.xml" 1 test_fails
  '';
}
