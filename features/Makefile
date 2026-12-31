# SPDX-Copyright: Copyright (c) Capital One Services, LLC
# SPDX-License-Identifier: Apache-2.0
# Copyright 2020 Capital One Services, LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#	 http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and limitations under the License.

# Builds feature files from cel-conformance textproto definitions.
# Either have https://github.com/cel-expr/cel-conformance checked out adjacent to cel-python
# OR set CEL_CONFORMANCE_PATH to be location of the cel-conformance project.

HELP_TEXT := ""
HELP_TEXT += "Available commands:\n"

.PHONY: help
help:
	@echo $(HELP_TEXT)

HERE := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
TOOLS = $(HERE)../tools
CEL_CONFORMANCE_PATH ?= $(HERE)../../cel-expr/cel-conformance
CEL_SIMPLE_TESTDATA ?= $(CEL_CONFORMANCE_PATH)/tests/simple/testdata

# This is most -- but not all -- the feature files.
# These are built from textproto files to assure conformance with CEL-SPEC.
# Others in this directory are built manually.
FEATURES = \
	basic.feature \
	bindings_ext.feature \
	block_ext.feature \
	comparisons.feature \
	conversions.feature \
	dynamic.feature \
	encoders_ext.feature \
	enums.feature \
	fields.feature \
	fp_math.feature \
	integer_math.feature \
	lists.feature \
	lists_ext.feature \
	logic.feature \
	macros.feature \
	macros2.feature \
	math_ext.feature \
	namespace.feature \
	network_ext.feature \
	optionals.feature \
	parse.feature \
	plumbing.feature \
	proto2.feature \
	proto2_ext.feature \
	proto3.feature \
	sets_ext.feature \
	string.feature \
	string_ext.feature \
	timestamps.feature \
	type_deduction.feature \
	unknowns.feature \
	wrappers.feature


SOURCES := $(patsubst %.feature,%.textproto,$(FEATURES))

.PRECIOUS: %.textproto

.DELETE_ON_ERROR:

HELP_TEXT += "  all            creates all features\n"
.PHONY: all
all : $(FEATURES) git.log

HELP_TEXT += "  git.log        creates a git.log file with the last 5 lines of the git log\n"
git.log :
	cd $(CEL_CONFORMANCE_PATH) && git log --format=oneline --abbrev-commit -n 5 --decorate=full > $(HERE)$@

HELP_TEXT += "  %.textproto    copies the .textproto from the cel-conformance directory\n"
%.textproto : $(CEL_SIMPLE_TESTDATA)/%.textproto
	cp $(CEL_SIMPLE_TESTDATA)/$@ $@

HELP_TEXT += "  %.feature      generates Gherkin feature from %.textproto source\n"
%.feature : %.textproto
	uv run $(TOOLS)/gherkinize.py -v $^ -o $@

HELP_TEXT += "  clean-features cleans generated feature files\n"
.PHONY: clean-features
clean-features:
	rm $(FEATURES)

HELP_TEXT += "  clean          cleans generated feature files and textproto sources\n"
.PHONY: clean
clean:
	-rm $(FEATURES)
	-rm $(SOURCES)
	-rm git.log

.PHONY: conformance-feature-list
conformance-feature-list:
	@$(foreach file, $(FEATURES), echo $(file);)
