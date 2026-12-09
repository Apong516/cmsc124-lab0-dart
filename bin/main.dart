// bin/main.dart
import 'dart:io';
import 'package:cmsc124_lab0_dart/scanner.dart';
import 'package:cmsc124_lab0_dart/token.dart';
import 'package:cmsc124_lab0_dart/parser.dart';
import 'package:cmsc124_lab0_dart/ast.dart';
import 'package:cmsc124_lab0_dart/ast_printer.dart';
import 'package:cmsc124_lab0_dart/stmt.dart';
import 'package:cmsc124_lab0_dart/interpreter.dart';
import 'package:cmsc124_lab0_dart/runtime_error.dart';

final Interpreter _interpreter = Interpreter();

void main(List<String> args) {
  if (args.isEmpty) {
    runRepl();
  } else if (args.length == 1) {
    runProgram(args[0]);
  } else if (args.length == 2 &&
      (args[0] == '--tokenize' ||
          args[0] == '--parse' ||
          args[0] == '--eval')) {
    runFlagFile(args[0], args[1]);
  } else {
    stderr.writeln("Usage: run [--tokenize|--parse|--eval] <file>");
    exit(65);
  }
}

/// Executes a full Smooth33 program (Lab 4 & Lab 5: `./run <file>`).
void runProgram(String path) {
  File file = File(path);
  if (!file.existsSync()) {
    stderr.writeln("File not found: $path");
    exit(65);
  }

  String source = file.readAsStringSync();
  Scanner scanner = Scanner(source);
  List<Token> tokens = scanner.scanTokens();

  if (scanner.hadError) {
    exit(65);
  }

  Parser parser = Parser(tokens);
  List<Stmt> statements = parser.parseStatements();

  if (parser.hadError) {
    exit(65);
  }

  try {
    _interpreter.interpret(statements);
    exit(0);
  } on RuntimeError catch (error) {
    stderr.writeln(error.toString());
    exit(70);
  } catch (error) {
    stderr.writeln("Runtime error: $error");
    exit(70);
  }
}

/// Handles single-flag modes (`--tokenize`, `--parse`, `--eval`).
void runFlagFile(String flag, String path) {
  File file = File(path);
  if (!file.existsSync()) {
    stderr.writeln("File not found: $path");
    exit(65);
  }

  String source = file.readAsStringSync();
  Scanner scanner = Scanner(source);
  List<Token> tokens = scanner.scanTokens();

  if (scanner.hadError) {
    exit(65);
  }

  if (flag == '--tokenize') {
    for (Token token in tokens) {
      print(token);
    }
    exit(0);
  }

  Parser parser = Parser(tokens);
  List<Expr> expressions = parser.parseExpressions();

  if (parser.hadError) {
    exit(65);
  }

  if (flag == '--parse') {
    AstPrinter printer = AstPrinter();
    for (Expr expression in expressions) {
      print(printer.print(expression));
    }
    exit(0);
  } else if (flag == '--eval') {
    try {
      for (Expr expression in expressions) {
        Object? value = _interpreter.evaluate(expression);
        print(_interpreter.stringify(value));
      }
      exit(0);
    } on RuntimeError catch (error) {
      stderr.writeln(error.toString());
      exit(70);
    } catch (error) {
      stderr.writeln("Runtime error: $error");
      exit(70);
    }
  }
}

/// Interactive REPL supporting statements (`def`, `let`, `if`, `while`, `for`, `dump`, `{ ... }`) and bare expressions.
void runRepl() {
  while (true) {
    stdout.write("> ");
    String? line = stdin.readLineSync();
    if (line == null) break;
    if (line.trim().isEmpty) continue;

    Scanner scanner = Scanner(line);
    List<Token> tokens = scanner.scanTokens();

    if (scanner.hadError) continue;

    String trimmed = line.trim();
    bool looksLikeStmt = trimmed.endsWith(';') ||
        trimmed.endsWith('}') ||
        trimmed.startsWith('let ') ||
        trimmed.startsWith('dump ') ||
        trimmed.startsWith('def ') ||
        trimmed.startsWith('if ') ||
        trimmed.startsWith('if(') ||
        trimmed.startsWith('while ') ||
        trimmed.startsWith('while(') ||
        trimmed.startsWith('for ') ||
        trimmed.startsWith('for(');

    try {
      if (looksLikeStmt) {
        Parser parser = Parser(tokens);
        List<Stmt> statements = parser.parseStatements();
        if (parser.hadError) continue;
        _interpreter.interpret(statements);
      } else {
        Parser parser = Parser(tokens);
        List<Expr> expressions = parser.parseExpressions();
        if (parser.hadError) continue;
        for (Expr expression in expressions) {
          Object? value = _interpreter.evaluate(expression);
          print(_interpreter.stringify(value));
        }
      }
    } on RuntimeError catch (error) {
      stderr.writeln(error.toString());
    } catch (error) {
      stderr.writeln("Runtime error: $error");
    }
  }
}
