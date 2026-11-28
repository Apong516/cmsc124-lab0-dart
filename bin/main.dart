import 'dart:io';
import 'package:cmsc124_lab0_dart/scanner.dart';
import 'package:cmsc124_lab0_dart/token.dart';
import 'package:cmsc124_lab0_dart/parser.dart';
import 'package:cmsc124_lab0_dart/ast.dart';
import 'package:cmsc124_lab0_dart/ast_printer.dart';
import 'package:cmsc124_lab0_dart/interpreter.dart';
import 'package:cmsc124_lab0_dart/runtime_error.dart';

final Interpreter _interpreter = Interpreter();

void main(List<String> args) {
  if (args.isEmpty) {
    runRepl();
  } else if (args.length == 2 &&
      (args[0] == '--tokenize' ||
          args[0] == '--parse' ||
          args[0] == '--eval')) {
    runFile(args[0], args[1]);
  } else {
    stderr.writeln("Usage: run [--tokenize|--parse|--eval] <file>");
    exit(65);
  }
}

void runFile(String flag, String path) {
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
      // Prevent any unexpected host-language exception from leaking a stack trace
      stderr.writeln("Runtime error: $error");
      exit(70);
    }
  }
}

void runRepl() {
  while (true) {
    stdout.write("> ");
    String? line = stdin.readLineSync();
    if (line == null) break;
    if (line.trim().isEmpty) continue;

    Scanner scanner = Scanner(line);
    List<Token> tokens = scanner.scanTokens();

    if (scanner.hadError) continue;

    Parser parser = Parser(tokens);
    List<Expr> expressions = parser.parseExpressions();

    if (parser.hadError) continue;

    try {
      for (Expr expression in expressions) {
        Object? value = _interpreter.evaluate(expression);
        print(_interpreter.stringify(value));
      }
    } on RuntimeError catch (error) {
      stderr.writeln(error.toString());
    } catch (error) {
      stderr.writeln("Runtime error: $error");
    }
  }
}
