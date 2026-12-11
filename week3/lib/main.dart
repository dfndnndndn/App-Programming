import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '윈도우 계산기',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black, // 바깥 여백도 검은색으로 통일
      ),
      home: const CalculatorScreen(),
      debugShowCheckedModeBanner: false, // 우측 상단 디버그 띠 제거
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _displayText = "0";

  final List<String> _buttons = [
    'C',
    '(',
    ')',
    '÷',
    '7',
    '8',
    '9',
    '×',
    '4',
    '5',
    '6',
    '-',
    '1',
    '2',
    '3',
    '+',
    'AC',
    '0',
    '.',
    '=',
  ];

  Color _getButtonColor(String text) {
    if (text == '÷' ||
        text == '×' ||
        text == '-' ||
        text == '+' ||
        text == '=') {
      return Colors.orange;
    } else if (text == 'C' || text == 'AC' || text == '(' || text == ')') {
      return Colors.grey[600]!;
    }
    return Colors.grey[850]!;
  }

  void _onButtonPressed(String text) {
    setState(() {
      if (text == 'C' || text == 'AC') {
        _displayText = "0";
      } else {
        if (_displayText == "0") {
          _displayText = text;
        } else {
          _displayText += text;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('계산기'),
        backgroundColor: Colors.black,
        centerTitle: true,
      ),
      // Center와 SizedBox를 사용해 화면이 아무리 커도 가로 400 픽셀로 고정합니다.
      body: Center(
        child: SizedBox(
          width: 400,
          child: Column(
            children: [
              Expanded(
                flex: 1,
                child: Container(
                  alignment: Alignment.bottomRight,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Text(
                    _displayText,
                    style: const TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.w300,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: GridView.builder(
                    itemCount: _buttons.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemBuilder: (BuildContext context, int index) {
                      return ElevatedButton(
                        onPressed: () => _onButtonPressed(_buttons[index]),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _getButtonColor(_buttons[index]),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(40),
                          ),
                        ),
                        child: Text(
                          _buttons[index],
                          style: const TextStyle(
                            fontSize: 28,
                            color: Colors.white,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
