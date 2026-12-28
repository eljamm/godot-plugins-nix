## A Hanpeki logger transport that forwards messages to GDLogger.
##
## Add it to a [HanpekiLogger] with [method HanpekiLogger.add_transport].
## GDLogger's autoload must be present and a GDLogger session must be active.
##
## Messages are written through [code]Log.msg()[/code] so they appear in
## GDLogger's category log files and editor log viewer.
class_name HanpekiGdLoggerTransport
extends HanpekiLogger.Transport

## Autoload name used by GDLogger.
const GDLOGGER_AUTOLOAD := "Log"

var _category: String = ""
var _use_namespace_as_category: bool = false
var _gdlogger: Node = null
var _missing_gdlogger_warned: bool = false


## Creates a transport with optional [param options].
static func create(options: Options = null) -> HanpekiGdLoggerTransport:
    if !options:
        options = Options.new()
    return HanpekiGdLoggerTransport.new(options)


func process(data: HanpekiLogger.MsgData) -> void:
    var gdlogger := _get_gdlogger()
    if gdlogger == null:
        return

    var ns := ""
    if data.ns != HanpekiLogger.NS_UNDEFINED:
        ns = " [%s]" % data.ns

    var line := "[%s]%s %s%s" % [data.level_name, ns, data.msg, _get_stack_str(data)]
    gdlogger.call("msg", line, _resolve_category(gdlogger, data))


func set_options(options: HanpekiLogger.Transport.Options) -> void:
    assert(
        options is Options,
        "HanpekiGdLoggerTransport.set_options requires HanpekiGdLoggerTransport.Options"
    )
    super.set_options(options)
    var transport_options := options as Options
    _category = transport_options.category
    _use_namespace_as_category = transport_options.use_namespace_as_category


func _get_gdlogger() -> Node:
    if is_instance_valid(_gdlogger):
        return _gdlogger

    _gdlogger = null
    var main_loop := Engine.get_main_loop()
    if main_loop is SceneTree:
        var root := (main_loop as SceneTree).root
        if root != null:
            var node := root.get_node_or_null(GDLOGGER_AUTOLOAD)
            if node != null and node.has_method("msg"):
                _gdlogger = node
                return _gdlogger

    if !_missing_gdlogger_warned:
        _missing_gdlogger_warned = true
        push_warning(
            (
                "HanpekiGdLoggerTransport: GDLogger autoload '%s' is not available; "
                + "messages will not be forwarded."
            ) % GDLOGGER_AUTOLOAD
        )
    return null


func _resolve_category(gdlogger, data: HanpekiLogger.MsgData) -> String:
    if !_category.is_empty():
        return _category

    if !_use_namespace_as_category or data.ns == HanpekiLogger.NS_UNDEFINED:
        return ""

    var ns_name := String(data.ns).to_lower()

    # Prefer the categories captured by the active session, but fall back to the
    # configured resource so category mapping works before a session starts.
    for category in gdlogger.session_categories:
        if category.category_name.to_lower() == ns_name:
            return category.category_name
    if gdlogger.data != null:
        for category in gdlogger.data.categories:
            if category.category_name.to_lower() == ns_name:
                return category.category_name

    return ""


## Options for [HanpekiGdLoggerTransport].
class Options extends HanpekiLogger.Transport.Options:
    ## Fixed GDLogger category to write to. An empty value uses GDLogger's default category.
    var category: String = ""
    ## When enabled and [member category] is empty, use the Hanpeki namespace as the
    ## GDLogger category if a configured category with that name exists. Otherwise the
    ## message falls back to GDLogger's default category.
    var use_namespace_as_category: bool = false


func _init(options: Options) -> void:
    assert(options, "No options found. Please use HanpekiGdLoggerTransport.create()")
    set_options(options)
