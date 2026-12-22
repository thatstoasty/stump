"""Stump is a structured logging library for Mojo.

It provides a simple and efficient way to log structured data with support for different
log levels, formatting, and styling.
"""
from stump.arg import Arg
from stump.bound_logger import BoundLogger, get_logger
from stump.context import Context, to_json_string, to_logfmt, update_context_from_kwargs
from stump.formatter import DEFAULT_FORMATTER, JSON_FORMATTER, LOGFMT_FORMATTER, Formatter
from stump.global_context import bind_context, clear_context, scoped_context, unbind_context
from stump.global_logger import critical, debug, default, error, info, trace, warning
from stump.logger import FileLogger, Logger, MultiLogger, PrintLogger, StdLogger
from stump.processor import DEFAULT_PROCESSORS, DropEvent, Processor, add_log_level, add_timestamp, merge_global_context
from stump.style import Sections, Styles
