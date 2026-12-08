import 'dart:io';
import 'ast.dart';
import 'stmt.dart';
import 'token.dart';

class _ParseError implements Exception {}

class Parser {
  final List<Token> tokens;
  int _current = 0;
  bool hadError = false;
  bool _inFunction = false;

  // Used to prevent Lab 2 and Lab 3 expressions from crossing lines.
  int? _expressionLine;

  Parser(this.tokens);

  /// Lab 4 & 5 entry point: parses a sequence of declarations and statements.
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

  // --- Declarations & Statements (Labs 4 & 5) ---

  Stmt? _declaration() {
    try {
      if (_match([TokenType.keywordDef])) return _function("function");
      if (_match([TokenType.keywordLet])) return _varDeclaration();

      return _statement();
    } on _ParseError {
      _synchronize();
      return null;
    }
  }

  Stmt _function(String kind) {
    Token name = _consume(TokenType.identifier, "Expect $kind name.");
    _consume(TokenType.leftParen, "Expect '(' after $kind name.");

    List<Token> parameters = [];
    if (!_check(TokenType.rightParen)) {
      do {
        if (parameters.length >= 255) {
          _error(_peek(), "Can't have more than 255 parameters.");
        }

        parameters.add(
          _consume(TokenType.identifier, "Expect parameter name."),
        );
      } while (_match([TokenType.comma]));
    }

    _consume(TokenType.rightParen, "Expect ')' after parameters.");
    _consume(TokenType.leftBrace, "Expect '{' before $kind body.");

    bool previousInFunction = _inFunction;
    _inFunction = true;

    List<Stmt> body;
    try {
      body = _block();
    } finally {
      _inFunction = previousInFunction;
    }

    return FunctionStmt(name, parameters, body);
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
    if (_match([TokenType.keywordFor])) return _forStatement();
    if (_match([TokenType.keywordIf])) return _ifStatement();
    if (_match([TokenType.keywordDump])) return _dumpStatement();
    if (_match([TokenType.keywordReturn])) return _returnStatement();
    if (_match([TokenType.keywordWhile])) return _whileStatement();
    if (_match([TokenType.leftBrace])) return BlockStmt(_block());

    return _expressionStatement();
  }

  Stmt _forStatement() {
    _consume(TokenType.leftParen, "Expect '(' after 'for'.");

    Stmt? initializer;

    if (_match([TokenType.semicolon])) {
      initializer = null;
    } else if (_match([TokenType.keywordLet])) {
      initializer = _varDeclaration();
    } else {
      initializer = _expressionStatement();
    }

    Expr? condition;

    if (!_check(TokenType.semicolon)) {
      condition = _expression();
    }

    _consume(TokenType.semicolon, "Expect ';' after loop condition.");

    Expr? increment;

    if (!_check(TokenType.rightParen)) {
      increment = _expression();
    }

    _consume(TokenType.rightParen, "Expect ')' after for clauses.");

    Stmt body = _statement();

    if (increment != null) {
      body = BlockStmt([body, ExpressionStmt(increment)]);
    }

    condition ??= Literal(true);
    body = WhileStmt(condition, body);

    if (initializer != null) {
      body = BlockStmt([initializer, body]);
    }

    return body;
  }

  Stmt _ifStatement() {
    _consume(TokenType.leftParen, "Expect '(' after 'if'.");

    Expr condition = _expression();

    _consume(TokenType.rightParen, "Expect ')' after if condition.");

    Stmt thenBranch = _statement();
    Stmt? elseBranch;

    if (_match([TokenType.keywordElse])) {
      elseBranch = _statement();
    }

    return IfStmt(condition, thenBranch, elseBranch);
  }

  Stmt _dumpStatement() {
    Expr value = _expression();

    _consume(
      TokenType.semicolon,
      "Expect ';' after value.",
    );

    return DumpStmt(value);
  }

  Stmt _returnStatement() {
    Token keyword = _previous();

    if (!_inFunction) {
      _error(keyword, "Can't return from top-level code.");
    }

    Expr? value;

    if (!_check(TokenType.semicolon)) {
      value = _expression();
    }

    _consume(TokenType.semicolon, "Expect ';' after return value.");

    return ReturnStmt(keyword, value);
  }

  Stmt _whileStatement() {
    _consume(TokenType.leftParen, "Expect '(' after 'while'.");

    Expr condition = _expression();

    _consume(TokenType.rightParen, "Expect ')' after condition.");

    Stmt body = _statement();

    return WhileStmt(condition, body);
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

    return _call();
  }

  Expr _call() {
    Expr expr = _primary();

    while (true) {
      if (_match([TokenType.leftParen])) {
        expr = _finishCall(expr);
      } else {
        break;
      }
    }

    return expr;
  }

  Expr _finishCall(Expr callee) {
    List<Expr> arguments = [];

    if (!_check(TokenType.rightParen)) {
      do {
        if (arguments.length >= 255) {
          _error(_peek(), "Can't have more than 255 arguments.");
        }

        arguments.add(_expression());
      } while (_match([TokenType.comma]));
    }

    Token paren = _consume(
      TokenType.rightParen,
      "Expect ')' after arguments.",
    );

    return Call(callee, paren, arguments);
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
        case TokenType.keywordReturn:
          return;
        default:
          break;
      }

      _advance();
    }
  }
}
