import 'package:material_ui/material_ui.dart';

enum GameMode {
  brutal,
  addition,
  subtraction,
  multiplication,
  division,
  percentage,
  powers,
  roots,
  fractions,
  expressions,
  equations,
}

extension GameModeInfo on GameMode {
  String get key => switch (this) {
    GameMode.brutal => 'mix',
    GameMode.addition => 'add',
    GameMode.subtraction => 'sub',
    GameMode.multiplication => 'mul',
    GameMode.division => 'div',
    GameMode.percentage => 'percent',
    GameMode.powers => 'power',
    GameMode.roots => 'root',
    GameMode.fractions => 'fraction',
    GameMode.expressions => 'expression',
    GameMode.equations => 'equation',
  };

  String get title => switch (this) {
    GameMode.brutal => 'Brutal',
    GameMode.addition => 'Adição',
    GameMode.subtraction => 'Subtração',
    GameMode.multiplication => 'Multiplicação',
    GameMode.division => 'Divisão',
    GameMode.percentage => 'Porcentagem',
    GameMode.powers => 'Potenciação',
    GameMode.roots => 'Raízes',
    GameMode.fractions => 'Frações',
    GameMode.expressions => 'Expressões',
    GameMode.equations => 'Equações',
  };

  String get subtitle => switch (this) {
    GameMode.brutal => 'Todas as operações. Uma vida.',
    GameMode.addition => 'Cálculos de adição.',
    GameMode.subtraction => 'Cálculos de subtração.',
    GameMode.multiplication => 'Cálculos de multiplicação.',
    GameMode.division => 'Cálculos de divisão.',
    GameMode.percentage => 'Cálculos de porcentagem.',
    GameMode.powers => 'Cálculos de potenciação.',
    GameMode.roots => 'Cálculos de raízes.',
    GameMode.fractions => 'Operações com frações.',
    GameMode.expressions => 'Expressões com várias operações.',
    GameMode.equations => 'Equações com uma incógnita.',
  };

  String get symbol => switch (this) {
    GameMode.brutal => '☠',
    GameMode.addition => '+',
    GameMode.subtraction => '−',
    GameMode.multiplication => '×',
    GameMode.division => '÷',
    GameMode.percentage => '%',
    GameMode.powers => 'x²',
    GameMode.roots => '√',
    GameMode.fractions => '½',
    GameMode.expressions => '( )',
    GameMode.equations => 'x',
  };

  IconData get icon => switch (this) {
    GameMode.brutal => Icons.bolt_rounded,
    GameMode.addition => Icons.add_rounded,
    GameMode.subtraction => Icons.remove_rounded,
    GameMode.multiplication => Icons.close_rounded,
    GameMode.division => Icons.calculate_outlined,
    GameMode.percentage => Icons.percent_rounded,
    GameMode.powers => Icons.functions_rounded,
    GameMode.roots => Icons.search_rounded,
    GameMode.fractions => Icons.pie_chart_outline_rounded,
    GameMode.expressions => Icons.calculate_outlined,
    GameMode.equations => Icons.tune_rounded,
  };

  Color get accent => switch (this) {
    GameMode.brutal => const Color(0xFFC58B21),
    GameMode.addition => const Color(0xFF249B70),
    GameMode.subtraction => const Color(0xFF5583D7),
    GameMode.multiplication => const Color(0xFF8758C7),
    GameMode.division => const Color(0xFF168FA1),
    GameMode.percentage => const Color(0xFFDB8B35),
    GameMode.powers => const Color(0xFF4D83BC),
    GameMode.roots => const Color(0xFF509A77),
    GameMode.fractions => const Color(0xFFCC6B77),
    GameMode.expressions => const Color(0xFF7A76C8),
    GameMode.equations => const Color(0xFF4D91A5),
  };

  bool get isBrutal => this == GameMode.brutal;

  bool get hasFreeTraining => this != GameMode.brutal;
}
