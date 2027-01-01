# SPDX-Copyright: Copyright (c) Capital One Services, LLC
# SPDX-License-Identifier: Apache-2.0
# Copyright 2020 Capital One Services, LLC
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
Test celpy package as a whole. Mostly, this means testing the ``__init__.py`` module
that defines the package.
"""

import json
from unittest.mock import Mock, call, sentinel

import pytest

import lark
import celpy


def test_json_to_cel():
    """GIVEN JSON doc; WHEN json_to_cel(); THEN expected conversions applied."""
    doc = [
        {"bool": True},
        {"numbers": [2.71828, 42]},
        {"null": None},
        {"string": 'embedded "quote"'},
    ]
    actual = celpy.json_to_cel(doc)
    expected = celpy.celtypes.ListType(
        [
            celpy.celtypes.MapType(
                {celpy.celtypes.StringType("bool"): celpy.celtypes.BoolType(True)}
            ),
            celpy.celtypes.MapType(
                {
                    celpy.celtypes.StringType("numbers"): celpy.celtypes.ListType(
                        [celpy.celtypes.DoubleType(2.71828), celpy.celtypes.IntType(42)]
                    )
                }
            ),
            celpy.celtypes.MapType({celpy.celtypes.StringType("null"): None}),
            celpy.celtypes.MapType(
                {
                    celpy.celtypes.StringType("string"): celpy.celtypes.StringType(
                        'embedded "quote"'
                    )
                }
            ),
        ]
    )
    assert actual == expected


def test_json_to_cel_unexpected():
    """GIVEN JSON doc with invalid type; WHEN json_to_cel(); THEN exception raised."""
    doc = {"bytes": b"Ynl0ZXM="}
    with pytest.raises(ValueError):
        actual = celpy.json_to_cel(doc)


def test_encoder():
    cel_obj = celpy.celtypes.MapType(
        {
            celpy.celtypes.StringType("bool"): celpy.celtypes.BoolType(True),
            celpy.celtypes.StringType("numbers"): celpy.celtypes.ListType(
                [celpy.celtypes.DoubleType(2.71828), celpy.celtypes.UintType(42)]
            ),
            celpy.celtypes.StringType("null"): None,
            celpy.celtypes.StringType("string"): celpy.celtypes.StringType(
                'embedded "quote"'
            ),
            celpy.celtypes.StringType("bytes"): celpy.celtypes.BytesType(
                bytes([0x62, 0x79, 0x74, 0x65, 0x73])
            ),
            celpy.celtypes.StringType("timestamp"): celpy.celtypes.TimestampType(
                "2009-02-13T23:31:30Z"
            ),
            celpy.celtypes.StringType("duration"): celpy.celtypes.DurationType("42s"),
        }
    )
    json_text = json.dumps(cel_obj, cls=celpy.CELJSONEncoder)
    assert (
        json_text == '{"bool": true, "numbers": [2.71828, 42], "null": null, '
        '"string": "embedded \\"quote\\"", "bytes": "Ynl0ZXM=", '
        '"timestamp": "2009-02-13T23:31:30Z", "duration": "42s"}'
    )


@pytest.mark.parametrize(
    "cel_value, expected",
    [
        (celpy.celtypes.IntType(-2**63), '"-9223372036854775808"'),
        (celpy.celtypes.IntType(-(2**53 + 1)), '"-9007199254740993"'),
        (celpy.celtypes.IntType(-2**53), '"-9007199254740992"'),
        (celpy.celtypes.IntType(-(2**53 - 1)), "-9007199254740991"),
        (celpy.celtypes.IntType(2**53 - 1), "9007199254740991"),
        (celpy.celtypes.IntType(2**53), '"9007199254740992"'),
        (celpy.celtypes.IntType(2**53 + 1), '"9007199254740993"'),
        (celpy.celtypes.IntType(2**63 - 1), '"9223372036854775807"'),
        (celpy.celtypes.UintType(2**53 - 1), "9007199254740991"),
        (celpy.celtypes.UintType(2**53), '"9007199254740992"'),
        (celpy.celtypes.UintType(2**53 + 1), '"9007199254740993"'),
        (celpy.celtypes.UintType(2**64 - 1), '"18446744073709551615"'),
    ],
)
def test_encoder_integer_range(cel_value, expected):
    assert json.dumps(cel_value, cls=celpy.CELJSONEncoder) == expected
    cel_obj = celpy.celtypes.MapType(
        {celpy.celtypes.StringType("numbers"): celpy.celtypes.ListType([cel_value])}
    )
    assert json.dumps(cel_obj, cls=celpy.CELJSONEncoder) == f'{{"numbers": [{expected}]}}'


def test_encoder_unknown():
    cel_obj = sentinel.no_json
    with pytest.raises(TypeError):
        json_text = json.dumps(cel_obj, cls=celpy.CELJSONEncoder)


def test_decoder():
    json_text = (
        '{"bool": 1, "numbers": [2.71828, 42], "null": null, '
        '"string": "embedded \\"quote\\"", "bytes": "Ynl0ZXM=", '
        '"timestamp": "2009-02-13T23:31:30Z", "duration": "42s"}'
    )
    cel_obj = json.loads(json_text, cls=celpy.CELJSONDecoder)
    assert cel_obj == celpy.celtypes.MapType(
        {
            celpy.celtypes.StringType("bool"): celpy.celtypes.IntType(1),
            celpy.celtypes.StringType("bytes"): celpy.celtypes.StringType("Ynl0ZXM="),
            celpy.celtypes.StringType("duration"): celpy.celtypes.StringType("42s"),
            celpy.celtypes.StringType("null"): None,
            celpy.celtypes.StringType("numbers"): celpy.celtypes.ListType(
                [celpy.celtypes.DoubleType(2.71828), celpy.celtypes.IntType(42)]
            ),
            celpy.celtypes.StringType("string"): celpy.celtypes.StringType(
                'embedded "quote"'
            ),
            celpy.celtypes.StringType("timestamp"): celpy.celtypes.StringType(
                "2009-02-13T23:31:30Z"
            ),
        }
    )


@pytest.fixture
def mock_environment(monkeypatch):
    environment = Mock(
        package=sentinel.Package,
        annotations={},
    )
    return environment


def test_interp_runner(mock_environment):
    """
    GIVEN Environment and AST and mocked Evaluator
    WHEN InterpretedRunner created and evaluated
    THEN Runner uses Environment, AST, and the mocked Evaluator
    """

    def a_function():
        return None

    functions = [a_function]
    ast = Mock(
        spec=lark.Tree,
        children=[
            lark.Token(type_="BOOL_LIT", value="true"),
        ],
        data="literal",
    )
    r = celpy.InterpretedRunner(mock_environment, ast, functions)
    result = r.evaluate({"variable": sentinel.variable})
    assert result == celpy.celtypes.BoolType(True)


@pytest.fixture
def mock_ast():
    # Reset the ClassVar CEL_PARSER.
    celpy.CELParser.CEL_PARSER = None
    parser = celpy.CELParser(tree_class=celpy.evaluation.TranspilerTree)

    source = "true"
    tree = parser.parse(source)
    return tree


def test_compiled_runner(mock_environment, mock_ast):
    """
    GIVEN Environment and AST and mocked Evaluator
    WHEN InterpretedRunner created and evaluated
    THEN Runner uses Environment, AST, and the mocked Evaluator
    """

    def a_function():
        return None

    functions = [a_function]
    r = celpy.CompiledRunner(mock_environment, mock_ast, functions)
    assert (
        r.tp.source_text.strip()
        == "CEL = celpy.evaluation.result(base_activation, lambda activation: celpy.celtypes.BoolType(True))"
    )
    result = r.evaluate({"variable": sentinel.variable})
    assert result == celpy.celtypes.BoolType(True)


@pytest.mark.parametrize(
    "runner_classes",
    [
        (celpy.InterpretedRunner, celpy.CompiledRunner),
        (celpy.CompiledRunner, celpy.InterpretedRunner),
    ],
)
def test_runner_classes_in_one_process(monkeypatch, runner_classes):
    """
    GIVEN Two Environments, one for each class of runner
    WHEN Each compiles and evaluates an expression
    THEN Each gets the class of tree its runner needs, whichever Environment was created first
    """
    monkeypatch.setattr(celpy.CELParser, "CEL_PARSER", None)
    environments = [celpy.Environment(runner_class=r) for r in runner_classes]

    for environment in environments:
        ast = environment.compile("1 + 2")
        assert type(ast) is environment.runner_class.tree_node_class
        assert environment.program(ast).evaluate({}) == celpy.celtypes.IntType(3)


@pytest.fixture
def mock_parser(monkeypatch):
    parser = Mock(parse=Mock(return_value=sentinel.AST))
    parser_class = Mock(return_value=parser)
    monkeypatch.setattr(celpy, "CELParser", parser_class)
    return parser_class


@pytest.fixture
def mock_runner(monkeypatch):
    runner = Mock()
    runner_class = Mock(return_value=runner)
    monkeypatch.setattr(celpy, "InterpretedRunner", runner_class)
    return runner_class


@pytest.fixture
def mock_activation(monkeypatch):
    activation = Mock()
    activation_class = Mock(return_value=activation)
    monkeypatch.setattr(celpy, "Activation", activation_class)
    return activation_class


def test_environment(mock_parser, mock_runner, mock_activation):
    e = celpy.Environment(
        sentinel.package, {sentinel.variable: celpy.celtypes.UintType}
    )
    ast = e.compile(sentinel.Source)
    assert ast == sentinel.AST
    assert mock_parser.return_value.parse.mock_calls == [call(sentinel.Source)]

    pgm = e.program(ast, functions=[sentinel.Function])
    assert pgm == mock_runner.return_value
    assert mock_runner.mock_calls == [call(e, sentinel.AST, [sentinel.Function])]
    assert e.annotations[sentinel.variable] == celpy.celtypes.UintType


@pytest.mark.parametrize("runner_class", [celpy.InterpretedRunner, celpy.CompiledRunner])
def test_int_and_uint_string_conversions_strict_base10(runner_class):
    env = celpy.Environment(runner_class=runner_class)
    for expr in (
        "int('0x10')",
        "int('-0x10')",
        "int('0X10')",
        "int('-0X10')",
        "int('1_000')",
        "int(' 5 ')",
        "int('5\\n')",
        "int('٢')",
        "int('')",
        "int('-')",
        "int('+')",
        "uint('0x10')",
        "uint('0X10')",
        "uint('-0x10')",
        "uint('1_0')",
        "uint(' 5 ')",
        "uint('5\\n')",
        "uint('+5')",
        "uint('-1')",
        "uint('٢')",
        "uint('')",
    ):
        prog = env.program(env.compile(expr))
        with pytest.raises(celpy.CELEvalError):
            prog.evaluate({})
    assert env.program(env.compile("0x10")).evaluate({}) == celpy.celtypes.IntType(16)
    assert env.program(env.compile("-0x10")).evaluate({}) == celpy.celtypes.IntType(-16)
    assert env.program(env.compile("0x10u")).evaluate({}) == celpy.celtypes.UintType(16)
    assert env.program(env.compile("0x10U")).evaluate({}) == celpy.celtypes.UintType(16)
    assert env.program(env.compile("42u")).evaluate({}) == celpy.celtypes.UintType(42)
    assert env.program(env.compile("int('42')")).evaluate({}) == celpy.celtypes.IntType(42)
    assert env.program(env.compile("int('-42')")).evaluate({}) == celpy.celtypes.IntType(-42)
    assert env.program(env.compile("int('+5')")).evaluate({}) == celpy.celtypes.IntType(5)
    assert env.program(env.compile("uint('42')")).evaluate({}) == celpy.celtypes.UintType(42)

    # OLD DESIGN
    # act = e.activation()
    # assert act == mock_activation.return_value
    # expected = {
    #     sentinel.variable: celtypes.UintType,
    # }
    # TESTS Activation, doesn't really belong here
    # expected.update(celpy.googleapis)
    # assert mock_activation.mock_calls == [
    #     call(
    #         annotations=expected,
    #         package=sentinel.package
    #     )
    # ]
