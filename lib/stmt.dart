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
  R visitVarStmt(VarStmt stmt);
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

class VarStmt extends Stmt {
  final Token name;
  final Expr? initializer;

  VarStmt(this.name, this.initializer);

  @override
  R accept<R>(StmtVisitor<R> visitor) => visitor.visitVarStmt(this);
}
