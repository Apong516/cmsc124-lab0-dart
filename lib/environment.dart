// lib/environment.dart
import 'runtime_error.dart';
import 'token.dart';

class Environment {
  final Environment? enclosing;
  final Map<String, Object?> _values = {};

  Environment([this.enclosing]);

  /// Defines a new variable or updates it in the current scope.
  void define(String name, Object? value) {
    _values[name] = value;
  }

  /// Looks up a variable, walking up the enclosing scope chain if not found locally.
  Object? get(Token name) {
    if (_values.containsKey(name.lexeme)) {
      return _values[name.lexeme];
    }

    if (enclosing != null) {
      return enclosing!.get(name);
    }

    throw RuntimeError(name, "Undefined variable '${name.lexeme}'.");
  }

  /// Assigns a new value to an existing variable in the nearest enclosing scope where it was declared.
  void assign(Token name, Object? value) {
    if (_values.containsKey(name.lexeme)) {
      _values[name.lexeme] = value;
      return;
    }

    if (enclosing != null) {
      enclosing!.assign(name, value);
      return;
    }

    throw RuntimeError(name, "Undefined variable '${name.lexeme}'.");
  }
}
