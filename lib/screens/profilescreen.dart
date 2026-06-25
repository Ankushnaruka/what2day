import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/storageaction.dart'; // Adjust path if necessary

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isLoading = true;
  String grade = "N/A";
  double completionRate = 0.0;
  
  // Overall stats
  int totalTasks = 0;
  int completedTasks = 0;
  int missedTasks = 0;
  int remainingTasks = 0;
  
  // Maps a date string "YYYY-MM-DD" to its stats
  Map<String, Map<String, int>> dailyStats = {};
  List<String> dateKeys = [];

  @override
  void initState() {
    super.initState();
    _loadAndProcessData();
  }

  Future<void> _loadAndProcessData() async {
    final allTodos = await StorageService.loadTodos();
    final now = DateTime.now();
    
    // Set time to start of day to ensure accurate 15-day window
    final todayStart = DateTime(now.year, now.month, now.day);
    final cutoff = todayStart.subtract(const Duration(days: 14)); // 14 days ago + today = 15 days

    int tempTotal = 0;
    int tempCompleted = 0;
    int tempMissed = 0;
    int tempRemaining = 0;
    
    Map<String, Map<String, int>> tempDailyStats = {};
    List<String> tempDateKeys = [];

    // 1. Initialize the last 15 days with 0 tasks
    for (int i = 14; i >= 0; i--) {
      final day = todayStart.subtract(Duration(days: i));
      String key = "${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}";
      tempDailyStats[key] = {
        "total": 0, 
        "completed": 0,
        "missed": 0,
        "remaining": 0,
      };
      tempDateKeys.add(key);
    }

    // 2. Populate stats from loaded to-dos
    for (var todo in allTodos) {
      final setAt = todo["setAt"] as DateTime;
      
      // If task falls within the 15 day window
      if (setAt.isAfter(cutoff) || setAt.isAtSameMomentAs(cutoff)) {
        String key = "${setAt.year}-${setAt.month.toString().padLeft(2, '0')}-${setAt.day.toString().padLeft(2, '0')}";

        if (tempDailyStats.containsKey(key)) {
          tempDailyStats[key]!["total"] = tempDailyStats[key]!["total"]! + 1;
          tempTotal++;
          
          if (todo["finished"] == true) {
            tempDailyStats[key]!["completed"] = tempDailyStats[key]!["completed"]! + 1;
            tempCompleted++;
          } else {
            // Unfinished tasks are split by time
            if (setAt.isBefore(now)) {
              tempDailyStats[key]!["missed"] = tempDailyStats[key]!["missed"]! + 1;
              tempMissed++;
            } else {
              tempDailyStats[key]!["remaining"] = tempDailyStats[key]!["remaining"]! + 1;
              tempRemaining++;
            }
          }
        }
      }
    }

    // 3. Calculate Grading Logic (Only evaluated tasks: Completed + Missed)
    int evaluatedTasks = tempCompleted + tempMissed;
    double rate = evaluatedTasks == 0 ? 0.0 : (tempCompleted / evaluatedTasks);
    String calcGrade = "E";
    
    if (evaluatedTasks == 0) {
      calcGrade = "N/A";
    } else if (rate >= 0.90) {
      calcGrade = "S"; // 90%+
    } else if (rate >= 0.80) {
      calcGrade = "A"; // 80%+
    } else if (rate >= 0.70) {
      calcGrade = "B"; // 70%+
    } else if (rate >= 0.60) {
      calcGrade = "C"; // 60%+
    } else if (rate >= 0.50) {
      calcGrade = "D"; // 50%+
    } else {
      calcGrade = "E"; // <50%
    }

    setState(() {
      grade = calcGrade;
      completionRate = rate;
      totalTasks = tempTotal;
      completedTasks = tempCompleted;
      missedTasks = tempMissed;
      remainingTasks = tempRemaining;
      dailyStats = tempDailyStats;
      dateKeys = tempDateKeys;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color.fromARGB(255, 109, 55, 160);

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: primary),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          "Performance",
          style: TextStyle(
            fontSize: 25,
            color: primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- GRADE CARD ---
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: primary.withOpacity(0.4)),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "15-Day Grade",
                          style: TextStyle(color: Colors.white70, fontSize: 18),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          grade,
                          style: TextStyle(
                            fontSize: 80,
                            fontWeight: FontWeight.bold,
                            color: grade == "S" ? Colors.amber : primary,
                          ),
                        ),
                        Text(
                          grade == "N/A" 
                              ? "No tasks due yet!" 
                              : "${(completionRate * 100).toStringAsFixed(1)}% Completion",
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // --- STATS ROW ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: _buildStatBox("Total", totalTasks.toString(), primary)),
                      const SizedBox(width: 8),
                      Expanded(child: _buildStatBox("Left", remainingTasks.toString(), Colors.blueAccent)),
                      const SizedBox(width: 8),
                      Expanded(child: _buildStatBox("Missed", missedTasks.toString(), Colors.redAccent)),
                      const SizedBox(width: 8),
                      Expanded(child: _buildStatBox("Done", completedTasks.toString(), Colors.greenAccent)),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // --- GRAPH INTERPRETATION ---
                  const Text(
                    "Activity Graph (Last 15 Days)",
                    style: TextStyle(
                      fontSize: 20,
                      color: primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  
                  Container(
                    height: 200,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: primary.withOpacity(0.2)),
                    ),
                    child: _buildCustomBarChart(primary),
                  ),
                ],
              ),
            ),
    );
  }

  // Helper widget for the small stat boxes
  Widget _buildStatBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // Custom 15-Day Bar Chart
  Widget _buildCustomBarChart(Color primary) {
    // Find the maximum tasks in a single day to scale the bars relative to it
    int maxTasks = 1;
    for (var key in dateKeys) {
      if (dailyStats[key]!["total"]! > maxTasks) {
        maxTasks = dailyStats[key]!["total"]!;
      }
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: dateKeys.map((key) {
        final total = dailyStats[key]!["total"]!;
        final completed = dailyStats[key]!["completed"]!;
        final missed = dailyStats[key]!["missed"]!;
        final remaining = dailyStats[key]!["remaining"]!;
        
        // Calculate relative heights. We multiply by 0.85 to leave 15% empty space
        // at the very top of the graph so the text labels don't get cut off.
        final double totalHeightFactor = (total / maxTasks) * 0.85;
        final double completedHeightFactor = total == 0 ? 0 : (completed / total);

        return Tooltip(
          message: "$key\nAssigned: $total\nDone: $completed\nMissed: $missed\nRemaining: $remaining",
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // The Bar and Text
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final double barHeight = constraints.maxHeight * totalHeightFactor;

                    return Stack(
                      alignment: Alignment.bottomCenter,
                      clipBehavior: Clip.none, // Ensures text doesn't cut off boundaries
                      children: [
                        // The Visual Bar
                        Container(
                          height: barHeight,
                          width: 14,
                          alignment: Alignment.bottomCenter,
                          decoration: BoxDecoration(
                            color: primary.withOpacity(0.3), // Background part (Total Set)
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: FractionallySizedBox(
                            heightFactor: completedHeightFactor,
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              decoration: BoxDecoration(
                                color: primary, // Foreground part (Completed)
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                        
                        // Text Label Floating Above the Bar
                        if (total > 0)
                          Positioned(
                            bottom: barHeight + 4, // Float 4 pixels above the current bar
                            child: Text(
                              "$completed/$total",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              // Day Label (e.g., "12" for 12th of month)
              Text(
                key.split("-")[2], 
                style: const TextStyle(color: Colors.white54, fontSize: 10),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}