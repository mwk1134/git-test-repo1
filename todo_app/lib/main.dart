import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:convert';
import 'dart:math';

void main() {
  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '할 일 목록',
      theme: ThemeData(
        primarySwatch: Colors.deepOrange,
        useMaterial3: true,
      ),
      home: const TodoListPage(),
    );
  }
}

class TodoItem {
  String id;
  String title;
  bool isCompleted;
  DateTime createdAt;

  TodoItem({
    required this.id,
    required this.title,
    this.isCompleted = false,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory TodoItem.fromJson(Map<String, dynamic> json) {
    return TodoItem(
      id: json['id'],
      title: json['title'],
      isCompleted: json['isCompleted'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

// 통계 데이터 모델
class TodoStats {
  final int totalTodos;
  final int completedTodos;
  final int pendingTodos;
  final double completionRate;
  final List<Map<String, dynamic>> weeklyData;
  final List<Map<String, dynamic>> categoryData;

  TodoStats({
    required this.totalTodos,
    required this.completedTodos,
    required this.pendingTodos,
    required this.completionRate,
    required this.weeklyData,
    required this.categoryData,
  });
}

// 통계 계산 유틸리티 클래스
class StatsCalculator {
  static TodoStats calculateStats(List<TodoItem> todos) {
    final totalTodos = todos.length;
    final completedTodos = todos.where((todo) => todo.isCompleted).length;
    final pendingTodos = totalTodos - completedTodos;
    final completionRate = totalTodos > 0 ? (completedTodos / totalTodos) * 100 : 0.0;

    // 주간 데이터 생성 (최근 7일)
    final weeklyData = _generateWeeklyData(todos);
    
    // 카테고리별 데이터 생성
    final categoryData = _generateCategoryData(todos);

    return TodoStats(
      totalTodos: totalTodos,
      completedTodos: completedTodos,
      pendingTodos: pendingTodos,
      completionRate: completionRate,
      weeklyData: weeklyData,
      categoryData: categoryData,
    );
  }

  static List<Map<String, dynamic>> _generateWeeklyData(List<TodoItem> todos) {
    final now = DateTime.now();
    final weeklyData = <Map<String, dynamic>>[];
    
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayTodos = todos.where((todo) => 
        todo.createdAt.year == date.year &&
        todo.createdAt.month == date.month &&
        todo.createdAt.day == date.day
      ).toList();
      
      final completedCount = dayTodos.where((todo) => todo.isCompleted).length;
      
      weeklyData.add({
        'day': _getDayName(date.weekday),
        'total': dayTodos.length,
        'completed': completedCount,
        'date': date,
      });
    }
    
    return weeklyData;
  }

  static List<Map<String, dynamic>> _generateCategoryData(List<TodoItem> todos) {
    final categories = <String, int>{};
    
    for (final todo in todos) {
      final category = _getCategoryFromTitle(todo.title);
      categories[category] = (categories[category] ?? 0) + 1;
    }
    
    return categories.entries.map((entry) => {
      'category': entry.key,
      'count': entry.value,
      'color': _getCategoryColor(entry.key),
    }).toList();
  }

  static String _getDayName(int weekday) {
    const days = ['월', '화', '수', '목', '금', '토', '일'];
    return days[weekday - 1];
  }

  static String _getCategoryFromTitle(String title) {
    if (title.contains('📚') || title.contains('읽기') || title.contains('학습')) return '학습';
    if (title.contains('🏃‍♂️') || title.contains('운동') || title.contains('산책')) return '운동';
    if (title.contains('🧹') || title.contains('정리') || title.contains('청소')) return '정리';
    if (title.contains('🍳') || title.contains('요리') || title.contains('음식')) return '요리';
    if (title.contains('📞') || title.contains('전화') || title.contains('가족')) return '소통';
    if (title.contains('🎵') || title.contains('음악') || title.contains('영화')) return '취미';
    if (title.contains('🧘‍♀️') || title.contains('명상') || title.contains('휴식')) return '휴식';
    if (title.contains('💻') || title.contains('강의') || title.contains('공부')) return '개발';
    return '기타';
  }

  static Color _getCategoryColor(String category) {
    switch (category) {
      case '학습': return Colors.blue;
      case '운동': return Colors.green;
      case '정리': return Colors.orange;
      case '요리': return Colors.red;
      case '소통': return Colors.purple;
      case '취미': return Colors.pink;
      case '휴식': return Colors.teal;
      case '개발': return Colors.indigo;
      default: return Colors.grey;
    }
  }
}

class TodoListPage extends StatefulWidget {
  const TodoListPage({super.key});

  @override
  State<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage> {
  List<TodoItem> _todos = [];
  final TextEditingController _textController = TextEditingController();
  
  // AI 추천 할일 목록
  final List<List<String>> _recommendedTodos = [
    [
      '📚 책 한 권 읽기',
      '🏃‍♂️ 30분 운동하기',
      '🧹 방 정리하기'
    ],
    [
      '💧 물 8잔 마시기',
      '📝 일기 쓰기',
      '🌱 화분에 물주기'
    ],
    [
      '🍳 새로운 요리 해보기',
      '📞 가족에게 전화하기',
      '🎵 좋아하는 음악 듣기'
    ],
    [
      '🧘‍♀️ 명상하기',
      '📖 뉴스 읽기',
      '🎨 그림 그리기'
    ],
    [
      '🚶‍♂️ 산책하기',
      '💻 온라인 강의 듣기',
      '🍎 건강한 간식 먹기'
    ],
    [
      '📱 SNS 정리하기',
      '🎬 좋은 영화 보기',
      '💤 일찍 자기'
    ],
    [
      '🛒 장보기',
      '📋 내일 계획 세우기',
      '🎮 게임하기'
    ],
    [
      '☕ 카페에서 시간 보내기',
      '📸 사진 찍기',
      '🎤 노래 부르기'
    ]
  ];

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final todosJson = prefs.getStringList('todos') ?? [];
    setState(() {
      _todos = todosJson
          .map((json) => TodoItem.fromJson(jsonDecode(json)))
          .toList();
    });
  }

  Future<void> _saveTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final todosJson = _todos.map((todo) => jsonEncode(todo.toJson())).toList();
    await prefs.setStringList('todos', todosJson);
  }

  void _addTodo() {
    if (_textController.text.trim().isNotEmpty) {
      setState(() {
        _todos.add(TodoItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: _textController.text.trim(),
          createdAt: DateTime.now(),
        ));
      });
      _textController.clear();
      _saveTodos();
    }
  }

  void _toggleTodo(String id) {
    setState(() {
      final todo = _todos.firstWhere((todo) => todo.id == id);
      todo.isCompleted = !todo.isCompleted;
    });
    _saveTodos();
  }

  void _deleteTodo(String id) {
    setState(() {
      _todos.removeWhere((todo) => todo.id == id);
    });
    _saveTodos();
  }

  // AI 추천 할일 생성
  List<String> _getRecommendedTodos() {
    final random = Random();
    return _recommendedTodos[random.nextInt(_recommendedTodos.length)];
  }

  // 추천 할일 다이얼로그 표시
  void _showRecommendationDialog() {
    List<String> currentRecommendations = _getRecommendedTodos();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.deepPurple),
                  SizedBox(width: 8),
                  Text('AI 추천 할일'),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '오늘 해볼 만한 할일들을 추천해드려요!',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ...currentRecommendations.map((todo) => 
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(Icons.star, color: Colors.amber),
                          title: Text(todo),
                          onTap: () {
                            _addRecommendedTodo(todo);
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                    ).toList(),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setDialogState(() {
                      currentRecommendations = _getRecommendedTodos();
                    });
                  },
                  child: const Text('다른 할일'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('닫기'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // 추천된 할일을 목록에 추가
  void _addRecommendedTodo(String todoTitle) {
    setState(() {
      _todos.add(TodoItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: todoTitle,
        createdAt: DateTime.now(),
      ));
    });
    _saveTodos();
    
    // 성공 메시지 표시
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"$todoTitle"이(가) 추가되었습니다!'),
        backgroundColor: Colors.deepPurple,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('은희야 사랑한다!!!'),
        backgroundColor: Colors.deepPurple[600],
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DashboardPage(todos: _todos),
                ),
              );
            },
            tooltip: '통계 보기',
          ),
        ],
      ),
      body: Column(
        children: [
          // 할 일 추가 섹션
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: const InputDecoration(
                      hintText: '새로운 할 일을 입력하세요...',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 12.0,
                      ),
                    ),
                    onSubmitted: (_) => _addTodo(),
                  ),
                ),
                const SizedBox(width: 8.0),
                ElevatedButton(
                  onPressed: _addTodo,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple[600],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 12.0,
                    ),
                  ),
                  child: const Text('추가'),
                ),
              ],
            ),
          ),
          
          // AI 추천 받기 버튼
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _showRecommendationDialog,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('AI 할일 추천 받기'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber[600],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
              ),
            ),
          ),
          
          // 할 일 목록
          Expanded(
            child: _todos.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.checklist,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          '할 일이 없습니다',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          '새로운 할 일을 추가해보세요!',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: _todos.length,
                    itemBuilder: (context, index) {
                      final todo = _todos[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8.0),
                        elevation: 2,
                        child: ListTile(
                          leading: Checkbox(
                            value: todo.isCompleted,
                            onChanged: (_) => _toggleTodo(todo.id),
                            activeColor: Colors.deepPurple[600],
                          ),
                          title: Text(
                            todo.title,
                            style: TextStyle(
                              decoration: todo.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: todo.isCompleted
                                  ? Colors.grey[600]
                                  : Colors.black87,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Text(
                            '${todo.createdAt.year}.${todo.createdAt.month.toString().padLeft(2, '0')}.${todo.createdAt.day.toString().padLeft(2, '0')}',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteTodo(todo.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }
}

// 통계 대시보드 화면
class DashboardPage extends StatefulWidget {
  final List<TodoItem> todos;
  
  const DashboardPage({super.key, required this.todos});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stats = StatsCalculator.calculateStats(widget.todos);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('📊 할일 통계'),
        backgroundColor: Colors.deepPurple[600],
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 요약 카드들
              _buildSummaryCards(stats),
              const SizedBox(height: 20),
              
              // 주간 진행률 차트
              _buildWeeklyChart(stats),
              const SizedBox(height: 20),
              
              // 카테고리별 분포 차트
              _buildCategoryChart(stats),
              const SizedBox(height: 20),
              
              // 상세 통계
              _buildDetailedStats(stats),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards(TodoStats stats) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            '전체 할일',
            stats.totalTodos.toString(),
            Icons.assignment,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            '완료된 할일',
            stats.completedTodos.toString(),
            Icons.check_circle,
            Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            '완료율',
            '${stats.completionRate.toStringAsFixed(1)}%',
            Icons.trending_up,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyChart(TodoStats stats) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📈 주간 진행률',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: stats.weeklyData.isEmpty ? 10.0 : stats.weeklyData.map((e) => e['total'] as int).reduce((a, b) => a > b ? a : b).toDouble() + 2,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          return Text(
                            stats.weeklyData[value.toInt()]['day'],
                            style: const TextStyle(fontSize: 12),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(fontSize: 12),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: stats.weeklyData.asMap().entries.map((entry) {
                    final index = entry.key;
                    final data = entry.value;
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: data['total'].toDouble(),
                          color: Colors.grey[300],
                          width: 16,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(4),
                            topRight: Radius.circular(4),
                          ),
                        ),
                        BarChartRodData(
                          toY: data['completed'].toDouble(),
                          color: Colors.green,
                          width: 16,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(4),
                            topRight: Radius.circular(4),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChart(TodoStats stats) {
    if (stats.categoryData.isEmpty) {
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: const Padding(
          padding: EdgeInsets.all(32.0),
          child: Center(
            child: Text(
              '아직 할일이 없어요!\n할일을 추가해보세요.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ),
        ),
      );
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🎯 카테고리별 분포',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  pieTouchData: PieTouchData(enabled: true),
                  borderData: FlBorderData(show: false),
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: stats.categoryData.map((data) {
                    return PieChartSectionData(
                      color: data['color'],
                      value: data['count'].toDouble(),
                      title: '${data['count']}',
                      radius: 60,
                      titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 범례
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: stats.categoryData.map((data) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: data['color'],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      data['category'],
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedStats(TodoStats stats) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📋 상세 통계',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildStatRow('전체 할일', stats.totalTodos.toString(), Icons.assignment),
            _buildStatRow('완료된 할일', stats.completedTodos.toString(), Icons.check_circle),
            _buildStatRow('진행 중인 할일', stats.pendingTodos.toString(), Icons.schedule),
            _buildStatRow('완료율', '${stats.completionRate.toStringAsFixed(1)}%', Icons.trending_up),
            if (stats.categoryData.isNotEmpty) ...[
              const Divider(),
              const Text(
                '카테고리별 할일 수:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...stats.categoryData.map((data) => 
                _buildStatRow(
                  data['category'], 
                  data['count'].toString(), 
                  Icons.category,
                  color: data['color'],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color ?? Colors.grey),
              const SizedBox(width: 8),
              Text(label),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color ?? Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}