// Evaluates CEL expressions with cel-go. compare_cel_go.py starts it.
//
// Each line of the input is an expression, as a JSON string. Each line of the
// output is the answer to it, as JSON. The type checker of cel-go does not run,
// because cel-python does not have one.
package main

import (
	"bufio"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"os"
	"strconv"

	"cel.dev/cel-go/cel"
	"cel.dev/cel-go/common/types"
	"cel.dev/cel-go/common/types/ref"
	"cel.dev/cel-go/common/types/traits"
)

type answer struct {
	Outcome string `json:"outcome"` // "value", "error" or "syntax"
	Value   any    `json:"value,omitempty"`
	Message string `json:"message,omitempty"`
}

// encode gives the type and the content of a value, as encode() in compare_cel_go.py does.
func encode(value ref.Val) []any {
	switch v := value.(type) {
	case types.Null:
		return []any{"null_type", nil}
	case types.Bool:
		return []any{"bool", bool(v)}
	case types.Int:
		return []any{"int", strconv.FormatInt(int64(v), 10)}
	case types.Uint:
		return []any{"uint", strconv.FormatUint(uint64(v), 10)}
	case types.Double:
		return []any{"double", strconv.FormatFloat(float64(v), 'g', -1, 64)}
	case types.String:
		return []any{"string", string(v)}
	case types.Bytes:
		return []any{"bytes", base64.StdEncoding.EncodeToString(v)}
	case types.Duration:
		return []any{"duration", strconv.FormatInt(v.Duration.Microseconds(), 10)}
	case types.Timestamp:
		return []any{"timestamp", strconv.FormatInt(v.Time.UnixMicro(), 10)}
	case *types.Type:
		return []any{"type", v.TypeName()}
	case traits.Mapper:
		pairs := []any{}
		for it := v.Iterator(); it.HasNext() == types.True; {
			key := it.Next()
			pairs = append(pairs, []any{encode(key), encode(v.Get(key))})
		}
		return []any{"map", pairs}
	case traits.Lister:
		items := []any{}
		for it := v.Iterator(); it.HasNext() == types.True; {
			items = append(items, encode(it.Next()))
		}
		return []any{"list", items}
	}
	return []any{value.Type().TypeName(), fmt.Sprint(value.Value())}
}

func evaluate(env *cel.Env, expression string) answer {
	ast, issues := env.Parse(expression)
	if issues.Err() != nil {
		return answer{Outcome: "syntax", Message: issues.Err().Error()}
	}
	program, err := env.Program(ast)
	if err != nil {
		return answer{Outcome: "error", Message: err.Error()}
	}
	value, _, err := program.Eval(cel.NoVars())
	if err != nil {
		return answer{Outcome: "error", Message: err.Error()}
	}
	return answer{Outcome: "value", Value: encode(value)}
}

func main() {
	env, err := cel.NewEnv()
	if err != nil {
		panic(err)
	}
	input := json.NewDecoder(bufio.NewReader(os.Stdin))
	output := json.NewEncoder(os.Stdout)
	for input.More() {
		var expression string
		if err := input.Decode(&expression); err != nil {
			panic(err)
		}
		if err := output.Encode(evaluate(env, expression)); err != nil {
			panic(err)
		}
	}
}
