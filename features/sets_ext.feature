@conformance
Feature: sets_ext
         Tests for the sets extension library.


# contains -- sets.contains: since version 0

@wip
Scenario: contains/empty_empty

    When CEL expression 'sets.contains([], [])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/nonempty_empty

    When CEL expression 'sets.contains([1], [])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/empty_nonempty

    When CEL expression '!sets.contains([], [1])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/single_equal

    When CEL expression 'sets.contains([1], [1])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/single_not_equal

    When CEL expression '!sets.contains([1], [2])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/duplicates_in_sublist

    When CEL expression 'sets.contains([1], [1, 1])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/duplicates_in_list

    When CEL expression 'sets.contains([1, 1], [1])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/subset

    When CEL expression 'sets.contains([1, 2, 3, 4], [2, 3])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/not_subset

    When CEL expression '!sets.contains([1, 2], [2, 3])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/superset_not_contained

    When CEL expression '!sets.contains([1], [1, 2])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/heterogeneous_numeric

    When CEL expression 'sets.contains([1, 2.0, 3u], [1.0, 2u, 3])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/heterogeneous_numeric_duplicates

    When CEL expression 'sets.contains([1, 2], [2u, 2.0])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/heterogeneous_numeric_fractional_false

    When CEL expression '!sets.contains([1], [1.1, 1u])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/numeric_negatives

    When CEL expression 'sets.contains([-1, -9223372036854775808], [-1.0, -9223372036854775808])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/numeric_negatives_and_uint_false

    When CEL expression '!sets.contains([18446744073709551615u, 0u, 1], [-1, -9223372036854775808])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/numeric_uint64_max

    When CEL expression 'sets.contains([18446744073709551615u, 0u], [18446744073709551615u])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/numeric_uint64_max_false

    When CEL expression '!sets.contains([-1, 9223372036854775807, 18446744073709590000.0], [18446744073709551615u])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/double_nan_false

    When CEL expression "!sets.contains([double('NaN')], [double('NaN')])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/double_inf

    When CEL expression "sets.contains([double('Infinity'), double('-Infinity')], [double('Infinity')])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/double_inf_false

    When CEL expression "!sets.contains([double('Infinity'), 9223372036854775807, 18446744073709551615u], [double('-Infinity')])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/heterogeneous_types_true

    When CEL expression "sets.contains([1, '1'], [1])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/heterogeneous_types_false

    When CEL expression "!sets.contains([1], ['1', 1])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/strings

    When CEL expression "sets.contains(['a', 'b', 'c'], ['b', 'a'])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/strings_false

    When CEL expression "!sets.contains(['a', 'b'], ['b', 'c'])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/bools

    When CEL expression 'sets.contains([true, false], [false])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/bytes

    When CEL expression "sets.contains([b'a', b'b'], [b'b'])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/nested_lists

    When CEL expression 'sets.contains([[1], [2, 3]], [[2, 3.0]])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/nested_lists_false

    When CEL expression '!sets.contains([[1], [2], [3]], [[2, 3]])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/maps

    When CEL expression "sets.contains([{'a': 'b'}, {'c': 'd'}], [{'a': 'b'}])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/maps_heterogeneous_numeric

    When CEL expression 'sets.contains([{1: 1}], [{1: 1u}, {1: 1.0}])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/maps_heterogeneous_keys

    When CEL expression "sets.contains([{'a': 1, 1: 2, 2u: 3, true: 4}, {'b': 5}], [{true: 4, 2u: 3.0, 1: 2u, 'a': 1.0}])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/maps_heterogeneous_keys_false

    When CEL expression "!sets.contains([{'a': 1, 1: 2}], [{'a': 1, '1': 2}])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/maps_false

    When CEL expression "!sets.contains([{'a': 'b'}], [{'a': 'b'}, {'c': 'd'}])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/proto_wrappers

    Given container is 'cel.expr.conformance.proto3'
    When CEL expression 'sets.contains([TestAllTypes{single_int64_wrapper: 1}.single_int64_wrapper, TestAllTypes{}.single_int64_wrapper], [1, null])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/proto_wrappers_messages

    Given container is 'cel.expr.conformance.proto3'
    When CEL expression 'sets.contains([google.protobuf.Int64Value{value: 1}, google.protobuf.Int64Value{}], [1u, 0.0])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/proto_wrappers_null_not_default_false

    Given container is 'cel.expr.conformance.proto3'
    When CEL expression '!sets.contains([TestAllTypes{}.single_int64_wrapper], [0])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/proto_messages

    Given container is 'cel.expr.conformance.proto3'
    When CEL expression 'sets.contains([TestAllTypes{single_int64: 1, single_uint64: 2u}, TestAllTypes{single_int64: 3}], [TestAllTypes{single_int64: 1, single_uint64: 2u}])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: contains/proto_messages_false

    Given container is 'cel.expr.conformance.proto3'
    When CEL expression '!sets.contains([TestAllTypes{single_int64: 1, single_uint64: 2u}], [TestAllTypes{single_int64: 2, single_uint64: 3u}])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)


# equivalent -- sets.equivalent: since version 0

@wip
Scenario: equivalent/empty_empty

    When CEL expression 'sets.equivalent([], [])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/nonempty_empty

    When CEL expression '!sets.equivalent([1], [])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/empty_nonempty

    When CEL expression '!sets.equivalent([], [1])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/single_equal

    When CEL expression 'sets.equivalent([1], [1])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/single_not_equal

    When CEL expression '!sets.equivalent([1], [2])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/duplicates_right

    When CEL expression 'sets.equivalent([1], [1, 1])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/duplicates_left

    When CEL expression 'sets.equivalent([1, 1], [1])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/duplicates_both_reordered

    When CEL expression 'sets.equivalent([1, 1, 2], [2, 2, 1])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/strict_superset_left

    When CEL expression '!sets.equivalent([2, 1], [1])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/strict_subset_left

    When CEL expression '!sets.equivalent([1], [1, 2])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/heterogeneous_numeric_single

    When CEL expression 'sets.equivalent([1], [1u, 1.0])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/heterogeneous_numeric_reordered

    When CEL expression 'sets.equivalent([1, 2, 3], [3u, 2.0, 1])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/heterogeneous_numeric_missing_element

    When CEL expression '!sets.equivalent([1, 2], [2u, 2, 2.0])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/heterogeneous_numeric_fractional_false

    When CEL expression '!sets.equivalent([1, 2], [1u, 2, 2.3])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/numeric_negatives

    When CEL expression 'sets.equivalent([-1, -9223372036854775808], [-9223372036854775808, -1.0])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/numeric_negatives_and_uint_false

    When CEL expression '!sets.equivalent([-1, -1.0], [18446744073709551615u])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/numeric_uint64_max

    When CEL expression 'sets.equivalent([18446744073709551615u], [18446744073709551615u, 18446744073709551615u])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/numeric_uint64_max_false

    When CEL expression '!sets.equivalent([18446744073709551615u], [-1, 9223372036854775807, 18446744073709590000.0])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/double_nan_false

    When CEL expression "!sets.equivalent([double('NaN')], [double('NaN')])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/double_inf

    When CEL expression "sets.equivalent([double('Infinity'), double('-Infinity')], [double('-Infinity'), double('Infinity')])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/double_inf_false

    When CEL expression "!sets.equivalent([double('Infinity')], [double('-Infinity')])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/strings

    When CEL expression "sets.equivalent(['foo', 'bar'], ['bar', 'foo'])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/strings_false

    When CEL expression "!sets.equivalent(['foo'], ['bar'])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/bools

    When CEL expression 'sets.equivalent([false, true], [true, false])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/bools_false

    When CEL expression '!sets.equivalent([true], [false])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/bytes

    When CEL expression "sets.equivalent([b'foo', b'bar'], [b'bar', b'foo'])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/nulls

    When CEL expression 'sets.equivalent([null], [null, null])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/durations

    When CEL expression "sets.equivalent([duration('0s'), duration('1s')], [duration('1s'), duration('0s')])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/timestamps

    When CEL expression "sets.equivalent([timestamp('1970-01-01T00:00:00Z'), timestamp('1970-01-01T00:00:01Z')], [timestamp('1970-01-01T00:00:01Z'), timestamp('1970-01-01T00:00:00Z')])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/nested_lists

    When CEL expression 'sets.equivalent([[1.0], [2, 3]], [[1], [2, 3.0]])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/nested_lists_order_matters

    When CEL expression '!sets.equivalent([[false, true]], [[true, false]])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/maps

    When CEL expression "sets.equivalent([{'foo': true, 'bar': false}], [{'bar': false, 'foo': true}])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/maps_heterogeneous_numeric

    When CEL expression 'sets.equivalent([{1: 1}], [{1: 1u}, {1: 1.0}])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/maps_heterogeneous_keys

    When CEL expression "sets.equivalent([{'a': 1, 1: 2, 2u: 3, true: 4}], [{true: 4, 2u: 3.0, 1: 2u, 'a': 1.0}])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/maps_heterogeneous_keys_false

    When CEL expression "!sets.equivalent([{'a': 1, 1: 2}], [{'a': 1, '1': 2}])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/proto_wrappers

    Given container is 'cel.expr.conformance.proto3'
    When CEL expression 'sets.equivalent([TestAllTypes{single_int64_wrapper: 1}.single_int64_wrapper, TestAllTypes{}.single_int64_wrapper], [null, 1u, 1.0])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/proto_wrappers_messages

    Given container is 'cel.expr.conformance.proto3'
    When CEL expression 'sets.equivalent([google.protobuf.Int64Value{value: 1}, google.protobuf.Int64Value{}], [0, 1.0])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/proto_wrappers_null_not_default_false

    Given container is 'cel.expr.conformance.proto3'
    When CEL expression '!sets.equivalent([TestAllTypes{}.single_int64_wrapper], [0])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/proto_messages

    Given container is 'cel.expr.conformance.proto3'
    When CEL expression 'sets.equivalent([TestAllTypes{single_int64: 1, single_uint64: 2u}, TestAllTypes{single_int64: 1, single_uint64: 2u}], [TestAllTypes{single_int64: 1, single_uint64: 2u}])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: equivalent/proto_messages_false

    Given container is 'cel.expr.conformance.proto3'
    When CEL expression '!sets.equivalent([TestAllTypes{single_int64: 1, single_uint64: 2u}], [TestAllTypes{single_int64: 2, single_uint64: 3u}])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)


# intersects -- sets.intersects: since version 0

@wip
Scenario: intersects/empty_empty

    When CEL expression '!sets.intersects([], [])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/nonempty_empty

    When CEL expression '!sets.intersects([1], [])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/empty_nonempty

    When CEL expression '!sets.intersects([], [1])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/single_equal

    When CEL expression 'sets.intersects([1], [1])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/single_not_equal

    When CEL expression '!sets.intersects([1], [2])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/duplicates_right

    When CEL expression 'sets.intersects([1], [1, 1])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/duplicates_left

    When CEL expression 'sets.intersects([1, 1], [1])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/overlap

    When CEL expression 'sets.intersects([1], [1, 2])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/disjoint

    When CEL expression '!sets.intersects([1, 3], [2, 4])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/heterogeneous_numeric

    When CEL expression 'sets.intersects([1], [1.0, 2])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/heterogeneous_numeric_multiple

    When CEL expression 'sets.intersects([1, 2], [2u, 2, 2.0])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/heterogeneous_numeric_with_fractional

    When CEL expression 'sets.intersects([1, 2], [1u, 2, 2.3])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/heterogeneous_numeric_false

    When CEL expression '!sets.intersects([1], [1.1, 2u])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/numeric_negatives

    When CEL expression 'sets.intersects([-1, -9223372036854775808], [-1.0, 1])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/numeric_negatives_and_uint_false

    When CEL expression '!sets.intersects([-1, -9223372036854775808], [18446744073709551615u, 0u, 1])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/numeric_uint64_max

    When CEL expression 'sets.intersects([18446744073709551615u], [0u, 18446744073709551615u])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/numeric_uint64_max_false

    When CEL expression '!sets.intersects([18446744073709551615u], [-1, 9223372036854775807, 18446744073709590000.0])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/double_nan_false

    When CEL expression "!sets.intersects([double('NaN')], [double('NaN')])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/double_inf

    When CEL expression "sets.intersects([double('Infinity'), 1.0], [double('Infinity'), double('-Infinity')])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/double_inf_false

    When CEL expression "!sets.intersects([double('Infinity')], [double('-Infinity'), 9223372036854775807, 18446744073709551615u])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/heterogeneous_types_false

    When CEL expression "!sets.intersects([1], ['1', 2])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/strings

    When CEL expression "sets.intersects(['a', 'b'], ['b', 'c'])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/strings_false

    When CEL expression "!sets.intersects(['a', 'b'], ['c', 'd'])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/nested_lists

    When CEL expression 'sets.intersects([[1], [2, 3]], [[1, 2], [2, 3.0]])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/maps

    When CEL expression "sets.intersects([{'a': 'b'}, {'a': 'b'}], [{'a': 'b'}])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/maps_heterogeneous_numeric

    When CEL expression 'sets.intersects([{1: 1}], [{1: 1u}, {1: 1.0}])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/maps_heterogeneous_keys

    When CEL expression "sets.intersects([{'a': 1, 1: 2, 2u: 3, true: 4}], [{'b': 5}, {true: 4, 2u: 3.0, 1: 2u, 'a': 1.0}])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/maps_heterogeneous_keys_false

    When CEL expression "!sets.intersects([{'a': 1, 1: 2}], [{'a': 1, '1': 2}])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/maps_false

    When CEL expression "!sets.intersects([{'a': 'b'}], [{'c': 'd'}])" is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/proto_wrappers

    Given container is 'cel.expr.conformance.proto3'
    When CEL expression 'sets.intersects([TestAllTypes{single_int64_wrapper: 1}.single_int64_wrapper, TestAllTypes{}.single_int64_wrapper], [2, null])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/proto_wrappers_messages

    Given container is 'cel.expr.conformance.proto3'
    When CEL expression 'sets.intersects([google.protobuf.Int64Value{value: 1}], [2u, 1.0])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/proto_wrappers_null_not_default_false

    Given container is 'cel.expr.conformance.proto3'
    When CEL expression '!sets.intersects([TestAllTypes{}.single_int64_wrapper], [0, 0u, 0.0])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/proto_messages

    Given container is 'cel.expr.conformance.proto3'
    When CEL expression 'sets.intersects([TestAllTypes{single_int64: 1, single_uint64: 2u}], [TestAllTypes{single_int64: 1, single_uint64: 2u}, TestAllTypes{single_int64: 3}])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

@wip
Scenario: intersects/proto_messages_false

    Given container is 'cel.expr.conformance.proto3'
    When CEL expression '!sets.intersects([TestAllTypes{single_int64: 1, single_uint64: 2u}], [TestAllTypes{single_int64: 2, single_uint64: 3u}])' is evaluated
    Then value is celpy.celtypes.BoolType(source=True)

