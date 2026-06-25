import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/storageaction.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String currentSelected = "Remaining";
  late List<Map<String, dynamic>> todos = [];
  late List<String> displayTypes = [];

  Future<void> loadData() async {
    todos = await StorageService.loadTodos();

    displayTypes = [ "Remaining", "All", "Completed", "dead"];

    for (var todo in todos) {
      if (!displayTypes.contains(todo["type"])) {
        displayTypes.add(todo["type"]);
      }
    }

    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    late List<Map<String, dynamic>> filteredTodos;
    if (currentSelected == "All") {
      filteredTodos = todos;
    } else if (currentSelected == "Completed") {
      filteredTodos = todos.where((todo) {
        return todo["finished"] == true;
      }).toList();
    } else if (currentSelected == "Remaining") {
      filteredTodos = todos.where((todo) {
        return todo["finished"] == false;
      }).toList();
    } else {
      filteredTodos = todos.where((todo) {
        return todo["type"] == currentSelected;
      }).toList();
    }
    // implement dead tasks logic !
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromARGB(255, 109, 55, 160),
        onPressed: () async {
          await context.push('/addTodo');
          await loadData();
          setState(() {});
        },
        child: const Icon(Icons.add),
      ),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        title: Text(
          "What2day",
          style: TextStyle(
            fontSize: 25,
            color: const Color.fromARGB(255, 109, 55, 160),
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          GestureDetector(
            onTap: () => {
              context.push("/profile")
            },
            child: Container(
              margin: EdgeInsets.only(right: 15),
              padding: EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Color.fromARGB(40, 109, 55, 160),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Color.fromARGB(255, 109, 55, 160),
                  width: 2,
                ),
              ),

              child: InkWell(
                child: Icon(
                  Icons.person,
                  color: Color.fromARGB(255, 109, 55, 160),
                  size: 30,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 45,

            child: ListView(
              padding: EdgeInsets.all(8),
              scrollDirection: Axis.horizontal,
              children: displayTypes.map((type) {
                return BorderedText(
                  type: type,
                  currentSelected: currentSelected,
                  onSelect: (value) {
                    setState(() {
                      currentSelected = value;
                    });
                  },
                );
              }).toList(),
            ),
          ),
          SizedBox(height: 15),
          Expanded(
            child: ListView(
              children: filteredTodos.map((todo) {
                return TodoWidget(
                  title: todo["title"],
                  description: todo["description"],
                  createdAt: todo["createdAt"],
                  setAt: todo["setAt"],
                  type: todo["type"],
                  priority: todo["priority"],
                  finished: todo["finished"],
                  onFinishedChanged: (value) async {
                    todo["finished"] = value;
                    await StorageService.saveTodos(
                      todos,
                    ); // <--- Added this line
                    setState(() {});
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class BorderedText extends StatefulWidget {
  final String type;
  final String currentSelected;
  final Function(String) onSelect;
  const BorderedText({
    super.key,
    required this.type,
    required this.currentSelected,
    required this.onSelect,
  });

  @override
  State<BorderedText> createState() => _BorderedTextState();
}

class _BorderedTextState extends State<BorderedText> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        print(widget.type);
        widget.onSelect(widget.type);
      },
      child: Container(
        margin: const EdgeInsets.only(left: 5, right: 5),
        padding: const EdgeInsets.only(left: 10, right: 10),
        decoration: BoxDecoration(
          border: Border.all(color: const Color.fromARGB(255, 109, 55, 160)),
          borderRadius: BorderRadius.circular(8),
          color: widget.currentSelected == widget.type
              ? Color.fromARGB(40, 109, 55, 160)
              : Colors.transparent,
        ),
        child: Text(
          widget.type, // Access props using widget.
          style: const TextStyle(
            color: Color.fromARGB(255, 109, 55, 160),
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}

class TodoWidget extends StatefulWidget {
  final String title;
  final String description;
  final DateTime createdAt;
  final DateTime setAt;
  final String type;
  final int priority;
  bool finished;
  final Function(bool) onFinishedChanged;

  TodoWidget({
    super.key,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.setAt,
    required this.type,
    required this.priority,
    required this.onFinishedChanged,
    this.finished = false,
  });

  @override
  State<TodoWidget> createState() => _TodoWidgetState();
}

class _TodoWidgetState extends State<TodoWidget> {
  @override
  void initState() {
    super.initState();
    widget.finished = widget.finished;
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color.fromARGB(255, 109, 55, 160);

    return Container(
      margin: const EdgeInsets.only(left: 10, right: 10, bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: widget.finished
            ? const Color.fromARGB(40, 109, 55, 160)
            : Colors.transparent,
        border: Border.all(color: primary.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + Date Time
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 24,
                    color: primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "${widget.setAt.day.toString().padLeft(2, '0')}/"
                    "${widget.setAt.month.toString().padLeft(2, '0')}/"
                    "${widget.setAt.year}",
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  Text(
                    "${widget.setAt.hour.toString().padLeft(2, '0')}:"
                    "${widget.setAt.minute.toString().padLeft(2, '0')}",
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Description + Priority
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.description,
                  style: const TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ),

              Container(
                margin: EdgeInsets.only(left: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "${widget.priority}",
                  style: const TextStyle(
                    color: primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Type + Checkbox
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: primary),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.type,
                  style: const TextStyle(color: primary, fontSize: 16),
                ),
              ),

              Checkbox(
                value: widget.finished,
                activeColor: primary,
                side: const BorderSide(
                  color: Color.fromARGB(255, 109, 55, 160),
                  width: 2,
                ),
                onChanged: (value) {
                  widget.onFinishedChanged(value ?? false);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
