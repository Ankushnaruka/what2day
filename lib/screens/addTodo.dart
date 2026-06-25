import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/StorageAction.dart';

class AddTodoScreen extends StatefulWidget {
  const AddTodoScreen({super.key});

  @override
  State<AddTodoScreen> createState() => _AddTodoScreenState();
}

class _AddTodoScreenState extends State<AddTodoScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  String selectedType = "Personal";
  int priority = 3;

  DateTime selectedDateTime = DateTime.now();

  final primary = const Color.fromARGB(255, 109, 55, 160);

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDateTime,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() {
        selectedDateTime = DateTime(
          date.year,
          date.month,
          date.day,
          selectedDateTime.hour,
          selectedDateTime.minute,
        );
      });
    }
  }

  Future<void> pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(selectedDateTime),
    );

    if (time != null) {
      setState(() {
        selectedDateTime = DateTime(
          selectedDateTime.year,
          selectedDateTime.month,
          selectedDateTime.day,
          time.hour,
          time.minute,
        );
      });
    }
  }

  Future<void> saveTodo() async {
    if (titleController.text.trim().isEmpty) return;

    List<Map<String, dynamic>> todos =
        await StorageService.loadTodos();

    todos.add({
      "title": titleController.text.trim(),
      "description": descriptionController.text.trim(),
      "type": selectedType,
      "priority": priority,
      "finished": false,
      "createdAt": DateTime.now(),
      "setAt": selectedDateTime,
    });

    await StorageService.saveTodos(todos);

    if (mounted) {
      context.pop();
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Add Todo",
          style: TextStyle(
            color: primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),

        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: "Title",
                labelStyle: TextStyle(color: primary),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: primary),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: primary,
                    width: 2,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: descriptionController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: "Description",
                labelStyle: TextStyle(color: primary),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: primary),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: primary,
                    width: 2,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              value: selectedType,
              decoration: InputDecoration(
                labelText: "Type",
                labelStyle: TextStyle(color: primary),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: primary),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: primary,
                    width: 2,
                  ),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: "Personal",
                  child: Text("Personal"),
                ),
                DropdownMenuItem(
                  value: "Academic",
                  child: Text("Academic"),
                ),
                DropdownMenuItem(
                  value: "Health",
                  child: Text("Health"),
                ),
                DropdownMenuItem(
                  value: "Shared",
                  child: Text("Shared"),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedType = value!;
                });
              },
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Text(
                  "Priority:",
                  style: TextStyle(
                    color: primary,
                    fontSize: 18,
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: priority.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    activeColor: primary,
                    label: priority.toString(),
                    onChanged: (value) {
                      setState(() {
                        priority = value.toInt();
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: pickDate,
                    icon: const Icon(Icons.calendar_month),
                    label: const Text("Date"),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: pickTime,
                    icon: const Icon(Icons.access_time),
                    label: const Text("Time"),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: primary),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "${selectedDateTime.day.toString().padLeft(2, '0')}/"
                "${selectedDateTime.month.toString().padLeft(2, '0')}/"
                "${selectedDateTime.year}  "
                "${selectedDateTime.hour.toString().padLeft(2, '0')}:"
                "${selectedDateTime.minute.toString().padLeft(2, '0')}",
                style: TextStyle(
                  color: primary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                ),
                onPressed: saveTodo,
                child: const Text(
                  "Save Todo",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}