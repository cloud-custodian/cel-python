# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 The Cloud Custodian Authors
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and limitations under the License.

"""
The differences between cel-python and cel-go that have a known reason.

Each entry has an example, and ``compare_cel_go.py`` checks that the example still gives a
difference. A correction in ``src/`` makes that check fail: then the entry can go.

The first entry that explains a difference counts, so an entry for one case comes before an entry
for many cases. An entry can hide another problem that looks the same. Keep each one narrow.
"""

import json
import re
from collections.abc import Callable
from dataclasses import dataclass
from typing import Any


@dataclass(frozen=True)
class Answer:
    """
    What one implementation gives for an expression.

    The outcome is ``value``, ``error`` or ``syntax``. For cel-python it can also be
    ``exception``: a Python exception that is not one of celpy.
    """

    outcome: str
    value: Any = None
    message: str = ""


# The expression, the answer of cel-python, and the answer of cel-go.
Explains = Callable[[str, Answer, Answer], bool]


@dataclass(frozen=True)
class Known:
    """A reason for a difference."""

    reason: str
    example: str
    explains: Explains


def outcomes(
    ours: str, theirs: str, expression: str = "", message: str = ""
) -> Explains:
    """Two outcomes, a pattern for the expression, and one for the message of cel-go."""

    def explains(text: str, our: Answer, their: Answer) -> bool:
        return bool(
            (our.outcome, their.outcome) == (ours, theirs)
            and re.search(expression, text, re.DOTALL)
            and re.search(message, their.message)
        )

    return explains


def exception(name: str, expression: str) -> Explains:
    """A Python exception, and a pattern for the expression."""

    def explains(text: str, ours: Answer, theirs: Answer) -> bool:
        return bool(
            ours.outcome == "exception"
            and ours.message.startswith(name)
            and re.search(expression, text, re.DOTALL)
        )

    return explains


def carriage_return(text: str, ours: Answer, theirs: Answer) -> bool:
    return "\r" in text and (ours.outcome, theirs.outcome) == ("value", "value")


def duplicate_key(text: str, ours: Answer, theirs: Answer) -> bool:
    return theirs.outcome == "value" and "Duplicate key" in ours.message


def double_index(text: str, ours: Answer, theirs: Answer) -> bool:
    message = r"overload for _\[_\].*DoubleType'>\)|unsupported key type|list indices"
    return (ours.outcome, theirs.outcome) == ("error", "value") and bool(
        re.search(message, ours.message)
    )


def error_as_value(text: str, ours: Answer, theirs: Answer) -> bool:
    return theirs.outcome == "error" and "Python CELEvalError" in json.dumps(ours.value)


def python_type(text: str, ours: Answer, theirs: Answer) -> bool:
    return theirs.outcome == "value" and '["Python ' in json.dumps(ours.value)


MACRO = r"\.(all|exists|exists_one|map|filter)\s*\("
CONVERSION = r"\b(int|uint|double|string|bytes|bool|duration|timestamp)\b"

KNOWN = [
    # cel-go does something that is not in the specification.
    Known(
        "cel-go drops a pair of `!` or `-` without a look at the type",
        "!!(0)",
        outcomes("error", "value", r"!\s*\(*\s*!|-\s*\(*\s*-"),
    ),
    Known(
        "cel-go changes each line break in a string to a line feed (cel-spec#490)",
        "'''a\r\nb'''",
        carriage_return,
    ),
    Known(
        "cel-go accepts a key two times in a map (cel-go#1348)",
        "{'a': 1, 'a': 2}",
        duplicate_key,
    ),
    Known(
        "cel-go gives false for an order between NaN and another type (cel-go#1647)",
        "0.0 / 0.0 > 'a'",
        outcomes("error", "value", r"/.*[<>]|[<>].*/"),
    ),
    # cel-python gives a Python exception.
    Known(
        "CompiledRunner: a number with a leading zero is a SyntaxError",
        "007",
        exception("SyntaxError", r"(?<![\w.])0\d"),
    ),
    Known(
        "dyn() and has() without an argument are an IndexError",
        "dyn()",
        exception("IndexError", r"\b(dyn|has)\(\s*\)"),
    ),
    Known(
        "the text of an error with an empty list or map in it (#243)",
        "1 / ('' + [])",
        exception("IndexError('pop from empty list", r"\[\s*\]|\{\s*\}"),
    ),
    Known(
        "a macro with a wrong operand or wrong arguments (#194, #201, #234)",
        "1.0.map(x, x)",
        exception("", MACRO),
    ),
    Known(
        "CompiledRunner: a reserved word as a name is a SyntaxError",
        "dyn(break)",
        exception(
            "SyntaxError('invalid syntax'", r"\b(break|for|if|import|in|while)\b"
        ),
    ),
    Known(
        "InterpretedRunner: a conversion of infinity is an OverflowError",
        "int(1.0 / 0.0)",
        exception("OverflowError", CONVERSION),
    ),
    Known(
        "InterpretedRunner: a time zone that is not a string is an AssertionError",
        "duration('0s').getHours(true)",
        exception("AssertionError", r"\.get[A-Z]\w+\("),
    ),
    # cel-python accepts too much.
    Known(
        "InterpretedRunner: a function with a leading dot is not called (#229)",
        ".size([1])",
        lambda text, ours, theirs: bool(
            ours.outcome == "value" and re.search(r"(?<![\w)\]}'\"`])\.\w+\(", text)
        ),
    ),
    Known(
        "InterpretedRunner: an error is a value in a map (#230)",
        "{'a': 1 / 0}",
        error_as_value,
    ),
    Known(
        "a name with a leading dot in a macro finds the variable of the macro",
        "['a'].exists(y, .y == 'a')",
        outcomes("value", "error", MACRO + r".*[\s(,]\.[a-z]", "no such attribute"),
    ),
    Known(
        "a timestamp and a duration have no nanoseconds",
        "timestamp('9999-12-31T23:59:59.999999999Z') + duration('1ns')",
        outcomes("value", "error", message="timestamp overflow"),
    ),
    Known(
        "a number that is too large for a double is infinity",
        "1e400",
        outcomes("value", "syntax", message="invalid double literal"),
    ),
    Known(
        "a number can end with its decimal point",
        "1. == 1.0",
        outcomes("value", "syntax", r"\d\.(?!\d)", "no viable alternative"),
    ),
    Known(
        "an integer literal that is too large is not a syntax error",
        "false && 9223372036854775808 > 0",
        outcomes("value", "syntax", message="invalid u?int literal"),
    ),
    Known(
        "has() accepts an argument that is not a field",
        "has(1)",
        outcomes("value", "syntax", message=r"invalid argument to has\(\) macro"),
    ),
    Known(
        "a wrong escape or a line break in a string literal is accepted",
        r"'\x'",
        outcomes("value", "syntax", r"\\|\r", "token recognition|unescape"),
    ),
    Known(
        "a macro accepts a string as a list",
        "'a'.all(x, true)",
        outcomes("value", "error", MACRO, "expected iterable type"),
    ),
    Known(
        "size(null) is 0 (#201)",
        "size(null)",
        outcomes("value", "error", "size", "no such overload: size"),
    ),
    Known(
        "has() hides an error in its operand (#235)",
        "has({}.a.b)",
        outcomes("value", "error", r"\bhas\("),
    ),
    Known(
        "a string and bytes accept an index",
        "'a'[0]",
        outcomes("value", "error", r"['\"].*\[", "no such key"),
    ),
    Known(
        "a map accepts a key that is not an int, uint, bool or string",
        "{b'a': 1}",
        outcomes("value", "error", r"\{", "unhashable|unsupported key type"),
    ),
    Known(
        "int() accepts the smallest integer as a double",
        "int(-9223372036854775808.0)",
        outcomes("value", "error", r"\bint\(", "integer overflow"),
    ),
    Known(
        "a conversion accepts a type or a text that it must refuse (#228)",
        "int(true)",
        outcomes(
            "value", "error", CONVERSION, "type conversion|no such overload: [a-z]"
        ),
    ),
    Known(
        "an operator accepts operands of different types (#227, #231)",
        "0.0 * 0",
        outcomes("value", "error", message="no such overload"),
    ),
    Known(
        "CompiledRunner: an error of `&&` or `||` can be a value in a list or a call",
        "size([1 / 0 > 0 || false])",
        outcomes("value", "error", r"&&|\|\|"),
    ),
    # The value is different, or it is an error.
    Known(
        "an index that is a double is an error, also when it is an integer",
        "[1][0.0]",
        double_index,
    ),
    Known(
        "`-` and a number are one literal, also after an operator",
        "1 <- 9223372036854775808",
        outcomes("error", "value", r"-\s*9223372036854775808"),
    ),
    Known(
        "a field directly after a number is a syntax error",
        "has(0.a)",
        outcomes("syntax", "value", r"\d\.[a-z]"),
    ),
    Known(
        "CompiledRunner: has() with a field of a value that is not a map is an error",
        "has((0).a)",
        outcomes("error", "value", r"\bhas\("),
    ),
    Known(
        "the result of an arithmetic operator is a Python type",
        "'a' + 'b'",
        python_type,
    ),
    Known(
        "timestamp() does not accept an int",
        "timestamp(0)",
        outcomes("error", "value", r"timestamp\("),
    ),
    Known(
        "values of different types are an error, not unequal (#226)",
        "1 == 'a'",
        outcomes("error", "value", r"==|!=|in\b"),
    ),
    Known(
        "string() of a double has other text (#228)",
        "string(1.0)",
        outcomes("value", "value", r"string\("),
    ),
    Known(
        "a comparison of an int and a double is exact (#232)",
        "9223372036854775807 < 9223372036854775808.0",
        outcomes("value", "value", r"==|!=|<|>|\bin\b"),
    ),
]
