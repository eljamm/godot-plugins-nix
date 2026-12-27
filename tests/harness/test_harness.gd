@tool
extends EditorPlugin

const READY_SENTINEL := "__GODOT_PLUGIN_TEST_READY__"
const PASS_SENTINEL := "__GODOT_PLUGIN_TEST_PASS__"
const FAIL_SENTINEL := "__GODOT_PLUGIN_TEST_FAIL__"

const MIN_FRAMES := 10
# Wait after editor readiness before quitting: Godot 4.5+ can crash during
# GDExtension shutdown if the editor quits too early.
const SETTLE_MS := 500
const EDITOR_READY_TIMEOUT_MS := 15000

var _frames := 0
var _started_ms := 0
var _ready_ms := -1
var _checks: Object = null
var _checks_load_failed := false


func _enter_tree() -> void:
    print(READY_SENTINEL)
    _started_ms = Time.get_ticks_msec()
    if ResourceLoader.exists("res://test_checks.gd"):
        var checks_script: Script = load("res://test_checks.gd")
        if checks_script == null:
            _checks_load_failed = true
        else:
            _checks = checks_script.new()
            if _checks == null:
                _checks_load_failed = true
    set_process(true)


func _editor_ready() -> bool:
    return EditorInterface.get_base_control() != null \
        and EditorInterface.get_editor_main_screen() != null


func _process(_delta: float) -> void:
    _frames += 1
    var now := Time.get_ticks_msec()
    if _ready_ms < 0:
        if not _editor_ready():
            if now - _started_ms >= EDITOR_READY_TIMEOUT_MS:
                _finish(["editor did not become ready within %d ms" % EDITOR_READY_TIMEOUT_MS])
            return
        _ready_ms = now
    if _frames < MIN_FRAMES or now - _ready_ms < SETTLE_MS:
        return

    _finish(_run_checks())


func _run_checks() -> Array:
    var errors: Array = []
    if _checks_load_failed:
        errors.append("test_checks.gd could not be loaded")
    elif _checks != null:
        errors = _checks.run()
    return errors


func _finish(errors: Array) -> void:
    set_process(false)
    if errors.is_empty():
        print(PASS_SENTINEL)
        get_tree().quit(0)
        return

    for error in errors:
        printerr("TEST FAILURE: ", error)
    print(FAIL_SENTINEL)
    get_tree().quit(1)
