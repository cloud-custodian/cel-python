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
Compare both runners with cel-go, on expressions that hypothesis makes.

See ``fuzz/README.rst``. The name of this file does not start with ``test_``, so that **pytest**
without arguments does not collect it. It needs hypothesis and Go.
"""

import base64
import json
import logging
import os
import subprocess
from collections.abc import Iterator
from pathlib import Path
from typing import Any

import pytest
from expressions import expressions, from_features, literals
from hypothesis import HealthCheck, given, settings
from known_differences import KNOWN, Answer, Known

import celpy
from celpy import celtypes
from celpy.celparser import CELParseError, CELParser
from celpy.evaluation import CELEvalError

HERE = Path(__file__).parent
RUNNERS = (celpy.InterpretedRunner, celpy.CompiledRunner)
TESTS = from_features(HERE.parent / "features")

EXAMPLES = os.environ.get("CEL_FUZZ_EXAMPLES")
SETTINGS = settings(
    max_examples=int(EXAMPLES or 1000),
    # Without CEL_FUZZ_EXAMPLES, each run has the same expressions.
    derandomize=EXAMPLES is None,
    database=None,
    deadline=None,
    suppress_health_check=[HealthCheck.too_slow],
)


class CelGo:
    """The ``cel_go`` program. It answers one line for each line that it reads."""

    def __init__(self, program: Path) -> None:
        self.process = subprocess.Popen(
            [program], stdin=subprocess.PIPE, stdout=subprocess.PIPE, encoding="utf_8"
        )

    def evaluate(self, expression: str) -> Answer:
        assert self.process.stdin and self.process.stdout
        self.process.stdin.write(json.dumps(expression) + "\n")
        self.process.stdin.flush()
        found = json.loads(self.process.stdout.readline())
        return Answer(
            found["outcome"], normal(found.get("value")), found.get("message", "")
        )


@pytest.fixture(scope="session")
def cel_go(tmp_path_factory: pytest.TempPathFactory) -> Iterator[CelGo]:
    program = tmp_path_factory.mktemp("cel_go") / "cel_go"
    subprocess.run(["go", "build", "-o", program, "."], cwd=HERE / "cel_go", check=True)
    logging.disable(logging.CRITICAL)
    cel_go = CelGo(program)
    yield cel_go
    cel_go.process.communicate()
    logging.disable(logging.NOTSET)


def encode(value: Any) -> list[Any]:
    """The type and the content of a value, as ``encode()`` in ``cel_go/main.go`` gives it."""
    if value is None:
        return ["null_type", None]
    if isinstance(value, type):
        name = {
            "BoolType": "bool",
            "BytesType": "bytes",
            "DoubleType": "double",
            "DurationType": "google.protobuf.Duration",
            "IntType": "int",
            "ListType": "list",
            "MapType": "map",
            "NoneType": "null_type",
            "StringType": "string",
            "TimestampType": "google.protobuf.Timestamp",
            "TypeType": "type",
            "UintType": "uint",
        }.get(value.__name__, value.__name__)
        return ["type", name]
    if isinstance(value, celtypes.BoolType):
        return ["bool", bool(value)]
    if isinstance(value, celtypes.IntType):
        return ["int", str(int(value))]
    if isinstance(value, celtypes.UintType):
        return ["uint", str(int(value))]
    if isinstance(value, celtypes.DoubleType):
        return ["double", float(value)]
    if isinstance(value, celtypes.StringType):
        return ["string", str(value)]
    if isinstance(value, celtypes.BytesType):
        return ["bytes", base64.b64encode(value).decode()]
    if isinstance(value, celtypes.DurationType):
        seconds = value.days * 86_400 + value.seconds
        return ["duration", str(seconds * 1_000_000 + value.microseconds)]
    if isinstance(value, celtypes.TimestampType):
        since = value - celtypes.TimestampType("1970-01-01T00:00:00Z")
        return ["timestamp", encode(since)[1]]
    if isinstance(value, celtypes.ListType):
        return ["list", [encode(item) for item in value]]
    if isinstance(value, celtypes.MapType):
        return ["map", [[encode(key), encode(item)] for key, item in value.items()]]
    # A Python value that is not one of the CEL types.
    return [f"Python {type(value).__name__}", repr(value)]


def normal(value: Any) -> Any:
    """An encoded value with its doubles as text of one form, and its map entries in one order."""
    if value is None:
        return None
    kind, content = value
    if kind == "double":
        return [kind, repr(float(content))]
    if kind == "list":
        return [kind, [normal(item) for item in content]]
    if kind == "map":
        pairs = [[normal(key), normal(item)] for key, item in content]
        return [kind, sorted(pairs, key=json.dumps)]
    return value


PARSERS: dict[type[celpy.Runner], Any] = {}


def evaluate(runner_class: type[celpy.Runner], expression: str) -> Answer:
    # Each runner needs its own class of tree, and the parser is shared.
    CELParser.CEL_PARSER = PARSERS.get(runner_class)
    env = celpy.Environment(runner_class=runner_class)
    PARSERS[runner_class] = CELParser.CEL_PARSER
    try:
        value = env.program(env.compile(expression)).evaluate({})
    except CELParseError as ex:
        return Answer("syntax", message=str(ex.args[0]))
    except CELEvalError as ex:
        return Answer("error", message=repr(ex.args))
    except Exception as ex:  # noqa: BLE001
        # A caller that handles the two exceptions of celpy does not expect this one.
        return Answer("exception", message=repr(ex))
    return Answer("value", normal(encode(value)))


def is_same(ours: Answer, theirs: Answer) -> bool:
    """
    An error of the parser and an error of the evaluation are the same here.
    The two implementations do not find each problem at the same time.
    """
    if theirs.outcome == "value":
        return (ours.outcome, ours.value) == (theirs.outcome, theirs.value)
    return ours.outcome in ("syntax", "error")


def differences(
    cel_go: CelGo, expression: str
) -> Iterator[tuple[type[celpy.Runner], Answer, Answer]]:
    theirs = cel_go.evaluate(expression)
    for runner_class in RUNNERS:
        ours = evaluate(runner_class, expression)
        if not is_same(ours, theirs):
            yield runner_class, ours, theirs


def check(cel_go: CelGo, expression: str) -> None:
    for runner_class, ours, theirs in differences(cel_go, expression):
        if not any(known.explains(expression, ours, theirs) for known in KNOWN):
            pytest.fail(
                f"{expression}\n  {runner_class.__name__}: {ours}\n  cel-go: {theirs}"
            )


@SETTINGS
@given(expression=literals())
def test_literals(cel_go: CelGo, expression: str) -> None:
    check(cel_go, expression)


@SETTINGS
@given(expression=expressions(TESTS))
def test_expressions(cel_go: CelGo, expression: str) -> None:
    check(cel_go, expression)


@pytest.mark.parametrize("known", KNOWN, ids=lambda known: known.reason)
def test_known_difference_is_still_there(cel_go: CelGo, known: Known) -> None:
    """When this fails, the difference is gone. Remove it from ``known_differences.py``."""
    found = [(ours, theirs) for _, ours, theirs in differences(cel_go, known.example)]
    assert found
    assert all(known.explains(known.example, *pair) for pair in found)
