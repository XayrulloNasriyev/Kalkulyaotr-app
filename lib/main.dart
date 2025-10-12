import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Roboto',
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});
  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _expression = '';
  String _result = '0';

  void _onPressed(String value) {
    setState(() {
      if (value == 'C') {
        _expression = '';
        _result = '0';
      } else if (value == 'CE') {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
      } else if (value == '=') {
        _calculateResult();
      } else if (value == '%') {
        _applyPercent();
      } else {
        _expression += value;
      }
    });
  }

  void _applyPercent() {
    // Try evaluate current expression; if success divide by 100
    try {
      final exp = _expression.replaceAll('×', '*').replaceAll('÷', '/');
      final parser = Parser();
      final contextModel = ContextModel();
      final parsed = parser.parse(exp);
      final eval = parsed.evaluate(EvaluationType.REAL, contextModel);
      final percent = eval / 100.0;
      _result = _formatNumber(percent);
      _expression = _result;
    } catch (e) {
      // fallback: append '/100'
      _expression += '/100';
    }
  }

  void _calculateResult() {
    try {
      String exp = _expression;
      exp = exp.replaceAll('×', '*').replaceAll('÷', '/').replaceAll('−', '-');
      // Prevent trailing operators
      if (exp.isEmpty) return;
      final lastChar = exp[exp.length - 1];
      if ('+-*/.'.contains(lastChar)) {
        exp = exp.substring(0, exp.length - 1);
      }
      final parser = Parser();
      final contextModel = ContextModel();
      final parsed = parser.parse(exp);
      final eval = parsed.evaluate(EvaluationType.REAL, contextModel);
      _result = _formatNumber(eval);
      _expression = _result;
    } catch (e) {
      _result = 'Error';
    }
  }

  String _formatNumber(dynamic num) {
    if (num is double) {
      if (num == num.roundToDouble()) {
        return num.toInt().toString();
      } else {
        // limit to 8 decimal places trim zeros
        return num.toStringAsFixed(8).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
      }
    }
    return num.toString();
  }

  Widget _buildButton(String label, {double size = 64, Color? bg, Color? fg, void Function()? onTap}) {
    final child = Center(
      child: Text(
        label,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: fg ?? Colors.black87,
        ),
      ),
    );

    return GestureDetector(
      onTap: onTap ?? () => _onPressed(label),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bg ?? Colors.grey[100],
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final backgroundGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFF6C1C1),
        Color(0xFFF1B5B5),
      ],
    );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: backgroundGradient),
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            const Text(
              'A simple calculator app',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                shadows: [
                  Shadow(blurRadius: 6, color: Colors.black26, offset: Offset(0, 2))
                ],
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Container(
                width: 360,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))
                  ],
                ),
                child: Column(
                  children: [
                    // Display
                    SizedBox(
                      height: 90,
                      child: Stack(
                        children: [
                          Positioned(
                            right: 0,
                            top: 8,
                            child: Text(
                              _expression,
                              style: const TextStyle(fontSize: 14, color: Colors.black54),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 8,
                            child: Text(
                              _result,
                              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Buttons area
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left: grid of control + numbers
                        Expanded(
                          child: Column(
                            children: [
                              // Top row: C, CE, %
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  _buildButton('C', bg: Colors.grey[200], fg: Colors.black),
                                  _buildButton('CE', bg: Colors.grey[200], fg: Colors.black),
                                  _buildButton('%', bg: Colors.grey[200], fg: Colors.black),
                                ],
                              ),
                              const SizedBox(height: 18),
                              // Numbers grid (4x3)
                              Wrap(
                                spacing: 28,
                                runSpacing: 18,
                                children: [
                                  // row 1: 7 8 9
                                  _numButton('7'),
                                  _numButton('8'),
                                  _numButton('9'),
                                  // row 2: 4 5 6
                                  _numButton('4'),
                                  _numButton('5'),
                                  _numButton('6'),
                                  // row 3: 1 2 3
                                  _numButton('1'),
                                  _numButton('2'),
                                  _numButton('3'),
                                  // row 4: 0 (centered)
                                  SizedBox(width: 64),
                                  _numButton('0'),
                                  SizedBox(width: 64),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Right: vertical operators column
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const SizedBox(height: 10),
                            _buildButton('÷', bg: const Color(0xFFD97777), fg: Colors.white),
                            const SizedBox(height: 18),
                            _buildButton('×', bg: const Color(0xFFD97777), fg: Colors.white),
                            const SizedBox(height: 18),
                            _buildButton('-', bg: const Color(0xFFD97777), fg: Colors.white),
                            const SizedBox(height: 18),
                            _buildButton('+', bg: const Color(0xFFD97777), fg: Colors.white),
                            const SizedBox(height: 18),
                            _buildButton('=', bg: const Color(0xFFD97777), fg: Colors.white, onTap: () => _onPressed('=')),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _numButton(String val) {
    return GestureDetector(
      onTap: () => _onPressed(val),
      child: Container(
        width: 64,
        height: 64,
        alignment: Alignment.center,
        child: Text(
          val,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
