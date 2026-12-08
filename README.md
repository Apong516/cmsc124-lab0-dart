# Smooth33

## Creators

- Angelique Margaret M. Ardeña (elirvrrii)
- John Romson E. Erazo (Apong516)

## Overview

Smooth33 is a domain-specific programming language for procedural 3D animation designed to let users describe what happens in a 3D scene using readable, timeline-first constructs rather than low-level Blender Python API calls. Built around objects, frame and second durations, state transitions, reusable behaviors, and events, it allows animators and programmers to express motion and timing directly in source code. Smooth33 serves as a high-level abstraction layer over Blender animation operations rather than a replacement for Blender itself.

## Host language and build

- Host language: Dart 3.5.0
- Version metadata: `pubspec.yaml`
- Build: `./build.sh`
- A fresh clone requires Dart 3.5.0 or a compatible Dart SDK version. Running `./build.sh` compiles the interpreter executable to `build/interpreter`.

## Running it

| Command                   | What it does                                            |
| ------------------------- | ------------------------------------------------------- |
| `./run <file>`            | Executes a program. Available from Lab 4.               |
| `./run --tokenize <file>` | Prints the token stream.                                |
| `./run --parse <file>`    | Parses expressions and prints their AST representation. |
| `./run --eval <file>`     | Evaluates each expression and prints its value.         |
| `./run`                   | Starts the interactive REPL.                            |

Exit codes: `0` on successful execution, `65` on lexical or syntax error (static error before execution), `70` on runtime error during evaluation.

## File extension

`.s33` is the standard file extension for Smooth33 source files. Test-file extensions are specified in their respective test manifests. Lab 3 uses `.mylang`.

## Lexical structure

### Keywords

| Keyword    | Purpose                                                             |
| ---------- | ------------------------------------------------------------------- |
| `object`   | Declares a scene object bound to a Blender datablock.               |
| `behavior` | Defines a reusable motion or physics behavior.                      |
| `sequence` | Defines an animation block over a specified range.                  |
| `at`       | Specifies frame or time markers and ranges within a sequence block. |
| `bind`     | Binds property targets.                                             |
| `spawn`    | Instantiates objects dynamically.                                   |
| `with`     | Specifies parameters or modifiers.                                  |
| `as`       | Alias or type cast operator.                                        |
| `if`       | Conditional branch.                                                 |
| `else`     | Alternate conditional branch.                                       |
| `for`      | For loop construct.                                                 |
| `while`    | While loop construct.                                               |
| `in`       | Iteration domain keyword.                                           |
| `def`      | Function definition.                                                |
| `let`      | Variable declaration.                                               |
| `over`     | Specifies duration for interpolation or sequence execution.         |
| `true`     | Boolean value representing true.                                    |
| `false`    | Boolean value representing false.                                   |
| `nil`      | Representation of the absence of a value.                           |
| `move`     | Move transformation keyword.                                        |
| `rotate`   | Rotation transformation keyword.                                    |
| `scale`    | Scale transformation keyword.                                       |
| `ease`     | Easing modifier.                                                    |
| `loop`     | Loop sequence modifier.                                             |
| `stagger`  | Staggered sequence execution.                                       |
| `hold`     | Hold frame state modifier.                                          |
| `cube`     | Cube primitive keyword.                                             |
| `sphere`   | Sphere primitive keyword.                                           |
| `plane`    | Plane primitive keyword.                                            |
| `cylinder` | Cylinder primitive keyword.                                         |
| `camera`   | Camera datablock keyword.                                           |
| `light`    | Light datablock keyword.                                            |
| `material` | Material datablock keyword.                                         |
| `parent`   | Parent relationship action.                                         |
| `unparent` | Unparent action.                                                    |
| `dump`     | Inspects and outputs object or expression state.                    |

### Operators

| Operator | Category            | Operands | Associativity | Precedence |
| -------- | ------------------- | -------- | ------------- | ---------- |
| `->`     | interpolation       | binary   | right         | 1          |
| `=`      | assignment          | binary   | right         | 2          |
| `\|\|`   | logical             | binary   | left          | 3          |
| `&&`     | logical             | binary   | left          | 4          |
| `==`     | equality            | binary   | left          | 5          |
| `!=`     | equality            | binary   | left          | 5          |
| `<`      | comparison          | binary   | left          | 6          |
| `<=`     | comparison          | binary   | left          | 6          |
| `>`      | comparison          | binary   | left          | 6          |
| `>=`     | comparison          | binary   | left          | 6          |
| `+`      | arithmetic          | binary   | left          | 7          |
| `-`      | arithmetic          | binary   | left          | 7          |
| `*`      | arithmetic          | binary   | left          | 8          |
| `/`      | arithmetic          | binary   | left          | 8          |
| `%`      | arithmetic          | binary   | left          | 8          |
| `!`      | logical             | unary    | right         | 9          |
| `-`      | arithmetic negation | unary    | right         | 9          |
| `..`     | range               | binary   | left          | 10         |

Additional punctuation and timeline operators:

- `:` (`COLON`) — Property target binding (e.g., `Cube:location.x`)
- `@+` (`ATPLUS`) — Relative frame offset forward (e.g., `@+ 10f`)
- `@-` (`ATMINUS`) — Relative frame offset backward (e.g., `@- 5f`)
- `(` / `)` (`LEFTPAREN` / `RIGHTPAREN`) — Grouping delimiters
- `{` / `}` (`LEFTBRACE` / `RIGHTBRACE`) — Block delimiters
- `,` (`COMMA`) — Argument/item separator
- `.` (`DOT`) — Property/member access
- `;` (`SEMICOLON`) — Statement delimiter

### Literals

| Kind           | Syntax               | Produces                                      |
| -------------- | -------------------- | -------------------------------------------- |
| number         | `12`, `3.14`         | Numeric value (`num`)                        |
| frame duration | `30f`, `10f`         | Integer value (`int`)                        |
| time duration  | `3.5s`, `2s`         | Numeric value (`double`)                     |
| frame rate     | `24fps`, `60fps`     | Integer value (`int`)                        |
| angle degree   | `180deg`, `90.5deg`  | Floating-point value (`double`)              |
| angle radian   | `3.14rad`, `1.57rad` | Floating-point value (`double`)              |
| color hex      | `#FF5733`, `#00F`    | Hexadecimal color string (`String`)          |
| string         | `"Cube"`, `"Sphere"` | String value (`String`); multi-line supported |
| boolean        | `true`, `false`      | Boolean value (`bool`)                       |
| nil            | `nil`                | Absence of a value (`null`)                  |

### Identifiers

- Start characters: ASCII letters (`a`–`z`, `A`–`Z`) or underscore (`_`).
- Continue characters: ASCII letters (`a`–`z`, `A`–`Z`), digits (`0`–`9`), or underscore (`_`).
- Case-sensitive: Yes (`Cube` and `cube` are distinct).
- Reserved keywords cannot be used as identifiers.

### Comments

- Line comments: `//` (ignores all characters through the end of the line; may appear mid-line after code).
- Block comments: `/* ... */` (may span multiple lines; newlines inside block comments increment line counters).
- Nesting: Not supported. Unterminated block comments produce a lexical error (`exit 65`).
- Harness note: `comment_prefix` in `tests/lab*/manifest.json` is set to `"//"`.

## Whitespace and termination

- Whitespace significant: No. Spaces and tabs are discarded; newlines are tracked for line numbers and are not emitted as tokens.
- Statement terminator: `;` (`SEMICOLON`) in full statements; in Lab 2 and Lab 3 expression files, each expression is evaluated per line/statement.
- Block delimiters: Curly braces `{` and `}`.
- Grouping delimiters: Parentheses `(` and `)`.

## Token output format

```text
Token(type=KEYWORDOBJECT, lexeme="object", literal=null, line=1)
```

Each token prints on its own line with its enum `type`, exact source `lexeme`, parsed `literal` value (`null` when none applies), and 1-indexed `line` number. Frozen as of Lab 1; changes are recorded in the changelog.

## Grammar

```text
expression → logicalOr ;

logicalOr → logicalAnd ( "||" logicalAnd )* ;

logicalAnd → equality ( "&&" equality )* ;

equality → comparison ( ( "!=" | "==" ) comparison )* ;

comparison → term ( ( ">" | ">=" | "<" | "<=" ) term )* ;

term → factor ( ( "-" | "+" ) factor )* ;

factor → unary ( ( "/" | "*" | "%" ) unary )* ;

unary → ( "!" | "-" ) unary | primary ;

primary → BOOLEAN
        | "nil"
        | IDENTIFIER
        | NUMBER
        | STRING
        | COLOR_HEX
        | FRAME_DURATION
        | TIME_DURATION
        | ANGLE_DEGREE
        | ANGLE_RADIAN
        | FRAME_RATE
        | "(" expression ")" ;
```

## Parse output format

```text
(+ 2.0 (* 3.0 4.0))
```

- Groupings print as: `(group <expression>)`
- Numbers print as: Floating-point values with a decimal point (e.g., `2.0`).

## Semantics

### Values and types

Smooth33 is dynamically typed. At runtime, values are represented in Dart using `Object?`:

- **Numbers:** Parsed as Dart `num`, representing integer or floating-point numeric values.
- **Strings:** Stored as Dart `String`.
- **Booleans:** Stored as Dart `bool`.
- **Nil:** Represented as Dart `null`.
- **Frame Duration:** Stored as Dart `int` (e.g., `30f` produces `30`).
- **Time Duration:** Stored as Dart `double` (e.g., `2.5s` produces `2.5`).
- **Frame Rate:** Stored as Dart `int` (e.g., `24fps` produces `24`).
- **Angle Degree:** Stored as Dart `double` (e.g., `180deg` produces `180.0`).
- **Angle Radian:** Stored as Dart `double` (e.g., `3.14rad` produces `3.14`).
- **Color Hex:** Stored as Dart `String` (e.g., `#FF5733` produces `"#FF5733"`).

### Value printing

- **Numbers:** Trailing `.0` is removed so whole numbers print cleanly (e.g., `5.0` prints as `5`, while `3.14` prints as `3.14`).
- **Nil:** Prints as `nil`.
- **Strings:** Print without surrounding quotes (e.g., `"hello"` prints as `hello`).
- **Booleans:** Print as `true` or `false`.
- **Smooth33 Domain Literals:** Printed according to their underlying Dart values. Suffixes and prefixes are not preserved (e.g., `30f` prints as `30`, `2.5s` as `2.5`, `24fps` as `24`, `180deg` as `180`, and `#FF5733` as `#FF5733`).

### Truthiness

Smooth33 follows a minimal boolean rule: **`false` and `nil` are falsey, and every other value is truthy** (including `0`, `0.0`, `""`, `0f`, and `0.0s`).

### Operator semantics

- **Evaluation order:** Standard binary operators evaluate the left operand before the right operand. Logical operators (`&&` and `||`) use short-circuit evaluation and may skip the right operand.
- **Arithmetic (`-`, `*`, `/`, `%`):** Require both operands to be numeric values (`num`); otherwise a runtime error is raised. Unary `-` requires a single numeric operand.
- **`+` on strings and numbers:** Overloaded to add two numeric values or concatenate two strings (`String + String`). Passing one number and one string (e.g., `"a" + 1`) raises a runtime error (no implicit string coercion).
- **Mixed types:** Arithmetic and comparison across mismatched types (such as `"a" - 1` or `"a" < 2`) raise a runtime error.
- **Comparison (`<`, `<=`, `>`, `>=`):** Require both operands to be numeric values (`num`) and return a `bool`.
- **Equality across types (`==`, `!=`):** Works on any pair of values without raising a type error. Values of different types are never equal (`1 == "1"` evaluates to `false`; `nil == false` evaluates to `false`; `nil == nil` evaluates to `true`).
- **Division by zero:** Dividing or taking modulo by zero (`x / 0` or `x % 0`) raises a runtime error (`Division by zero.`) and exits with code `70`.

### Scope and bindings

- Redeclaration in the same scope: [allowed or an error — Lab 4]
- Uninitialized variable holds: [value — Lab 4]
- Shadowing: [behavior — Lab 4]
- Undefined name: [static error with exit 65, or runtime error with exit 70 — Lab 4]

### Control flow and functions

- Logical operators return booleans (`true` or `false`) and use short-circuit evaluation (Lab 3).
- Dangling else binds to: [which if — Lab 5]
- Closure capture of a loop variable: [per iteration, or shared — Lab 5]
- Function with no return statement produces: [value — Lab 5]
- Arity mismatch: [message and exit code — Lab 5]

## Native functions

| Name           | Arguments         | Returns | Notes     |
| -------------- | ----------------- | ------- | --------- |
| [name — Lab 5] | [count and types] | [type]  | [caveats] |

## Errors and diagnostics

All errors are written to `stderr`. Static errors (lexical and syntax) are reported before execution begins and exit with code `65`. Runtime errors halt evaluation of the current expression, report the message with its source line number, exit with code `70` in file mode, and return to the prompt without crashing in REPL mode.

Message format:

```text
[line 1] Error: Unexpected character '@'.
[line 2] Runtime error: Operands must be numbers.
```

| Failure       | Exit code |
| ------------- | --------- |
| Lexical error | 65        |
| Syntax error  | 65        |
| Runtime error | 70        |

## Testing conventions

| Folder       | Activity  | Mode    | Flag         |
| ------------ | --------- | ------- | ------------ |
| `tests/lab1` | Scanner   | sidecar | `--tokenize` |
| `tests/lab2` | Parser    | sidecar | `--parse`    |
| `tests/lab3` | Evaluator | inline  | `--eval`     |
| `tests/lab4` | Context   | inline  | none         |
| `tests/lab5` | Functions | inline  | none         |

- **`tests/lab1`:** 11 sidecar test cases verifying keywords, identifiers, operators, numeric/duration/angle/hex literals, property binding (`:`), relative offsets (`@+`, `@-`), comments, multiline tracking, and lexical errors.
- **`tests/lab2`:** 12 sidecar test cases verifying operator precedence, associativity, unary operators, grouping, Smooth33 literals, and syntax error recovery.
- **tests/lab3:** 14 inline test cases covering literal evaluation, arithmetic precedence, string concatenation, comparisons, cross-type equality, logical NOT and truthiness, short-circuit evaluation of `&&` and `||`, grouping, runtime errors, and static errors.

Run locally with:

```bash
curl -sSL https://raw.githubusercontent.com/WhiteLicorice/cmsc-124-harness/v1.1/run_tests.py -o run_tests.py
./build.sh
python3 run_tests.py tests/lab0
python3 run_tests.py tests/lab1
python3 run_tests.py tests/lab2
python3 run_tests.py tests/lab3
```

## Sample code

```text
// Arithmetic, precedence, and string concatenation
2 + 3 * 4
(2 + 3) * 4
"Smooth" + "33"

// Truthiness and cross-type equality
!nil
!0
1 == "1"
30f
```

Output:

```text
14
20
Smooth33
true
false
false
30
```

## Design rationale

Smooth33 uses a timeline-first model with dedicated literals (`30f`, `2.5s`, `180deg`, `#FF5733`) because procedural animation depends directly on frame counts, time durations, angles, and colors. Encoding these as first-class literals prevents unit confusion in scene descriptions.

For runtime evaluation in Dart, `Object?` provides uniform value storage across the visitor methods while allowing runtime type checks using `is num`, `is String`, and `is bool` for standard values. Arithmetic operations convert numeric operands to `double` before computation. Stripping trailing `.0` during `stringify` keeps integer-valued results readable (`14` rather than `14.0`). Disallowing implicit coercion on `+` (rejecting `"a" + 1`) and throwing a runtime error on division by zero catches animation math bugs early rather than silently propagating `NaN`, `Infinity`, or unintended strings into scene coordinates.

## Known limitations

- Variables, state mutation, statements, and scope bindings (`let`, `object`, `sequence`, `dump`) are not yet executable (scheduled for Lab 4).
- Control flow (`if`, `while`, `for`), user-defined functions (`def`), and native functions are not yet implemented (scheduled for Lab 5).
- Blender Python code generation / live scene execution backend is not yet connected.

## Changelog

| Activity | What changed in the language                                                                                                                                                                                           |
| -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Lab 1    | Implemented the character-by-character lexical scanner with keywords, identifiers, numbers, strings, durations, angles, hex colors, operators, comments, line tracking, and lexical error handling (`--tokenize`).     |
| Lab 2    | Implemented recursive-descent expression parsing with operator precedence, associativity, unary operators, grouping, Smooth33 literals, and AST printing (`--parse`).                                                  |
| Lab 3 | Added expression evaluation (`--eval`), `Object?` runtime value representation, value printing rules, Lox-style truthiness, left-to-right evaluation for standard binary operators, short-circuit logical evaluation, runtime type checks, and exit code `70` error reporting. |