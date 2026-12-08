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
| `./run <file>`            | Executes a full Smooth33 statement program (Lab 4+).    |
| `./run --tokenize <file>` | Prints the token stream.                                |
| `./run --parse <file>`    | Parses expressions and prints their AST representation. |
| `./run --eval <file>`     | Evaluates each expression and prints its value.         |
| `./run`                   | Starts the stateful interactive REPL.                   |

Exit codes: `0` on successful execution, `65` on lexical or syntax error (static error before execution), `70` on runtime error during evaluation.

## File extension

`.s33` (Matches the `ext` field in every `tests/lab*/manifest.json`.)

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

| Kind           | Syntax               | Produces                                                    |
| -------------- | -------------------- | ----------------------------------------------------------- |
| number         | `12`, `3.14`         | Double-precision floating-point number (`double`)           |
| frame duration | `30f`, `10f`         | Integer frame count (`int` / `S33FrameDuration`)            |
| time duration  | `3.5s`, `2s`         | Duration in seconds (`double` / `S33TimeDuration`)          |
| frame rate     | `24fps`, `60fps`     | Integer FPS rate (`int` / `S33FrameRate`)                   |
| angle degree   | `180deg`, `90.5deg`  | Angle in degrees (`double` / `S33AngleDegree`)              |
| color hex      | `#FF5733`, `#00F`    | 3-digit or 6-digit hexadecimal color string (`S33ColorHex`) |
| string         | `"Cube"`, `"Sphere"` | String value (`String`); multi-line strings supported       |
| boolean        | `true`, `false`      | Boolean value (`bool`)                                      |
| nil            | `nil`                | Absence of a value (`null`)                                 |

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
- Statement terminator: `;` (`SEMICOLON`) in full statements (`let`, `dump`, expression statements); in Lab 2 and Lab 3 expression files, each expression is evaluated per line/statement.
- Block delimiters: Curly braces `{` and `}`.
- Grouping delimiters: Parentheses `(` and `)`.

## Token output format

```text
Token(type=KEYWORDOBJECT, lexeme="object", literal=null, line=1)
```

Each token prints on its own line with its enum `type`, exact source `lexeme`, parsed `literal` value (`null` when none applies), and 1-indexed `line` number. Frozen as of Lab 1; changes are recorded in the changelog.

## Grammar

```text
program        → declaration* EOF ;

declaration    → varDecl
               | statement ;

varDecl        → "let" IDENTIFIER ( "=" expression )? ";" ;

statement      → exprStmt
               | dumpStmt
               | block ;

exprStmt       → expression ";" ;
dumpStmt       → "dump" expression ";" ;
block          → "{" declaration* "}" ;

expression     → assignment ;

assignment     → IDENTIFIER "=" assignment
               | logicalOr ;

logicalOr      → logicalAnd ( "||" logicalAnd )* ;

logicalAnd     → equality ( "&&" equality )* ;

equality       → comparison ( ( "!=" | "==" ) comparison )* ;

comparison     → term ( ( ">" | ">=" | "<" | "<=" ) term )* ;

term           → factor ( ( "-" | "+" ) factor )* ;

factor         → unary ( ( "/" | "*" | "%" ) unary )* ;

unary          → ( "!" | "-" ) unary | primary ;

primary        → BOOLEAN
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

Smooth33 is dynamically typed. At runtime, values are represented in Dart using `Object?` with runtime type interrogation (`is`):

- **Numbers:** Stored as Dart `double`.
- **Strings:** Stored as Dart `String`.
- **Booleans:** Stored as Dart `bool`.
- **Nil:** Represented as Dart `null`.
- **Smooth33 Domain Literals:** Represented by lightweight immutable value objects (or typed wrappers) preserving their unit and value: `FrameDuration` (`int` frames), `TimeDuration` (`double` seconds), `FrameRate` (`int` fps), `AngleDegree` (`double` degrees), and `ColorHex` (`String` normalized hex code).

### Value printing

- Numbers: Trailing `.0` is stripped so whole numbers print cleanly (e.g., `5.0` prints as `5`, while `3.14` prints as `3.14`).
- Nil: Prints as `nil`.
- Strings: Print without surrounding quotes (e.g., `"hello"` prints as `hello`).
- Booleans: Print as `true` or `false`.
- Smooth33 Domain Literals: Print with their canonical suffix/prefix (e.g., `30f`, `2.5s`, `24fps`, `180deg`, `#FF5733`).

### Truthiness

Smooth33 follows a minimal boolean rule: **`false` and `nil` are falsey, and every other value is truthy** (including `0`, `0.0`, `""`, `0f`, and `0.0s`).

### Operator semantics

- **Evaluation order:** All binary operators evaluate their left operand completely before evaluating their right operand (left-to-right).
- **Arithmetic (`-`, `*`, `/`, `%`):** Require both operands to be numbers (`double`); otherwise a runtime error is raised. Unary `-` requires a single number operand.
- **`+` on strings and numbers:** Overloaded to add two numbers (`double + double`) or concatenate two strings (`String + String`). Passing one number and one string (e.g., `"a" + 1`) raises a runtime error (no implicit string coercion).
- **Mixed types:** Arithmetic and comparison across mismatched types (such as `"a" - 1` or `"a" < 2`) raise a runtime error.
- **Comparison (`<`, `<=`, `>`, `>=`):** Require both operands to be numbers (`double`) and return a `bool`.
- **Equality across types (`==`, `!=`):** Works on any pair of values without raising a type error. Values of different types are never equal (`1 == "1"` evaluates to `false`; `nil == false` evaluates to `false`; `nil == nil` evaluates to `true`).
- **Division by zero:** Dividing or taking modulo by zero (`x / 0` or `x % 0`) raises a runtime error (`Division by zero.`) and exits with code `70`.

### Scope and bindings

- Redeclaration in the same scope: Allowed; re-executing `let x = ...;` in the same `Environment` overwrites the existing binding for `x` in that scope.
- Uninitialized variable holds: `nil` (`null`) when declared without an initializer (`let x;`).
- Shadowing: Allowed; declaring `let x = ...;` inside an inner `{ ... }` block creates a local binding that shadows outer scopes without mutating them, and is discarded upon exiting the block. Assigning `x = ...;` without `let` walks up the enclosing scope chain and mutates the nearest matching binding.
- Undefined name: Runtime error with exit code `70` (`Undefined variable '<name>'.`) when reading or assigning to an undeclared variable. Invalid assignment targets (e.g., `1 + 2 = 3;`) fail at parse time with exit code `65` (`Invalid assignment target.`).

### Control flow and functions

- Logical operators return: [booleans, or the operand — Lab 5]
- Dangling else binds to: [which if — Lab 5]
- Closure capture of a loop variable: [per iteration, or shared — Lab 5]
- Function with no return statement produces: [value — Lab 5]
- Arity mismatch: [message and exit code — Lab 5]

## Native functions

| Name           | Arguments         | Returns | Notes     |
| -------------- | ----------------- | ------- | --------- |
| [name — Lab 5] | [count and types] | [type]  | [caveats] |

## Errors and diagnostics

All errors are written to `stderr`. Static errors (lexical and syntax) are reported before execution begins and exit with code `65`. Runtime errors halt evaluation of the current program, report the message with its source line number, exit with code `70` in file mode, and return to the prompt without crashing in REPL mode.

Message format:

```text
[line 1] Error: Unexpected character '@'.
[line 2] Runtime error: Undefined variable 'missingVar'.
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
- **`tests/lab2`:** 11 sidecar test cases verifying operator precedence, associativity, unary operators, grouping, Smooth33 literals, and syntax error recovery.
- **`tests/lab3`:** 14 inline test cases covering literal evaluation, arithmetic precedence, string concatenation, comparisons, cross-type equality, logical NOT and truthiness, short-circuit evaluation of `&&` and `||`, grouping, runtime errors, and static errors.
- **`tests/lab4`:** Inline test cases verifying `let` declarations (initialized and uninitialized `nil`), variable lookup, right-associative assignment (`=`), `dump` output formatting, `{ ... }` block lexical scoping, shadowing, outer-variable mutation, invalid assignment target syntax errors (`exit 65`), and undefined variable runtime errors (`exit 70`).

Run locally with:

```bash
curl -sSL https://raw.githubusercontent.com/WhiteLicorice/cmsc-124-harness/v1.1/run_tests.py -o run_tests.py
./build.sh
python3 run_tests.py tests/lab1
python3 run_tests.py tests/lab2
python3 run_tests.py tests/lab3
python3 run_tests.py tests/lab4
```

## Sample code

```text
// Global declarations and state mutation
let frames = 24;
let label = "intro";
let uninit;

dump uninit;
dump label + " @ " + "24f";

{
  // Inner lexical block: shadow `label` and mutate outer `frames`
  let label = "outro";
  frames = frames + 6;
  dump label;
  dump frames;
}

dump label;
dump frames;
```

Output:

```text
nil
intro @ 24f
outro
30
intro
30
```

## Design rationale

Smooth33 uses a timeline-first model with dedicated literals (`30f`, `2.5s`, `180deg`, `#FF5733`) because procedural animation depends directly on frame counts, time durations, angles, and colors. Encoding these as first-class literals prevents unit confusion in scene descriptions.

For runtime evaluation in Dart, `Object?` provides uniform value storage across both `ExprVisitor` and `StmtVisitor` while allowing direct `is double`, `is String`, and `is bool` checks without boxing overhead for standard primitives. Separating `parseStatements()` from `parseExpressions()` preserves backward compatibility with the standalone expression evaluation mode (`--eval`) from Lab 3 while supporting full semicolon-terminated statement programs (`./run <file>`) in Lab 4. Lexical scoping is modeled with linked `Environment` maps so inner blocks cleanly shadow outer declarations while still permitting controlled mutation of enclosing scene state.

## Known limitations

- Control flow (`if`, `else`, `while`, `for`), user-defined functions (`def`, `return`), closures, and native functions are not yet implemented (scheduled for Lab 5).
- Domain-specific animation constructs (`object`, `behavior`, `sequence`, `at`, `bind`, `spawn`, `->`) are tokenized by the scanner but do not yet have statement/runtime execution semantics.
- Blender Python code generation / live scene execution backend is not yet connected.

## Changelog

| Activity | What changed in the language                                                                                                                                                                                           |
| -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Lab 1    | Implemented the character-by-character lexical scanner with keywords, identifiers, numbers, strings, durations, angles, hex colors, operators, comments, line tracking, and lexical error handling (`--tokenize`).     |
| Lab 2    | Implemented recursive-descent expression parsing with operator precedence, associativity, unary operators, grouping, Smooth33 literals, and AST printing (`--parse`).                                                  |
| Lab 3    | Added expression evaluation (`--eval`), `Object?` runtime value representation, value printing rules, Lox-style truthiness, left-to-right operand evaluation, runtime type checks, and exit code `70` error reporting. |
| Lab 4    | Added statement execution (`./run <file>`), `StmtVisitor`, `let` variable declarations, `=` assignment, `dump` output statements, `{ ... }` lexical block scoping via `Environment`, and stateful REPL execution.      |
