"""Global default logger and convenience functions."""
from std.ffi import _get_global
from std.logger.logger import Level, default_level
from std.memory.alloc import unsafe_alloc
from stump.arg import Arg
from stump.bound_logger import BoundLogger
from stump.logger import PrintLogger


def _init_global[level: Level]() -> Optional[Pointer[NoneType, MutUntrackedOrigin]]:
    """Allocates and constructs the process-wide default logger.

    Parameters:
        level: The log level of the default logger.

    Returns:
        An erased pointer to the constructed logger.
    """
    var ptr = unsafe_alloc[BoundLogger[PrintLogger[level]]](1)

    # `ptr[] = ...` would run the destructor of whatever `alloc` left in this
    # memory, which is garbage rather than a logger. Move into it instead.
    ptr.unsafe_write(BoundLogger(PrintLogger[level]()))
    return ptr.unsafe_bitcast[NoneType]()


def _destroy_global[level: Level](lib: Optional[Pointer[NoneType, MutUntrackedOrigin]]):
    """Destroys the process-wide default logger at exit.

    Parameters:
        level: The log level of the default logger.

    Args:
        lib: The erased pointer handed back by `_init_global`.
    """
    if not lib:
        return

    # The cast has to name the type that was allocated. `free` alone only needs
    # the address, but `destroy_pointee` runs that type's destructor, and running
    # the wrong one would be worse than leaking. Without it the logger's context,
    # processors and styles are never released -- and a buffered sink would never
    # get the chance to flush.
    var ptr = lib.value().unsafe_bitcast[BoundLogger[PrintLogger[level]]]()
    ptr.unsafe_deinit_pointee()
    ptr.unsafe_free()


@always_inline
def default[level: Level = default_level]() -> Pointer[BoundLogger[PrintLogger[level]], MutUntrackedOrigin]:
    """Gets the process-wide default logger, constructing it on first use.

    The logger is created once and lives until the process exits. The pointer is
    mutable, so the default can be reconfigured in place -- binding context onto
    it, or replacing it outright -- and every later lookup sees the change.

    Note that `level` selects the *call site's* gating, not the stored logger's:
    every level shares one global slot, so `default[Level.debug]()` reaches the
    same instance as `default()` and logs at debug regardless of how the default
    was configured. This is sound only because `PrintLogger[level]` holds no data
    and `BoundLogger.level` is a compile-time property; a sink carrying per-level
    state would need one slot per level.

    Parameters:
        level: The log level to gate calls at. Defaults to the `STUMP_LOG_LEVEL` define.

    Returns:
        A mutable pointer to the default logger.
    """
    return (
        _get_global["default", _init_global[level], _destroy_global[level]]()
        .value()
        .unsafe_bitcast[BoundLogger[PrintLogger[level]]]()
    )


def trace[T: Writable, //, *Ts: Writable](message: T, /, *args: *Ts, var **kwargs: Arg):
    """Logs a message at the TRACE level to the default logger.

    Parameters:
        T: The type of the message to log.
        Ts: The types of the arguments to include in the log message.

    Args:
        message: The message to log.
        args: Additional arbitrary arguments to include in the log message.
        kwargs: Additional arbitrary key-value pairs to include in the log message.
    """
    default()[]._log[Level.trace](message, kwargs=kwargs, *args)


def info[T: Writable, //, *Ts: Writable](message: T, /, *args: *Ts, var **kwargs: Arg):
    """Logs a message at the INFO level to the default logger.

    Parameters:
        T: The type of the message to log.
        Ts: The types of the arguments to include in the log message.

    Args:
        message: The message to log.
        args: Additional arbitrary arguments to include in the log message.
        kwargs: Additional arbitrary key-value pairs to include in the log message.
    """
    default()[]._log[Level.info](message, kwargs=kwargs, *args)


def warning[T: Writable, //, *Ts: Writable](message: T, /, *args: *Ts, var **kwargs: Arg):
    """Logs a message at the WARN level to the default logger.

    Parameters:
        T: The type of the message to log.
        Ts: The types of the arguments to include in the log message.

    Args:
        message: The message to log.
        args: Additional arbitrary arguments to include in the log message.
        kwargs: Additional arbitrary key-value pairs to include in the log message.
    """
    default()[]._log[Level.warning](message, kwargs=kwargs, *args)


def error[T: Writable, //, *Ts: Writable](message: T, /, *args: *Ts, var **kwargs: Arg):
    """Logs a message at the ERROR level to the default logger.

    Parameters:
        T: The type of the message to log.
        Ts: The types of the arguments to include in the log message.

    Args:
        message: The message to log.
        args: Additional arbitrary arguments to include in the log message.
        kwargs: Additional arbitrary key-value pairs to include in the log message.
    """
    default()[]._log[Level.error](message, kwargs=kwargs, *args)


def debug[T: Writable, //, *Ts: Writable](message: T, /, *args: *Ts, var **kwargs: Arg):
    """Logs a message at the debug level to the default logger.

    Parameters:
        T: The type of the message to log.
        Ts: The types of the arguments to include in the log message.

    Args:
        message: The message to log.
        args: Additional arbitrary arguments to include in the log message.
        kwargs: Additional arbitrary key-value pairs to include in the log message.
    """
    default()[]._log[Level.debug](message, kwargs=kwargs, *args)


def critical[T: Writable, //, *Ts: Writable](message: T, /, *args: *Ts, var **kwargs: Arg):
    """Logs a message at the CRITICAL level to the default logger.

    Terminates the process with status 1 if the default logger has `exit_on_fatal`
    set, which it does not by default.

    Parameters:
        T: The type of the message to log.
        Ts: The types of the arguments to include in the log message.

    Args:
        message: The message to log.
        args: Additional arbitrary arguments to include in the log message.
        kwargs: Additional arbitrary key-value pairs to include in the log message.
    """
    default()[]._log[Level.critical](message, kwargs=kwargs, *args)
