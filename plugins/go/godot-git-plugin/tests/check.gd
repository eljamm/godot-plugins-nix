extends RefCounted


func run() -> Array:
    var errors: Array = []

    if not ClassDB.class_exists("GitPlugin"):
        errors.append("GitPlugin class is not registered")
    elif not ClassDB.can_instantiate("GitPlugin"):
        errors.append("GitPlugin class cannot be instantiated")

    return errors
