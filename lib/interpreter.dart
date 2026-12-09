// lib/interpreter.dart
import 'ast.dart';
import 'environment.dart';
import 'runtime_error.dart';
import 'stmt.dart';
import 'token.dart';

/// Interface for both native functions and user-defined Smooth33 functions.
abstract class S33Callable {
  int get arity;
  Object? call(Interpreter interpreter, List<Object?> arguments);
}

/// Control-flow exception used to unwind the call stack on `return`.
class ReturnException implements Exception {
  final Object? value;
  ReturnException(this.value);
}

/// Built-in native `clock()` function returning seconds since Unix epoch.
class _ClockNative implements S33Callable {
  @override
  int get arity => 0;

  @override
  Object? call(Interpreter interpreter, List<Object?> arguments) {
    return DateTime.now().millisecondsSinceEpoch / 1000.0;
  }

  @override
  String toString() => '<native fn>';
}

/// Built-in native str() function converting a value to a string.
class _StringNative implements S33Callable {
  @override
  int get arity => 1;

  @override
  Object? call(Interpreter interpreter, List<Object?> arguments) {
    return interpreter.stringify(arguments[0]);
  }

  @override
  String toString() => '<native fn>';
}

/// User-defined `def` function with lexical closure capture.
class S33Function implements S33Callable {
  final FunctionStmt _declaration;
  final Environment _closure;

  S33Function(this._declaration, this._closure);

  @override
  int get arity => _declaration.params.length;

  @override
  Object? call(Interpreter interpreter, List<Object?> arguments) {
    final Environment environment = Environment(_closure);
    for (int i = 0; i < _declaration.params.length; i++) {
      environment.define(_declaration.params[i].lexeme, arguments[i]);
    }

    try {
      interpreter.executeBlock(_declaration.body, environment);
    } on ReturnException catch (returnValue) {
      return returnValue.value;
    }

    return null; // Implicit nil return when no `return` statement executes
  }

  @override
  String toString() => '<fn ${_declaration.name.lexeme}>';
}

class Interpreter implements ExprVisitor<Object?>, StmtVisitor<void> {
  final Environment globals = Environment();
  late Environment _environment;

  Interpreter() {
    _environment = globals;
    globals.define('clock', _ClockNative());
    globals.define('str', _StringNative());
  }

  /// Public entry point to execute a list of statements (Lab 4 & Lab 5).
  void interpret(List<Stmt> statements) {
    for (final Stmt statement in statements) {
      _execute(statement);
    }
  }

  /// Public entry point to evaluate an expression AST node (Lab 3 & internal use).
  Object? evaluate(Expr expr) {
    return expr.accept(this);
  }

  void _execute(Stmt stmt) {
    stmt.accept(this);
  }

  void executeBlock(List<Stmt> statements, Environment environment) {
    final Environment previous = _environment;
    try {
      _environment = environment;
      for (final Stmt statement in statements) {
        _execute(statement);
      }
    } finally {
      _environment = previous;
    }
  }

  /// Converts a runtime value into its canonical Smooth33 string representation.
  String stringify(Object? object) {
    if (object == null) return 'nil';

    if (object is double) {
      String text = object.toString();
      if (text.endsWith('.0')) {
        text = text.substring(0, text.length - 2);
      }
      return text;
    }

    return object.toString();
  }

  // --- Statement Visitors ---

  @override
  void visitBlockStmt(BlockStmt stmt) {
    executeBlock(stmt.statements, Environment(_environment));
  }

  @override
  void visitDumpStmt(DumpStmt stmt) {
    final Object? value = evaluate(stmt.expression);
    print(stringify(value));
  }

  @override
  void visitExpressionStmt(ExpressionStmt stmt) {
    evaluate(stmt.expression);
  }

  @override
  void visitFunctionStmt(FunctionStmt stmt) {
    final S33Function function = S33Function(stmt, _environment);
    _environment.define(stmt.name.lexeme, function);
  }

  @override
  void visitIfStmt(IfStmt stmt) {
    if (_isTruthy(evaluate(stmt.condition))) {
      _execute(stmt.thenBranch);
    } else if (stmt.elseBranch != null) {
      _execute(stmt.elseBranch!);
    }
  }

  @override
  void visitReturnStmt(ReturnStmt stmt) {
    Object? value;
    if (stmt.value != null) {
      value = evaluate(stmt.value!);
    }
    throw ReturnException(value);
  }

  @override
  void visitVarStmt(VarStmt stmt) {
    Object? value;
    if (stmt.initializer != null) {
      value = evaluate(stmt.initializer!);
    }
    _environment.define(stmt.name.lexeme, value);
  }

  @override
  void visitWhileStmt(WhileStmt stmt) {
    while (_isTruthy(evaluate(stmt.condition))) {
      _execute(stmt.body);
    }
  }

  // --- Expression Visitors ---

  @override
  Object? visitAssignExpr(Assign expr) {
    final Object? value = evaluate(expr.value);
    _environment.assign(expr.name, value);
    return value;
  }

  @override
  Object? visitVariableExpr(Variable expr) {
    return _environment.get(expr.name);
  }

  @override
  Object? visitLiteralExpr(Literal expr) {
    return expr.value;
  }

  @override
  Object? visitGroupingExpr(Grouping expr) {
    return evaluate(expr.expression);
  }

  @override
  Object? visitUnaryExpr(Unary expr) {
    final Object? right = evaluate(expr.right);

    switch (expr.operator.type) {
      case TokenType.minus:
        _checkNumberOperand(expr.operator, right);
        return -(right as num).toDouble();
      case TokenType.bang:
        return !_isTruthy(right);
      default:
        return null;
    }
  }

  @override
  Object? visitBinaryExpr(Binary expr) {
    // Short-circuit logical operators before evaluating the right operand
    if (expr.operator.type == TokenType.orOr) {
      final Object? left = evaluate(expr.left);
      if (_isTruthy(left)) return true;
      return _isTruthy(evaluate(expr.right));
    }

    if (expr.operator.type == TokenType.andAnd) {
      final Object? left = evaluate(expr.left);
      if (!_isTruthy(left)) return false;
      return _isTruthy(evaluate(expr.right));
    }

    // Standard binary operators: evaluate left first, then right
    final Object? left = evaluate(expr.left);
    final Object? right = evaluate(expr.right);

    switch (expr.operator.type) {
      // Arithmetic
      case TokenType.minus:
        _checkNumberOperands(expr.operator, left, right);
        return (left as num).toDouble() - (right as num).toDouble();

      case TokenType.slash:
        _checkNumberOperands(expr.operator, left, right);
        final double divisor = (right as num).toDouble();
        _checkDivisionByZero(expr.operator, divisor);
        return (left as num).toDouble() / divisor;

      case TokenType.star:
        _checkNumberOperands(expr.operator, left, right);
        return (left as num).toDouble() * (right as num).toDouble();

      case TokenType.percent:
        _checkNumberOperands(expr.operator, left, right);
        final double divisor = (right as num).toDouble();
        _checkDivisionByZero(expr.operator, divisor);
        return (left as num).toDouble() % divisor;

      case TokenType.plus:
        if (left is num && right is num) {
          return left.toDouble() + right.toDouble();
        }
        if (left is String && right is String) {
          return left + right;
        }
        throw RuntimeError(
          expr.operator,
          'Operands must be two numbers or two strings.',
        );

      // Comparison
      case TokenType.greater:
        _checkNumberOperands(expr.operator, left, right);
        return (left as num).toDouble() > (right as num).toDouble();

      case TokenType.greaterEqual:
        _checkNumberOperands(expr.operator, left, right);
        return (left as num).toDouble() >= (right as num).toDouble();

      case TokenType.less:
        _checkNumberOperands(expr.operator, left, right);
        return (left as num).toDouble() < (right as num).toDouble();

      case TokenType.lessEqual:
        _checkNumberOperands(expr.operator, left, right);
        return (left as num).toDouble() <= (right as num).toDouble();

      // Equality
      case TokenType.bangEqual:
        return !_isEqual(left, right);

      case TokenType.equalEqual:
        return _isEqual(left, right);

      default:
        return null;
    }
  }

  @override
  Object? visitCallExpr(Call expr) {
    final Object? callee = evaluate(expr.callee);

    final List<Object?> arguments = [];
    for (final Expr argument in expr.arguments) {
      arguments.add(evaluate(argument));
    }

    if (callee is! S33Callable) {
      throw RuntimeError(expr.paren, 'Can only call functions and classes.');
    }

    if (arguments.length != callee.arity) {
      throw RuntimeError(
        expr.paren,
        'Expected ${callee.arity} arguments but got ${arguments.length}.',
      );
    }

    return callee.call(this, arguments);
  }

  /// Truthiness rule: only `false` and `nil` (`null`) are falsey.
  bool _isTruthy(Object? object) {
    if (object == null) return false;
    if (object is bool) return object;
    return true;
  }

  /// Cross-type equality: mismatched types return `false` without throwing.
  bool _isEqual(Object? a, Object? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null) return false;

    if (a is num && b is num) {
      return a.toDouble() == b.toDouble();
    }

    return a == b;
  }

  void _checkNumberOperand(Token operator, Object? operand) {
    if (operand is num) return;
    throw RuntimeError(operator, 'Operand must be a number.');
  }

  void _checkNumberOperands(Token operator, Object? left, Object? right) {
    if (left is num && right is num) return;
    throw RuntimeError(operator, 'Operands must be numbers.');
  }

  void _checkDivisionByZero(Token operator, double divisor) {
    if (divisor == 0) {
      throw RuntimeError(operator, 'Division by zero.');
    }
  }
}
