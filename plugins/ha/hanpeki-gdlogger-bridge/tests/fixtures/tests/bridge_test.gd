extends Node

var _errors: Array[String] = []


func _ready() -> void:
    _run()
    if _errors.is_empty():
        print("__BRIDGE_TEST_PASS__")
        get_tree().quit(0)
        return

    for error in _errors:
        printerr("BRIDGE TEST FAILURE: ", error)
    get_tree().quit(1)


func _check(condition: bool, message: String) -> void:
    if !condition:
        _errors.append(message)


func _run() -> void:
    var gdlogger = get_node_or_null("/root/Log")
    if gdlogger == null:
        _errors.append("GDLogger autoload '/root/Log' was not found")
        return

    if !gdlogger.session_status:
        gdlogger.start_session()
    if !gdlogger.session_status:
        _errors.append("GDLogger session could not be started")
        return

    var logger := HanpekiLogger.create()
    var options := HanpekiGdLoggerTransport.Options.new()
    options.use_namespace_as_category = true
    var transport := HanpekiGdLoggerTransport.create(options)
    logger.add_transport(transport)

    logger.warn("warning with matching namespace", &"game")
    logger.core("core with unknown namespace", &"unconfigured")

    var game_file := _category_file(gdlogger, "game")
    _check(!game_file.is_empty(), "no active GDLogger file for category 'game'")
    if !game_file.is_empty():
        _check(FileAccess.file_exists(game_file), "GDLogger category file does not exist")
        var content := FileAccess.get_file_as_string(game_file)
        _check(
            content.contains("[Warn] [game] warning with matching namespace"),
            "matching namespace message was not forwarded with the expected format"
        )
        _check(
            content.contains("[Core] [unconfigured] core with unknown namespace"),
            "unknown namespace message was not forwarded to the default category"
        )

    var fixed_logger := HanpekiLogger.create()
    var fixed_options := HanpekiGdLoggerTransport.Options.new()
    fixed_options.category = "asdf"
    var fixed_transport := HanpekiGdLoggerTransport.create(fixed_options)
    fixed_logger.add_transport(fixed_transport)
    fixed_logger.error("error to fixed category", &"game")

    var fixed_file := _category_file(gdlogger, "asdf")
    _check(!fixed_file.is_empty(), "no active GDLogger file for category 'asdf'")
    if !fixed_file.is_empty():
        _check(FileAccess.file_exists(fixed_file), "GDLogger fixed-category file does not exist")
        var fixed_content := FileAccess.get_file_as_string(fixed_file)
        _check(
            fixed_content.contains("[Error] [game] error to fixed category"),
            "fixed category message was not forwarded"
        )


func _category_file(gdlogger, category_name: String) -> String:
    for category in gdlogger.session_categories:
        if category.category_name == category_name:
            return category.file_path
    return ""
