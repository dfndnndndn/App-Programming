import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// 1. 데이터 모델 정의
class Todo {
  final String id;
  final String title;
  bool isDone;

  Todo({required this.id, required this.title, this.isDone = false});
}

// 2. 상태 관리 (Provider) - 핵심 비즈니스 로직
class TodoProvider with ChangeNotifier {
  final List<Todo> _todos = [];

  List<Todo> get todos => _todos;

  // 할 일 추가
  void addTodo(String title) {
    if (title.trim().isEmpty) return; // 빈 입력 방지
    _todos.add(
      Todo(
        id: DateTime.now().toString(), // 고유 ID로 생성 시간 사용
        title: title,
      ),
    );
    notifyListeners(); // UI에 변경 사항 알림
  }

  // 할 일 완료 체크/해제
  void toggleTodo(String id) {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index != -1) {
      _todos[index].isDone = !_todos[index].isDone;
      notifyListeners();
    }
  }

  // 스와이프하여 삭제
  void deleteTodo(String id) {
    _todos.removeWhere((todo) => todo.id == id);
    notifyListeners();
  }
}

void main() {
  runApp(
    // 3. 앱 최상단에 Provider 주입
    ChangeNotifierProvider(
      create: (context) => TodoProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // 앱의 기본 배경을 연한 회색으로 설정 (여백과 카드 느낌을 강조)
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const TodoScreen(),
    );
  }
}

class TodoScreen extends StatelessWidget {
  const TodoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 하단 텍스트 필드를 제어하는 컨트롤러
    final textController = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '할 일',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent, // 투명한 배경으로 깔끔하게 연출
        elevation: 0, // 그림자 제거
      ),
      body: Column(
        children: [
          // 4. 할 일 목록을 보여주는 리스트 영역
          Expanded(
            child: Consumer<TodoProvider>(
              builder: (context, provider, child) {
                final todos = provider.todos;

                // 데이터가 없을 때의 빈 화면 처리
                if (todos.isEmpty) {
                  return const Center(
                    child: Text(
                      '할 일이 없습니다.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: todos.length,
                  itemBuilder: (context, index) {
                    final todo = todos[index];

                    // 스와이프 삭제 위젯
                    return Dismissible(
                      key: Key(todo.id),
                      direction: DismissDirection.endToStart, // 오른쪽에서 왼쪽으로 스와이프
                      onDismissed: (direction) => provider.deleteTodo(todo.id),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      // 5. 토스 스타일의 둥근 흰색 카드 디자인
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: Checkbox(
                            value: todo.isDone,
                            activeColor: Colors.blueAccent, // 체크 시 파란색
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            onChanged: (value) => provider.toggleTodo(todo.id),
                          ),
                          title: Text(
                            todo.title,
                            style: TextStyle(
                              fontSize: 16,
                              // 완료 상태에 따라 취소선 및 색상 흐리게 변경
                              color: todo.isDone ? Colors.grey : Colors.black87,
                              decoration: todo.isDone
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // 6. 하단 할 일 추가 폼 (입력창 + 버튼)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: textController,
                    decoration: InputDecoration(
                      hintText: '새로운 할 일을 입력하세요',
                      filled: true,
                      fillColor: Colors.grey[100], // 입력창 안쪽을 연한 회색으로
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16), // 둥근 모서리
                        borderSide: BorderSide.none, // 테두리 선 제거
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    onSubmitted: (value) {
                      // 키보드 엔터(완료)를 눌렀을 때 실행
                      context.read<TodoProvider>().addTodo(value);
                      textController.clear(); // 입력 후 창 비우기
                    },
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () {
                    // 전송 버튼을 눌렀을 때 실행
                    context.read<TodoProvider>().addTodo(textController.text);
                    textController.clear();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blueAccent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ), // Column 닫기
    ); // Scaffold 닫기 (이 부분이 누락되었었습니다)
  }
}
