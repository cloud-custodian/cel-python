########################
Comparison with cel-go
########################

This makes CEL expressions with `hypothesis`_, evaluates each with both runners and with `cel-go`_,
and fails when the results are different. Then hypothesis looks for a shorter expression with the
same problem, and shows that one.

It is not part of ``make test`` or of the CI jobs. It needs `Go`_ 1.24 or later.

.. _hypothesis: https://hypothesis.readthedocs.io/
.. _cel-go: https://github.com/cel-expr/cel-go
.. _cel-spec: https://github.com/cel-expr/cel-spec
.. _Go: https://go.dev/doc/install

Usage
=====

::

    uv run tox -e fuzz

This always makes the same expressions. To make other ones, and more of them, set their number.
Each run is then different::

    CEL_FUZZ_EXAMPLES=20000 uv run tox -e fuzz

Arguments for **pytest** go after ``--``. For example, to see only the checks of the known differences::

    uv run tox -e fuzz -- -k known

The files
=========

:``compare_cel_go.py``:
    The tests. Its name does not start with ``test_``, so that **pytest** without arguments does not
    collect it.

:``expressions.py``:
    Makes the expressions. It starts with the conformance tests in ``features/`` and with values at the
    limits of their types. It joins them with operators and functions, and changes some of the tokens.

:``known_differences.py``:
    The differences that have a known reason.

:``cel_go/``:
    A Go program that reads expressions and writes what cel-go gives. ``go.mod`` has the version of cel-go.

When it fails
=============

The message has the expression and the three results. There are three cases:

1.  cel-python is wrong. Correct it, or make an issue and add an entry with its number to
    ``known_differences.py``.

2.  cel-go is wrong, or does something that the specification does not have. Add an entry that says so,
    with the number of an issue for `cel-go`_ or `cel-spec`_. Write it as ``cel-go#1348``.

3.  ``test_known_difference_is_still_there`` fails. A correction removed the difference: remove the entry.

To compare one expression by hand, write it as a JSON string::

    cd fuzz/cel_go
    echo '"1 + 1"' | go run .

What it compares
================

-   The type checker of cel-go does not run, because cel-python does not have one.

-   An error of the parser and an error of the evaluation count as the same. A Python exception that is
    not a ``CELParseError`` or a ``CELEvalError`` is always a difference.

-   Timestamps and durations are compared in microseconds.

-   There are no protobuf messages, no variables, and no extension libraries.
