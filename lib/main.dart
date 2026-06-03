import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => CalculatorProvider(),
      child: const CalculatorApp(),
    ),
  );
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Scientific Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xffff9f0a)),
        fontFamily: 'SF Pro Display',
        useMaterial3: true,
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorProvider extends ChangeNotifier {
  String _display = '0';
  double? _storedValue;
  String? _pendingOperator;
  bool _startsNewNumber = true;
  bool _isRadians = false;

  String get display => _display;
  bool get isRadians => _isRadians;

  void press(String value) {
    if (_isDigit(value)) {
      _inputDigit(value);
    } else if (value == '.') {
      _inputDecimal();
    } else if (value == 'AC') {
      _clear();
    } else if (value == '+/-') {
      _toggleSign();
    } else if (value == '%') {
      _percent();
    } else if (value == '=') {
      _calculate();
    } else if (_isOperator(value)) {
      _setOperator(value);
    } else {
      _applyScientific(value);
    }

    notifyListeners();
  }

  void _inputDigit(String digit) {
    if (_startsNewNumber || _display == 'Error') {
      _display = digit;
      _startsNewNumber = false;
      return;
    }

    if (_display == '0') {
      _display = digit;
    } else if (_display.replaceAll('-', '').replaceAll('.', '').length < 12) {
      _display += digit;
    }
  }

  void _inputDecimal() {
    if (_startsNewNumber || _display == 'Error') {
      _display = '0.';
      _startsNewNumber = false;
      return;
    }

    if (!_display.contains('.')) {
      _display += '.';
    }
  }

  void _clear() {
    _display = '0';
    _storedValue = null;
    _pendingOperator = null;
    _startsNewNumber = true;
  }

  void _toggleSign() {
    if (_display == '0' || _display == 'Error') {
      return;
    }

    _display = _display.startsWith('-')
        ? _display.substring(1)
        : '-$_display';
  }

  void _percent() {
    final value = _currentValue();
    _display = _format(value / 100);
    _startsNewNumber = true;
  }

  void _setOperator(String operator) {
    if (_storedValue != null && !_startsNewNumber) {
      _calculate();
    }

    _storedValue = _currentValue();
    _pendingOperator = operator;
    _startsNewNumber = true;
  }

  void _calculate() {
    if (_storedValue == null || _pendingOperator == null) {
      return;
    }

    final left = _storedValue!;
    final right = _currentValue();
    double result;

    switch (_pendingOperator) {
      case '+':
        result = left + right;
      case '-':
        result = left - right;
      case 'x':
        result = left * right;
      case '÷':
        if (right == 0) {
          _showError();
          return;
        }
        result = left / right;
      default:
        return;
    }

    _display = _format(result);
    _storedValue = null;
    _pendingOperator = null;
    _startsNewNumber = true;
  }

  void _applyScientific(String function) {
    final value = _currentValue();
    double result;

    switch (function) {
      case 'Rad':
      case 'Deg':
        _isRadians = !_isRadians;
        return;
      case 'sin':
        result = math.sin(_angle(value));
      case 'cos':
        result = math.cos(_angle(value));
      case 'tan':
        result = math.tan(_angle(value));
      case 'ln':
        if (value <= 0) {
          _showError();
          return;
        }
        result = math.log(value);
      case 'log':
        if (value <= 0) {
          _showError();
          return;
        }
        result = math.log(value) / math.ln10;
      case 'sqrt':
        if (value < 0) {
          _showError();
          return;
        }
        result = math.sqrt(value);
      case 'x²':
        result = value * value;
      case '1/x':
        if (value == 0) {
          _showError();
          return;
        }
        result = 1 / value;
      case 'π':
        result = math.pi;
      case 'e':
        result = math.e;
      default:
        return;
    }

    _display = _format(result);
    _startsNewNumber = true;
  }

  double _angle(double value) {
    return _isRadians ? value : value * math.pi / 180;
  }

  double _currentValue() {
    return double.tryParse(_display) ?? 0;
  }

  void _showError() {
    _display = 'Error';
    _storedValue = null;
    _pendingOperator = null;
    _startsNewNumber = true;
  }

  String _format(double value) {
    if (value.isNaN || value.isInfinite) {
      return 'Error';
    }

    if (value.abs() >= 100000000000 || value.abs() < 0.000000001 && value != 0) {
      return value.toStringAsExponential(6);
    }

    final rounded = value.toStringAsFixed(10);
    return rounded.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  bool _isDigit(String value) => RegExp(r'^\d$').hasMatch(value);

  bool _isOperator(String value) => ['+', '-', 'x', '÷'].contains(value);
}

class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  static const List<List<String>> buttons = [
    ['Deg', 'sin', 'cos', 'tan'],
    ['π', 'ln', 'log', 'sqrt'],
    ['AC', '+/-', '%', '÷'],
    ['7', '8', '9', 'x'],
    ['4', '5', '6', '-'],
    ['1', '2', '3', '+'],
    ['0', '.', '1/x', '='],
    ['e', 'x²'],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
          child: Consumer<CalculatorProvider>(
            builder: (context, calculator, child) {
              return Column(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          calculator.display,
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 86,
                            fontWeight: FontWeight.w300,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: buttons
                          .map(
                            (row) => Expanded(
                              child: CalculatorRow(
                                labels: row
                                    .map(
                                      (label) =>
                                          label == 'Deg' && calculator.isRadians
                                          ? 'Rad'
                                          : label,
                                    )
                                    .toList(),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class CalculatorRow extends StatelessWidget {
  const CalculatorRow({super.key, required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: labels.map((label) {
          final isZero = label == '0';
          return Expanded(
            flex: isZero ? 2 : 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: CalculatorButton(label: label, isWide: isZero),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class CalculatorButton extends StatelessWidget {
  const CalculatorButton({super.key, required this.label, this.isWide = false});

  final String label;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(label);

    return SizedBox.expand(
      child: Material(
        color: style.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.read<CalculatorProvider>().press(label),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  label,
                  style: TextStyle(
                    color: style.foreground,
                    fontSize: _fontSize(label),
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _fontSize(String label) {
    if (_isScientific(label)) {
      return 23;
    }

    return 31;
  }

  ButtonStyleToken _styleFor(String label) {
    if (['÷', 'x', '-', '+', '='].contains(label)) {
      return const ButtonStyleToken(
        background: Color(0xffff9f0a),
        foreground: Colors.white,
      );
    }

    if (['AC', '+/-', '%'].contains(label)) {
      return const ButtonStyleToken(
        background: Color(0xffa5a5a5),
        foreground: Colors.black,
      );
    }

    if (_isScientific(label)) {
      return const ButtonStyleToken(
        background: Color(0xff1c1c1e),
        foreground: Color(0xfff2f2f7),
      );
    }

    return const ButtonStyleToken(
      background: Color(0xff333333),
      foreground: Colors.white,
    );
  }

  bool _isScientific(String label) {
    return ['Deg', 'Rad', 'sin', 'cos', 'tan', 'π', 'ln', 'log', 'sqrt', '1/x', 'e', 'x²']
        .contains(label);
  }
}

class ButtonStyleToken {
  const ButtonStyleToken({
    required this.background,
    required this.foreground,
  });

  final Color background;
  final Color foreground;
}
