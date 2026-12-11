import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

void main() => runApp(const GomokuApp());

class GomokuApp extends StatelessWidget {
  const GomokuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
        scaffoldBackgroundColor: const Color(0xFFF4ECD8),
      ),
      home: const GomokuScreen(),
    );
  }
}

class GomokuScreen extends StatefulWidget {
  const GomokuScreen({super.key});

  @override
  State<GomokuScreen> createState() => _GomokuScreenState();
}

class _GomokuScreenState extends State<GomokuScreen>
    with SingleTickerProviderStateMixin {
  static const int boardSize = 15;
  late List<int> _board; // 0: 빈칸, 1: 흑돌, 2: 백돌
  final List<int> _moveHistory = [];
  bool _isBlackTurn = true; // true: 흑돌, false: 백돌

  // 30초 타이머 관련
  int _timeLeft = 30;
  Timer? _timer;
  String? _winner;

  // 빵파레 애니메이션 컨트롤러
  late AnimationController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _resetGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _confettiController.dispose();
    super.dispose();
  }

  void _resetGame() {
    _timer?.cancel();
    _confettiController.stop();
    setState(() {
      _board = List.filled(boardSize * boardSize, 0);
      _moveHistory.clear();
      _isBlackTurn = true;
      _winner = null;
      _timeLeft = 30;
    });
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _timeLeft = 30);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        _timer?.cancel();
        _handleWin(_isBlackTurn ? "백돌 (시간 초과 승리)" : "흑돌 (시간 초과 승리)");
      }
    });
  }

  void _placeStone(int x, int y) {
    if (_winner != null) return;

    int index = y * boardSize + x;
    if (_board[index] != 0) return;

    int currentStone = _isBlackTurn ? 1 : 2;

    setState(() {
      _board[index] = currentStone;
      _moveHistory.add(index);
    });

    // 5목 승리 체크
    if (_checkWin(x, y, currentStone)) {
      _timer?.cancel();
      _handleWin(_isBlackTurn ? "흑돌 승리! 🎉" : "백돌 승리! 🎉");
      return;
    }

    setState(() {
      _isBlackTurn = !_isBlackTurn;
    });
    _startTimer();
  }

  void _handleWin(String winMessage) {
    setState(() {
      _winner = winMessage;
    });
    _confettiController.forward(from: 0.0); // 빵파레 시작!
  }

  bool _checkWin(int cx, int cy, int stone) {
    List<List<int>> directions = [
      [1, 0], // 가로
      [0, 1], // 세로
      [1, 1], // 우하향 대각선
      [1, -1], // 우상향 대각선
    ];

    for (var dir in directions) {
      int count = 1;
      int dx = dir[0];
      int dy = dir[1];

      int step = 1;
      while (true) {
        int nx = cx + dx * step;
        int ny = cy + dy * step;
        if (nx < 0 || nx >= boardSize || ny < 0 || ny >= boardSize) break;
        if (_board[ny * boardSize + nx] == stone) {
          count++;
          step++;
        } else {
          break;
        }
      }

      step = 1;
      while (true) {
        int nx = cx - dx * step;
        int ny = cy - dy * step;
        if (nx < 0 || nx >= boardSize || ny < 0 || ny >= boardSize) break;
        if (_board[ny * boardSize + nx] == stone) {
          count++;
          step++;
        } else {
          break;
        }
      }

      if (count >= 5) return true;
    }
    return false;
  }

  void _undoMove() {
    if (_moveHistory.isEmpty || _winner != null) return;
    setState(() {
      int lastMove = _moveHistory.removeLast();
      _board[lastMove] = 0;
      _isBlackTurn = !_isBlackTurn;
      _winner = null;
    });
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text(
          '1:1 오목 대전 (GOMOKU)',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 10),

                // 상단 프로필 및 30초 타이머
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _PlayerProfile(
                        name: 'Player 1',
                        isBlack: true,
                        isActive: _isBlackTurn,
                      ),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _timeLeft <= 10
                              ? Colors.red.withValues(alpha: 0.2)
                              : Colors.brown.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _timeLeft <= 10 ? Colors.red : Colors.brown,
                          ),
                        ),
                        child: Text(
                          '⏱️ $_timeLeft초',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _timeLeft <= 10
                                ? Colors.red
                                : Colors.brown[800],
                          ),
                        ),
                      ),

                      _PlayerProfile(
                        name: 'Player 2',
                        isBlack: false,
                        isActive: !_isBlackTurn,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // 승리 안내 텍스트 배너
                if (_winner != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.amber,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Text(
                      _winner!,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),

                const SizedBox(height: 10),

                // 오목판
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        margin: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDEB887),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 15,
                              offset: const Offset(5, 5),
                            ),
                          ],
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            double boardPixelSize = constraints.maxWidth;
                            double cellSize = boardPixelSize / boardSize;

                            return GestureDetector(
                              onTapUp: (details) {
                                if (_winner != null) return;
                                int x = (details.localPosition.dx / cellSize)
                                    .floor();
                                int y = (details.localPosition.dy / cellSize)
                                    .floor();

                                if (x >= 0 &&
                                    x < boardSize &&
                                    y >= 0 &&
                                    y < boardSize) {
                                  _placeStone(x, y);
                                }
                              },
                              child: CustomPaint(
                                painter: BoardPainter(_board, boardSize),
                                size: Size.infinite,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),

                // 하단 컨트롤 버튼
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16.0,
                    horizontal: 24.0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _moveHistory.isEmpty ? null : _undoMove,
                        icon: const Icon(Icons.undo),
                        label: const Text('무르기'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      OutlinedButton.icon(
                        onPressed: _resetGame,
                        icon: const Icon(Icons.refresh),
                        label: const Text('다시 시작'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 빵파레(폭죽 컨페티) 효과 오버레이
          if (_winner != null)
            AnimatedBuilder(
              animation: _confettiController,
              builder: (context, child) {
                return IgnorePointer(
                  child: CustomPaint(
                    painter: ConfettiPainter(_confettiController.value),
                    size: Size.infinite,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

// 플레이어 프로필 위젯
class _PlayerProfile extends StatelessWidget {
  final String name;
  final bool isBlack;
  final bool isActive;

  const _PlayerProfile({
    required this.name,
    required this.isBlack,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ]
            : [],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isBlack ? Colors.black87 : Colors.white,
              border: Border.all(color: Colors.black26),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 4,
                  offset: const Offset(2, 2),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            name,
            style: TextStyle(
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

// 오목판 그리기
class BoardPainter extends CustomPainter {
  final List<int> board;
  final int size;

  BoardPainter(this.board, this.size);

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final double cellSize = canvasSize.width / size;
    final paintLine = Paint()
      ..color = Colors.black87
      ..strokeWidth = 1.0;

    for (int i = 0; i < size; i++) {
      double pos = i * cellSize + cellSize / 2;
      canvas.drawLine(
        Offset(cellSize / 2, pos),
        Offset(canvasSize.width - cellSize / 2, pos),
        paintLine,
      );
      canvas.drawLine(
        Offset(pos, cellSize / 2),
        Offset(pos, canvasSize.height - cellSize / 2),
        paintLine,
      );
    }

    final paintDot = Paint()..color = Colors.black87;
    List<int> starPoints = [3, 7, 11];
    for (int x in starPoints) {
      for (int y in starPoints) {
        canvas.drawCircle(
          Offset(x * cellSize + cellSize / 2, y * cellSize + cellSize / 2),
          3,
          paintDot,
        );
      }
    }

    for (int y = 0; y < size; y++) {
      for (int x = 0; x < size; x++) {
        int stone = board[y * size + x];
        if (stone == 0) continue;

        Offset center = Offset(
          x * cellSize + cellSize / 2,
          y * cellSize + cellSize / 2,
        );
        double radius = cellSize * 0.45;

        canvas.drawCircle(
          center + const Offset(2, 2),
          radius,
          Paint()..color = Colors.black.withValues(alpha: 0.4),
        );

        final paintStone = Paint()
          ..color = stone == 1
              ? const Color(0xFF1A1A1A)
              : const Color(0xFFF5F5F5);
        canvas.drawCircle(center, radius, paintStone);

        final highlightPaint = Paint()
          ..color = stone == 1
              ? Colors.white.withValues(alpha: 0.15)
              : Colors.white.withValues(alpha: 0.8)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
        canvas.drawCircle(
          center - Offset(radius * 0.3, radius * 0.3),
          radius * 0.3,
          highlightPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant BoardPainter oldDelegate) => true;
}

// 빵파레(폭죽 컨페티) 효과를 그려주는 CustomPainter
class ConfettiPainter extends CustomPainter {
  final double progress;
  ConfettiPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(42);
    final colors = [
      Colors.red,
      Colors.blue,
      Colors.amber,
      Colors.green,
      Colors.purple,
      Colors.pink,
      Colors.orange,
    ];

    for (int i = 0; i < 80; i++) {
      final double startX = size.width * 0.5;
      final double startY = size.height * 0.4;

      final double angle = random.nextDouble() * 2 * pi;
      final double speed = random.nextDouble() * 400 + 100;

      final double x = startX + cos(angle) * speed * progress;
      final double y =
          startY + sin(angle) * speed * progress + (progress * progress * 300);

      final paint = Paint()
        ..color = colors[i % colors.length].withValues(
          alpha: (1.0 - progress).clamp(0.0, 1.0),
        )
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(x, y), random.nextDouble() * 6 + 3, paint);
    }
  }

  @override
  bool shouldRepaint(covariant ConfettiPainter oldDelegate) => true;
}
