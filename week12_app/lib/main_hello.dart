import 'package:flutter/material.dart';

void main() => runApp(const OmokApp());

class OmokApp extends StatelessWidget {
  const OmokApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '오목',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.brown, useMaterial3: true),
      home: const OmokPage(),
    );
  }
}

class OmokPage extends StatefulWidget {
  const OmokPage({super.key});

  @override
  State<OmokPage> createState() => _OmokPageState();
}

class _OmokPageState extends State<OmokPage> {
  static const int n = 15;
  late List<List<int>> board; // 0: 빈칸, 1: 흑, 2: 백
  int turn = 1;
  int winner = 0;

  @override
  void initState() {
    super.initState();
    reset();
  }

  void reset() {
    setState(() {
      board = List.generate(n, (_) => List.filled(n, 0));
      turn = 1;
      winner = 0;
    });
  }

  void place(int r, int c) {
    if (winner != 0 || board[r][c] != 0) return;
    setState(() {
      board[r][c] = turn;
      if (checkWin(r, c)) {
        winner = turn;
      } else {
        turn = 3 - turn;
      }
    });
  }

  bool checkWin(int r, int c) {
    final p = board[r][c];
    const dirs = [
      [0, 1],
      [1, 0],
      [1, 1],
      [1, -1],
    ];
    for (final d in dirs) {
      int count = 1;
      for (final s in [1, -1]) {
        int rr = r + d[0] * s;
        int cc = c + d[1] * s;
        while (rr >= 0 && rr < n && cc >= 0 && cc < n && board[rr][cc] == p) {
          count++;
          rr += d[0] * s;
          cc += d[1] * s;
        }
      }
      if (count >= 5) return true;
    }
    return false;
  }

  String get status {
    if (winner != 0) return '${winner == 1 ? '흑' : '백'} 승리!';
    return '${turn == 1 ? '흑' : '백'}의 차례';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('오목 게임')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              status,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          Expanded(
            child: Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = constraints.biggest.shortestSide;
                  final cell = size / n;
                  return GestureDetector(
                    onTapUp: (d) {
                      final c = (d.localPosition.dx / cell).floor();
                      final r = (d.localPosition.dy / cell).floor();
                      if (r >= 0 && r < n && c >= 0 && c < n) place(r, c);
                    },
                    child: CustomPaint(
                      size: Size(size, size),
                      painter: BoardPainter(board),
                    ),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              onPressed: reset,
              icon: const Icon(Icons.refresh),
              label: const Text('다시 시작'),
            ),
          ),
        ],
      ),
    );
  }
}

class BoardPainter extends CustomPainter {
  final List<List<int>> board;
  BoardPainter(this.board);

  @override
  void paint(Canvas canvas, Size size) {
    final n = board.length;
    final cell = size.width / n;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFDDB46A),
    );

    final line = Paint()
      ..color = Colors.black87
      ..strokeWidth = 1;
    for (int i = 0; i < n; i++) {
      final p = (i + 0.5) * cell;
      canvas.drawLine(
        Offset(0.5 * cell, p),
        Offset(size.width - 0.5 * cell, p),
        line,
      );
      canvas.drawLine(
        Offset(p, 0.5 * cell),
        Offset(p, size.height - 0.5 * cell),
        line,
      );
    }

    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        if (board[r][c] == 0) continue;
        final center = Offset((c + 0.5) * cell, (r + 0.5) * cell);
        final radius = cell * 0.42;
        canvas.drawCircle(
          center,
          radius,
          Paint()..color = board[r][c] == 1 ? Colors.black : Colors.white,
        );
        canvas.drawCircle(
          center,
          radius,
          Paint()
            ..color = Colors.black54
            ..style = PaintingStyle.stroke,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant BoardPainter oldDelegate) => true;
}
