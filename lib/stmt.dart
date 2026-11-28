// lib/stmt.dart
import 'ast.dart';
import 'token.dart';

abstract class Stmt {
  R accept<R>(StmtVisitor<R> visitor);
}

abstract class StmtVisitor<R> {
  R visitBlockStmt(BlockStmt stmt);
  R visitDumpStmt(DumpStmt stmt);
  R visitExpressionStmt(ExpressionStmt stmt);
  R visitFunctionStmt(FunctionStmt stmt);
  R visitIfStmt(IfStmt stmt);
  R visitReturnStmt(ReturnStmt stmt);
  R visitVarStmt(VarStmt stmt);
  R visitWhileStmt(WhileStmt stmt);
}

class BlockStmt extends Stmt {
  final List<Stmt> statements;

  BlockStmt(this.statements);

  @override
  R accept<R>(StmtVisitor<R> visitor) => visitor.visitBlockStmt(this);
}

class DumpStmt extends Stmt {
  final Expr expression;

  DumpStmt(this.expression);

  @override
  R accept<R>(StmtVisitor<R> visitor) => visitor.visitDumpStmt(this);
}

class ExpressionStmt extends Stmt {
  final Expr expression;

  ExpressionStmt(this.expression);

  @override
  R accept<R>(StmtVisitor<R> visitor) => visitor.visitExpressionStmt(this);
}

class FunctionStmt extends Stmt {
  final Token name;
  final List<Token> params;
  final List<Stmt> body;

  FunctionStmt(this.name, this.params, this.body);

  @override
  R accept<R>(StmtVisitor<R> visitor) => visitor.visitFunctionStmt(this);
}

class IfStmt extends Stmt {
  final Expr condition;
  final Stmt thenBranch;
  final Stmt? elseBranch;

  IfStmt(this.condition, this.thenBranch, this.elseBranch);

  @override
  R accept<R>(StmtVisitor<R> visitor) => visitor.visitIfStmt(this);
}

class ReturnStmt extends Stmt {
  final Token keyword;
  final Expr? value;

  ReturnStmt(this.keyword, this.value);

  @override
  R accept<R>(StmtVisitor<R> visitor) => visitor.visitReturnStmt(this);
}

class VarStmt extends Stmt {
  final Token name;
  final Expr? initializer;

  VarStmt(this.name, this.initializer);

  @override
  R accept<R>(StmtVisitor<R> visitor) => visitor.visitVarStmt(this);
}

class WhileStmt extends Stmt {
  final Expr condition;
  final Stmt body;

  WhileStmt(this.condition, this.body);

  @override
  R accept<R>(StmtVisitor<R> visitor) => visitor.visitWhileStmt(this);
}
