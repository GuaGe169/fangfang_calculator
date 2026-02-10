import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'dart:math';

import '../../service/services.dart';
import '../components/button.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<StatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final FlutterTts _flutterTts = FlutterTts();
  String expression = "";
  String result = "0";
  bool _isEvaluated = false;

  late AnimationController _shakeController;
  final List<String> customErrorMessages = ["爱超过了极限，无法显示!!!", "牛马也是有极限的..."];

  @override
  void initState() {
    super.initState();
    _initTts();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  void _triggerShake() {
    _shakeController.forward(from: 0.0);
  }

  void _initTts() async {
    await _flutterTts.setLanguage("zh-CN");
    List<dynamic> voices = await _flutterTts.getVoices;
    try {
      var myVoice = voices.firstWhere(
            (v) => v["locale"].toString().contains("zh") &&
            v["name"].toString().toLowerCase().contains("female"),
        orElse: () => null,
      );
      if (myVoice != null) {
        await _flutterTts.setVoice({"name": myVoice["name"], "locale": myVoice["locale"]});
      }
    } catch (e) {
      if (kDebugMode) print("语音配置异常");
    }
    await _flutterTts.setPitch(0.05);
    await _flutterTts.setSpeechRate(0.6);
    await _flutterTts.speak("瓜哥准备为你算账啦");
  }

  void _speak(String text) async {
    String toSpeak = text;
    if (text == 'AC') toSpeak = "全部清空了哟";
    if (text == 'DEL') toSpeak = "删掉啦";
    if (text == '.') toSpeak = "点";
    if (text == '÷') toSpeak = "除以";
    if (text == '×') toSpeak = "乘以";
    if (text == '+') toSpeak = "加";
    if (text == '-') toSpeak = "减";

    if (customErrorMessages.contains(text)) {
      toSpeak = text;
    } else if (text == '=') {
      toSpeak = "结果出来啦，是 $result";
    } else if (text == '罗小芳专用计算器') {
      toSpeak = "瓜哥只爱小芳芳";
    }

    await _flutterTts.stop();
    await _flutterTts.speak(toSpeak);
  }

  @override
  Widget build(BuildContext context) {
    bool isError = customErrorMessages.contains(result);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F2),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Image.asset('assets/icons/app_logo.png', width: 40, height: 40),
            ),

            // --- 显示区域 ---
            Expanded(
              flex: 3,
              child: AnimatedBuilder(
                animation: _shakeController,
                builder: (context, child) {
                  final double offset = sin(_shakeController.value * 10 * pi) * 10;
                  return Transform.translate(
                    offset: Offset(offset, 0),
                    child: child,
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                  // 使用 Stack 让报错文字在空出来的区域可以自由定位，或者简单的 Column 居中切换
                  child: Column(
                    mainAxisAlignment: isError ? MainAxisAlignment.center : MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (!isError)
                        SizedBox(
                          width: double.infinity,
                          height: 40,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                expression.isEmpty ? " " : expression,
                                style: TextStyle(
                                  fontSize: 28,
                                  color: Colors.grey[400],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),

                      if (!isError) const SizedBox(height: 10),

                      // 结果显示/报错吐槽
                      SizedBox(
                        width: double.infinity,
                        height: 100,
                        child: Align(
                          alignment: isError ? Alignment.center : Alignment.centerRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              result,
                              style: TextStyle(
                                fontSize: isError ? 45 : 90, // 报错时缩小到 45
                                fontWeight: FontWeight.w900,
                                color: isError ? Colors.redAccent : const Color(0xFFE69A5D),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // --- 按键区域 ---
            Expanded(
              flex: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                child: Column(
                  children: [
                    _buildRow(['AC', '罗小芳专用计算器', 'DEL']),
                    _buildRow(['7', '8', '9', '÷']),
                    _buildRow(['4', '5', '6', '×']),
                    _buildRow(['1', '2', '3', '-']),
                    _buildRow(['0', '.', '=', '+']),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(List<String> labels) {
    return Expanded(
      child: Row(
        children: labels.map((label) {
          if (label == '罗小芳专用计算器') {
            return Expanded(
              flex: 2,
              child: AspectRatio(
                aspectRatio: 2.1,
                child: GestureDetector(
                  onTap: () => _handlePress(label),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D2D2D),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: const [BoxShadow(color: Colors.black12, offset: Offset(0, 4), blurRadius: 0)],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFFFFB6C1)),
                    ),
                  ),
                ),
              ),
            );
          }

          Color bg = const Color(0xFFE8E8E2);
          Color txt = const Color(0xFF434343);
          if (['AC', 'DEL', '='].contains(label)) {
            bg = const Color(0xFF2D2D2D);
            txt = Colors.white;
          } else if (['÷', '×', '-', '+'].contains(label)) {
            bg = const Color(0xFFE69A5D);
            txt = Colors.white;
          }

          return Expanded(
            flex: 1,
            child: AspectRatio(
              aspectRatio: 1.0,
              child: MyButton(
                buttonText: label,
                backgroundColor: bg,
                textColor: txt,
                onTap: () => _handlePress(label),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _handlePress(String label) {
    HapticFeedback.lightImpact();

    const operators = ['÷', '×', '-', '+'];
    const digits = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];

    setState(() {
      if (label == 'AC') {
        expression = "";
        result = "0";
        _isEvaluated = false;
        _speak('AC');
        return;
      }

      if (label == 'DEL') {
        if (_isEvaluated || customErrorMessages.contains(result)) {
          expression = "";
          result = "0";
          _isEvaluated = false;
        } else if (expression.isNotEmpty) {
          expression = expression.substring(0, expression.length - 1);
        }
        _speak('DEL');
        return;
      }

      if (label == '=') {
        if (expression.isEmpty) return;
        String calcResult = Core.calculate(expression);

        if (customErrorMessages.contains(calcResult)) {
          result = calcResult;
          _triggerShake();
          _isEvaluated = true;
          _speak(calcResult); // 播报吐槽
        } else {
          result = calcResult;
          expression = result;
          _isEvaluated = true;
          _speak('='); // 播报结果
        }
        return;
      }

      if (label == '罗小芳专用计算器') {
        _speak(label);
        return;
      }

      if (operators.contains(label) || label == '.') {
        if (customErrorMessages.contains(result)) return;
        if (_isEvaluated) _isEvaluated = false;

        String lastChar = expression.isNotEmpty ? expression.substring(expression.length - 1) : "";
        if (operators.contains(lastChar)) {
          expression = expression.substring(0, expression.length - 1) + label;
        } else if (lastChar != '.' && expression.isNotEmpty) {
          expression += label;
        }
        _speak(label);
        return;
      }

      if (digits.contains(label)) {
        if (customErrorMessages.contains(result) || _isEvaluated) {
          expression = label;
          result = "0";
          _isEvaluated = false;
        } else {
          if (expression.length < 30) expression += label;
        }
        _speak(label);
      }
    });
  }
}