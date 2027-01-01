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
CEL expressions for hypothesis, made from the conformance tests.

A conformance test is valid and has a meaning. This module joins the expressions of the tests,
and changes some of their tokens. Most of the results are almost valid: that is where two
implementations differ. A random sentence of the grammar nearly always stops at the first operator,
because its operands have the wrong types.
"""

import ast
import re
from pathlib import Path

from hypothesis import strategies as st

TOKEN = re.compile(
    r"""[bBrR]{0,2}(?:'{3}.*?'{3}|"{3}.*?"{3}|'(?:\\.|[^'\\\n])*'|"(?:\\.|[^"\\\n])*")"""
    r"""|`[^`]*`|0x[0-9a-fA-F]+[uU]?|(?:\d+\.\d*|\.\d+|\d+)(?:[eE][+-]?\d+)?[uU]?"""
    r"""|\w+|&&|\|\||[<>=!]=|\s+|.""",
    re.DOTALL,
)

# These need protobuf messages that only the conformance tests have.
NEEDS_MESSAGES = re.compile(
    r"TestAllTypes|google\.protobuf|cel\.expr|cel\.block|cel\.@"
)

# Numbers at the limits of their types, and text that a parser can read in the wrong way.
VALUES = [
    "0",
    "-0",
    "1",
    "-1",
    "2",
    "007",
    "0x10",
    "-0x10",
    "9223372036854775807",
    "-9223372036854775808",
    "9223372036854775808",
    "0u",
    "1u",
    "0xFFu",
    "18446744073709551615u",
    "18446744073709551616u",
    "0.0",
    "-0.0",
    "1.0",
    ".5",
    "1.5",
    "1e3",
    "1e-7",
    "1e400",
    "9.3e18",
    "9007199254740993",
    "9007199254740993.0",
    "(0.0/0.0)",
    "(1.0/0.0)",
    "(-1.0/0.0)",
    "(1/0)",
    "null",
    "true",
    "false",
    "undeclared",
    "''",
    "'a'",
    "'é😀'",
    "b''",
    "b'a'",
    "b'\\xff'",
    "'\\x00'",
    "'\\''",
    "'\\\\'",
    "'\\d'",
    "'\\400'",
    "r'\\d'",
    "[]",
    "[1]",
    "[1,2u,3.0]",
    "['a']",
    "{}",
    "{'a':1}",
    "{1:'a'}",
    "{1u:2}",
    "{true:1}",
    "{'a':null}",
    "int",
    "string",
    "type(1)",
    "type(int)",
    "timestamp('2024-02-29T23:59:59.123456Z')",
    "timestamp('0001-01-01T00:00:00Z')",
    "timestamp(0)",
    "duration('1.5s')",
    "duration('-1ns')",
    "duration('0s')",
]

OPERATORS = [
    "+",
    "-",
    "*",
    "/",
    "%",
    "==",
    "!=",
    "<",
    "<=",
    ">",
    ">=",
    "in",
    "&&",
    "||",
]

CALLS = [
    "size({0})",
    "type({0})",
    "int({0})",
    "uint({0})",
    "double({0})",
    "string({0})",
    "bytes({0})",
    "bool({0})",
    "dyn({0})",
    "duration({0})",
    "timestamp({0})",
    "has({0}.a)",
    "-{0}",
    "!{0}",
    "--{0}",
    "!!{0}",
    "[{0}]",
    "[{0},{1}]",
    "{{{0}:{1}}}",
    "{{'k':{0}}}.k",
    "{0}[{1}]",
    "{0}.a",
    "{0}?{1}:{2}",
    "({0}).size()",
    "{0}.contains({1})",
    "{0}.startsWith({1})",
    "{0}.endsWith({1})",
    "{0}.matches({1})",
    "{0}.map(x,x)",
    "{0}.map(x,{1},x)",
    "[{0},{1}].map(x,x)",
    "{0}.filter(x,{1})",
    "[{0},{1}].filter(x,x=={2})",
    "{0}.all(x,{1})",
    "[{0},{1}].all(x,x)",
    "{0}.exists(x,{1})",
    "[{0},{1}].exists(x,x)",
    "{0}.exists_one(x,{1})",
    "[{0},{1}].exists_one(x,x=={2})",
    "{0}.getSeconds()",
    "{0}.getHours({1})",
]


def from_features(features: Path) -> list[str]:
    """The expressions of the conformance tests, from the ``.feature`` files."""
    found: dict[str, None] = {}
    for feature in sorted(features.glob("*.feature")):
        text = feature.read_text(encoding="utf_8")
        if not text.startswith("@conformance"):
            continue
        for source in re.findall(
            r"^\s*When CEL expression (.*) is evaluated$", text, re.MULTILINE
        ):
            expression = ast.literal_eval(source)
            if len(expression) < 160 and not NEEDS_MESSAGES.search(expression):
                found[expression] = None
    return list(found)


@st.composite
def literals(draw: st.DrawFn) -> str:
    """A string or bytes literal. Its escapes follow the ``ESCAPE`` rule, or almost do."""
    hex_digits = "0123456789abcdefABCDEF"
    code_points = (0x41, 0xE9, 0xD7FF, 0xD800, 0xDFFF, 0xE000, 0x1F62C, 0x10FFFF)
    escape = st.one_of(
        st.sampled_from("abfnrtv\\?\"'`"),
        st.characters(max_codepoint=0x17F),
        st.text("0123456789", min_size=1, max_size=4),
        st.builds(
            "{}{}".format, st.sampled_from("xX"), st.text(hex_digits, max_size=3)
        ),
        st.builds("u{}".format, st.text(hex_digits, min_size=3, max_size=5)),
        st.builds("u{:04x}".format, st.sampled_from(code_points[:-2])),
        st.builds("U{:08x}".format, st.sampled_from((*code_points, 0x110000))),
    ).map("\\{}".format)
    plain = st.sampled_from(("a", "é", "😀", " ", "'", '"', "\n", "\r", "\r\n"))
    prefix = draw(st.sampled_from(("", "", "r", "R", "b", "B", "br", "bR")))
    quote = draw(st.sampled_from(("'", '"', "'''", '"""')))
    body = "".join(draw(st.lists(escape | plain, max_size=4)))
    return f"{prefix}{quote}{body}{quote}"


def expressions(tests: list[str]) -> st.SearchStrategy[str]:
    """Values and conformance tests, joined by operators and calls, some with changed tokens."""
    tokens = sorted({t for test in tests for t in TOKEN.findall(test) if len(t) < 30})
    value = st.sampled_from(VALUES)
    leaf = st.one_of(
        value, value.map("dyn({})".format), st.sampled_from(tests), literals()
    )

    def join(inner: st.SearchStrategy[str]) -> st.SearchStrategy[str]:
        operand = inner.map(
            lambda text: text if re.fullmatch(r"\w+|'[^']*'", text) else f"({text})"
        )
        return st.builds(
            "{} {} {}".format, operand, st.sampled_from(OPERATORS), operand
        ) | st.builds(str.format, st.sampled_from(CALLS), operand, operand, operand)

    joined = st.recursive(leaf, join, max_leaves=4)

    @st.composite
    def changed(draw: st.DrawFn) -> str:
        parts = TOKEN.findall(draw(st.sampled_from(tests) | joined))
        for _ in range(draw(st.integers(1, 2))):
            at = draw(st.integers(0, max(len(parts) - 1, 0)))
            new = draw(st.sampled_from(tokens) | value)
            change = draw(st.sampled_from(("replace", "delete", "insert", "swap")))
            if change == "replace":
                parts[at : at + 1] = [new]
            elif change == "delete":
                del parts[at : at + 1]
            elif change == "insert":
                parts.insert(at, new)
            else:
                parts[at : at + 2] = reversed(parts[at : at + 2])
        return "".join(parts)

    return joined | changed()
