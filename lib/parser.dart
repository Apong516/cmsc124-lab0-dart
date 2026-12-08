// lib/parser.dart
import 'dart:io';
import 'ast.dart';
import 'stmt.dart';
import 'token.dart';

class _ParseError implements Exception {}

class Parser {
  final List<Token> tokens;
  int _current = 0;
  bool hadError = false;

  // Used to prevent Lab 2 and Lab 3 expressions from crossing lines.
  int? _expressionLine;

  Parser(this.tokens);

  /// Lab 4+ entry point: parses a sequence of declarations and statements.
  List<Stmt> parseStatements() {
    List<Stmt> statements = [];

    while (!_isAtEnd()) {
      Stmt? stmt = _declaration();

      if (stmt != null) {
        statements.add(stmt);
      }
    }

    return statements;
  }

  /// Lab 2 & 3 entry point: parses standalone expressions line by line.
  List<Expr> parseExpressions() {
    List<Expr> expressions = [];

    while (!_isAtEnd()) {
      int currentLine = _peek().line;
      _expressionLine = currentLine;

      try {
        Expr expr = _expression();

        // Reject leftover tokens on the same line.
        if (!_isAtEnd() && _peek().line == currentLine) {
          throw _error(
            _peek(),
            "Unexpected token '${_peek().lexeme}'.",
          );
        }

        expressions.add(expr);
      } on _ParseError {
        // Recover to the next line after a syntax error.
        while (!_isAtEnd() && _peek().line == currentLine) {
          _advance();
        }
      }

      _expressionLine = null;
    }

    return expressions;
  }

  /// Single-expression helper preserved for compatibility.
  Expr? parse() {
    try {
      Expr expr = _expression();

      if (!_isAtEnd()) {
        throw _error(_peek(), "Expect end of expression.");
      }

      return expr;
    } on _ParseError {
      return null;
    }
  }

  // --- Statements & Declarations (Lab 4) ---

  Stmt? _declaration() {
    try {
      if (_match([TokenType.keywordLet])) {
        return _varDeclaration();
      }

      return _statement();
    } on _ParseError {
      _synchronize();
      return null;
    }
  }

  Stmt _varDeclaration() {
    Token name = _consume(
      TokenType.identifier,
      "Expect variable name.",
    );

    Expr? initializer;

    if (_match([TokenType.equal])) {
      initializer = _expression();
    }

    _consume(
      TokenType.semicolon,
      "Expect ';' after variable declaration.",
    );

    return VarStmt(name, initializer);
  }

  Stmt _statement() {
    if (_match([TokenType.keywordDump])) {
      return _dumpStatement();
    }

    if (_match([TokenType.leftBrace])) {
      return BlockStmt(_block());
    }

    return _expressionStatement();
  }

  Stmt _dumpStatement() {
    Expr value = _expression();

    _consume(
      TokenType.semicolon,
      "Expect ';' after value.",
    );

    return DumpStmt(value);
  }

  List<Stmt> _block() {
    List<Stmt> statements = [];

    while (!_check(TokenType.rightBrace) && !_isAtEnd()) {
      Stmt? stmt = _declaration();

      if (stmt != null) {
        statements.add(stmt);
      }
    }

    _consume(
      TokenType.rightBrace,
      "Expect '}' after block.",
    );

    return statements;
  }

  Stmt _expressionStatement() {
    Expr expr = _expression();

    _consume(
      TokenType.semicolon,
      "Expect ';' after expression.",
    );

    return ExpressionStmt(expr);
  }

  // --- Expressions (Precedence Hierarchy) ---

  Expr _expression() {
    return _assignment();
  }

  Expr _assignment() {
    Expr expr = _logicalOr();

    if (_match([TokenType.equal])) {
      Token equals = _previous();
      Expr value = _assignment();

      if (expr is Variable) {
        return Assign(expr.name, value);
      }

      throw _error(
        equals,
        "Invalid assignment target.",
      );
    }

    return expr;
  }

  Expr _logicalOr() {
    Expr expr = _logicalAnd();

    while (_match([TokenType.orOr])) {
      Token operator = _previous();
      Expr right = _logicalAnd();

      expr = Binary(expr, operator, right);
    }

    return expr;
  }

  Expr _logicalAnd() {
    Expr expr = _equality();

    while (_match([TokenType.andAnd])) {
      Token operator = _previous();
      Expr right = _equality();

      expr = Binary(expr, operator, right);
    }

    return expr;
  }

  Expr _equality() {
    Expr expr = _comparison();

    while (_match([
      TokenType.bangEqual,
      TokenType.equalEqual,
    ])) {
      Token operator = _previous();
      Expr right = _comparison();

      expr = Binary(expr, operator, right);
    }

    return expr;
  }

  Expr _comparison() {
    Expr expr = _term();

    while (_match([
      TokenType.greater,
      TokenType.greaterEqual,
      TokenType.less,
      TokenType.lessEqual,
    ])) {
      Token operator = _previous();
      Expr right = _term();

      expr = Binary(expr, operator, right);
    }

    return expr;
  }

  Expr _term() {
    Expr expr = _factor();

    while (_match([
      TokenType.minus,
      TokenType.plus,
    ])) {
      Token operator = _previous();
      Expr right = _factor();

      expr = Binary(expr, operator, right);
    }

    return expr;
  }

  Expr _factor() {
    Expr expr = _unary();

    while (_match([
      TokenType.slash,
      TokenType.star,
      TokenType.percent,
    ])) {
      Token operator = _previous();
      Expr right = _unary();

      expr = Binary(expr, operator, right);
    }

    return expr;
  }

  Expr _unary() {
    if (_match([
      TokenType.bang,
      TokenType.minus,
    ])) {
      Token operator = _previous();
      Expr right = _unary();

      return Unary(operator, right);
    }

    return _primary();
  }

  Expr _primary() {
    if (_match([TokenType.boolean])) {
      return Literal(_previous().literal);
    }

    if (_match([TokenType.nil])) {
      return Literal(null);
    }

    if (_match([
      TokenType.number,
      TokenType.string,
      TokenType.colorHex,
      TokenType.frameDuration,
      TokenType.timeDuration,
      TokenType.angleDegree,
      TokenType.angleRadian,
      TokenType.frameRate,
    ])) {
      return Literal(_previous().literal);
    }

    if (_match([TokenType.identifier])) {
      return Variable(_previous());
    }

    if (_match([TokenType.leftParen])) {
      Expr expr = _expression();

      _consume(
        TokenType.rightParen,
        "Expect ')' after expression.",
      );

      return Grouping(expr);
    }

    throw _error(
      _peek(),
      "Expect expression.",
    );
  }

  // --- Parser Helpers & Error Recovery ---

  bool _match(List<TokenType> types) {
    for (TokenType type in types) {
      if (_check(type)) {
        _advance();
        return true;
      }
    }

    return false;
  }

  Token _consume(TokenType type, String message) {
    if (_check(type)) {
      return _advance();
    }

    throw _error(_peek(), message);
  }

  bool _check(TokenType type) {
    if (_isAtEnd()) {
      return false;
    }

    return _peek().type == type;
  }

  Token _advance() {
    if (!_isAtEnd()) {
      _current++;
    }

    return _previous();
  }

  bool _isAtEnd() {
    if (_peek().type == TokenType.eof) {
      return true;
    }

    // Expression parsing must stop when the next line is reached.
    if (_expressionLine != null && _peek().line > _expressionLine!) {
      return true;
    }

    return false;
  }

  Token _peek() => tokens[_current];

  Token _previous() => tokens[_current - 1];

  _ParseError _error(Token token, String message) {
    hadError = true;

    if (token.type == TokenType.eof) {
      stderr.writeln(
        "[line ${token.line}] Error at end: $message",
      );
    } else {
      stderr.writeln(
        "[line ${token.line}] Error at '${token.lexeme}': $message",
      );
    }

    return _ParseError();
  }

  void _synchronize() {
    _advance();

    while (!_isAtEnd()) {
      if (_previous().type == TokenType.semicolon) {
        return;
      }

      switch (_peek().type) {
        case TokenType.keywordLet:
        case TokenType.keywordDump:
        case TokenType.keywordIf:
        case TokenType.keywordFor:
        case TokenType.keywordWhile:
        case TokenType.keywordDef:
          return;
        default:
          break;
      }

      _advance();
    }
  }
}
