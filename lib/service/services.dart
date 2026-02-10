import 'package:math_expressions/math_expressions.dart';

class Core {
  /// 执行计算逻辑
  static String calculate(String expression) {
    if (expression.isEmpty) return "0";

    // 1. 预处理：将 UI 的符号转换为解析器识别的符号
    String finalExpression = expression.replaceAll('×', '*').replaceAll('÷', '/');

    try {
      // 2. 解析表达式 (Parser 实例调用 parse)
      Parser p = Parser();
      Expression exp = p.parse(finalExpression);

      // 3. 绑定上下文执行计算
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);

      // 4. 异常处理：如除以 0 导致的无穷大或非数字
      if (eval.isInfinite || eval.isNaN) return "爱超过了极限，无法显示!!!";

      // 5. 格式化结果
      if (eval == eval.toInt()) {
        return eval.toInt().toString(); // 整数显示 (如 5)
      } else {
        // 小数处理：最多保留 8 位，并去除末尾多余的零
        String result = eval.toStringAsFixed(8);
        return result.replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '');
      }
    } catch (e) {
      return "牛马也是有极限的....";
    }
  }
}