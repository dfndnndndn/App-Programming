import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter UI',
      theme: ThemeData(
        fontFamily: 'Pretendard', // 프로젝트에 맞는 폰트로 변경하세요
      ),
      home: const WidgetAssemblyScreen(),
    );
  }
}

class WidgetAssemblyScreen extends StatelessWidget {
  const WidgetAssemblyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFDFD), // 아주 밝은 배경색
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1100),
          padding: const EdgeInsets.all(40.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 왼쪽 텍스트 영역
              Expanded(
                flex: 1,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // 배경의 거대한 '04' 텍스트
                    Positioned(
                      top: -60,
                      left: -20,
                      child: Text(
                        '04',
                        style: TextStyle(
                          fontSize: 300,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFFEEF4F3), // 아주 연한 민트/회색
                          height: 1.0,
                        ),
                      ),
                    ),
                    // 실제 내용
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 80),
                        const Text(
                          'WEEK 04 · WIDGETS AT A GLANCE',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.5,
                            color: Color(0xFF5A7184),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          '위젯으로 화면 조립하기',
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F1A2A),
                            letterSpacing: -1.0,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          '화면을 작은 조각으로 나누고, 목적에 맞는 위젯을 골라\n하나씩 조립한다.',
                          style: TextStyle(
                            fontSize: 18,
                            height: 1.6,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 60),
              // 오른쪽 카드 영역
              Expanded(
                flex: 1,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildInfoCard(
                      indicatorColor: const Color(0xFF009688), // 청록색
                      title: '보여 주기',
                      subtitle: '글자·아이콘·이미지',
                    ),
                    const SizedBox(height: 20),
                    _buildInfoCard(
                      indicatorColor: const Color(0xFF3F51B5), // 파란색
                      title: '배치하기',
                      subtitle: '가로·세로·겹침·스크롤',
                    ),
                    const SizedBox(height: 20),
                    _buildInfoCard(
                      indicatorColor: const Color(0xFFE91E63), // 분홍색
                      title: '반응하기',
                      subtitle: '입력·버튼·이동·피드백',
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  // 우측 카드 위젯을 생성하는 헬퍼 메서드
  Widget _buildInfoCard({
    required Color indicatorColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        // 이미지 특유의 어긋난 단색 그림자 표현
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFE4F1EE), // 연한 민트색 배경 그림자
            offset: Offset(8, 8),
            blurRadius: 0, // 블러를 0으로 주어 단색 도형처럼 표현
          ),
          BoxShadow(
            color: Color(0x0A000000), // 아주 약한 기본 입체감 그림자
            offset: Offset(0, 2),
            blurRadius: 6,
          ),
        ],
        border: Border(
          left: BorderSide(color: indicatorColor, width: 8),
          top: BorderSide(color: Colors.grey.shade200, width: 1),
          right: BorderSide(color: Colors.grey.shade200, width: 1),
          bottom: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 28.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF132338),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF666666),
            ),
          ),
        ],
      ),
    );
  }
} 