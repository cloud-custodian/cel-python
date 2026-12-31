@conformance
Feature: lists_ext
         Tests for the lists extension library.


# slice -- slice: since version 0

@wip
Scenario: slice/sublist

    When CEL expression '[1, 2, 3, 4].slice(1, 3) == [2, 3]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: slice/full

    When CEL expression '[1, 2, 3, 4].slice(0, 4) == [1, 2, 3, 4]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: slice/empty_start

    When CEL expression '[1, 2, 3, 4].slice(0, 0) == []' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: slice/empty_middle

    When CEL expression '[1, 2, 3, 4].slice(2, 2) == []' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: slice/empty_end

    When CEL expression '[1, 2, 3, 4].slice(4, 4) == []' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: slice/start_greater_than_end

    When CEL expression '[1, 2, 3, 4].slice(3, 1)' is evaluated
    Then eval_error is 'invalid_argument'

@wip
Scenario: slice/end_greater_than_length

    When CEL expression '[1, 2, 3, 4].slice(1, 5)' is evaluated
    Then eval_error is 'invalid_argument'

@wip
Scenario: slice/negative_start_index

    When CEL expression '[1, 2, 3, 4].slice(-1, 2)' is evaluated
    Then eval_error is 'invalid_argument'

@wip
Scenario: slice/negative_end_index

    When CEL expression '[1, 2, 3, 4].slice(1, -1)' is evaluated
    Then eval_error is 'invalid_argument'


# flatten -- flatten: since version 1

@wip
Scenario: flatten/default_depth

    When CEL expression '[1, [2, 3], [4]].flatten() == [1, 2, 3, 4]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: flatten/default_depth_nested

    When CEL expression '[1, [2, [3, 4]]].flatten() == [1, 2, [3, 4]]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: flatten/empty_sublists

    When CEL expression '[1, 2, [], [], [3, 4]].flatten() == [1, 2, 3, 4]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: flatten/depth_two

    When CEL expression '[1, [2, [3, [4]]]].flatten(2) == [1, 2, 3, [4]]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: flatten/depth_zero

    When CEL expression '[1, [2, 3]].flatten(0) == [1, [2, 3]]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: flatten/empty_list

    When CEL expression 'dyn([]).flatten() == []' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: flatten/already_flat

    When CEL expression 'dyn([1, 2, 3]).flatten() == [1, 2, 3]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: flatten/negative_depth

    When CEL expression '[1, [2, 3]].flatten(-1)' is evaluated
    Then eval_error is 'invalid_argument'


# distinct -- distinct: since version 2

@wip
Scenario: distinct/ints

    When CEL expression '[1, 2, 2, 3, 3, 3].distinct() == [1, 2, 3]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: distinct/strings

    When CEL expression '["b", "b", "c", "a", "c"].distinct() == ["b", "c", "a"]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: distinct/heterogeneous

    When CEL expression '[1, "b", 2, "b"].distinct() == [1, "b", 2]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: distinct/empty

    When CEL expression '[].distinct() == []' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: distinct/single_element

    When CEL expression '[1].distinct() == [1]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: distinct/uints

    When CEL expression '[2u, 5u, 100u, 1u, 1u, 5u].distinct() == [2u, 5u, 100u, 1u]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: distinct/bools

    When CEL expression '[false, true, true, false].distinct() == [false, true]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)


# range -- lists.range: since version 2

@wip
Scenario: range/positive

    When CEL expression 'lists.range(5) == [0, 1, 2, 3, 4]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: range/zero

    When CEL expression 'lists.range(0) == []' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: range/single

    When CEL expression 'lists.range(1) == [0]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: range/negative_error

    When CEL expression 'lists.range(-1)' is evaluated
    Then eval_error is 'invalid_argument'

@wip
Scenario: range/limit_exceeded_error

    When CEL expression 'lists.range(1000001)' is evaluated
    Then eval_error is 'invalid_argument'


# reverse -- reverse: since version 2

@wip
Scenario: reverse/integers

    When CEL expression '[5, 3, 1, 2].reverse() == [2, 1, 3, 5]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: reverse/strings

    When CEL expression '["are", "you", "as", "bored"].reverse() == ["bored", "as", "you", "are"]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: reverse/empty

    When CEL expression '[].reverse() == []' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: reverse/single

    When CEL expression '[1].reverse() == [1]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: reverse/double_reverse

    When CEL expression '[false, true, true].reverse().reverse() == [false, true, true]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)


# sort -- sort: since version 2

@wip
Scenario: sort/integers

    When CEL expression '[3, 2, 1].sort() == [1, 2, 3]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: sort/uints

    When CEL expression '[42u, 3u, 1337u].sort() == [3u, 42u, 1337u]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: sort/doubles

    When CEL expression '[1.0, -1.5, 2.0].sort() == [-1.5, 1.0, 2.0]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: sort/strings

    When CEL expression '["b", "c", "a"].sort() == ["a", "b", "c"]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: sort/bytes

    When CEL expression '[b"d", b"a", b"aa"].sort() == [b"a", b"aa", b"d"]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: sort/bools

    When CEL expression '[true, false, true].sort() == [false, true, true]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: sort/durations

    When CEL expression "[duration('1m'), duration('2s'), duration('3h')].sort() == [duration('2s'), duration('1m'), duration('3h')]" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: sort/timestamps

    When CEL expression "[timestamp('2024-01-03T00:00:00Z'), timestamp('2024-01-01T00:00:00Z')].sort() == [timestamp('2024-01-01T00:00:00Z'), timestamp('2024-01-03T00:00:00Z')]" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: sort/empty

    When CEL expression '[].sort() == []' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: sort/single

    When CEL expression '[1].sort() == [1]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: sort/mixed_types_error

    When CEL expression '[1, "b"].sort()' is evaluated
    Then eval_error is 'invalid_argument'

@wip
Scenario: sort/incomparable_type_error

    When CEL expression 'dyn([[1, 2, 3]]).sort()' is evaluated
    Then eval_error is 'invalid_argument'


# sortBy -- sortBy: since version 2

@wip
Scenario: sortBy/number_key

    When CEL expression '[-3, 1, -5, -2, 4].sortBy(e, -(e * e)) == [-5, 4, -3, -2, 1]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: sortBy/identity_key

    When CEL expression '[1, 2, 3].sortBy(e, -e) == [3, 2, 1]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: sortBy/string_key

    When CEL expression '["a", "c", "b", "first"].sortBy(e, e == "first" ? "" : e) == ["first", "a", "b", "c"]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: sortBy/empty

    When CEL expression '[].sortBy(e, e) == []' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: sortBy/single

    When CEL expression '["a"].sortBy(e, e) == ["a"]' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: sortBy/mixed_key_types_error

    When CEL expression '[[1], ["a"]].sortBy(e, e[0])' is evaluated
    Then eval_error is 'invalid_argument'

