import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'preferences_service.dart';
import 'history_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  int waterIntake = 0;
  final int waterGoal = 8;
  int caloriesConsumed = 0;
  final int calorieGoal = 2200;

  double bmiScore = 0.0;
  String bmiStatus = "--";
  Color bmiStatusColor = Colors.grey;


  List<FlSpot> weightSpots = [];
  double minWeight = 0;
  double maxWeight = 100;

  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }


  Future<void> _loadData() async {
    final data = await PreferencesService.loadUserData();

    List<String> weightHistory = await PreferencesService.getWeightHistory();
    List<FlSpot> tempSpots = [];

    weightHistory.sort();

    if (weightHistory.length > 10) {
      weightHistory = weightHistory.sublist(weightHistory.length - 10);
    }

    for (int i = 0; i < weightHistory.length; i++) {

      double weight = double.parse(weightHistory[i].split(':')[1]);
      tempSpots.add(FlSpot(i.toDouble(), weight));
    }

    double currentWeight = data['weight'];
    double height = data['height'];

    setState(() {
      waterIntake = data['water'];
      caloriesConsumed = data['calories'];
      weightSpots = tempSpots;


      if (weightSpots.isNotEmpty) {

        List<double> weights = weightSpots.map((e) => e.y).toList();
        weights.add(currentWeight);
        weights.sort();
        minWeight = weights.first - 5;
        maxWeight = weights.last + 5;
      } else {

        minWeight = currentWeight - 10;
        maxWeight = currentWeight + 10;
      }

      double heightInMeters = height / 100;
      if (heightInMeters > 0) {
        bmiScore = currentWeight / (heightInMeters * heightInMeters);
        if (bmiScore < 18.5) {
          bmiStatus = "Underweight";
          bmiStatusColor = Colors.orangeAccent;
        } else if (bmiScore < 25) {
          bmiStatus = "Normal Weight";
          bmiStatusColor = Colors.greenAccent;
        } else if (bmiScore < 30) {
          bmiStatus = "Overweight";
          bmiStatusColor = Colors.orange;
        } else {
          bmiStatus = "Obese";
          bmiStatusColor = Colors.redAccent;
        }
      }
    });
  }

  void _saveData() {
    PreferencesService.saveDailyProgress(waterIntake, caloriesConsumed);
  }
  void _showUpdateWeightDialog() {
    TextEditingController weightController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Update Weight"),
        content: TextField(
          controller: weightController,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: "Current Weight (kg)",
            border: OutlineInputBorder(),
            suffixText: "kg",
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              double? newWeight = double.tryParse(weightController.text);
              if (newWeight != null) {

                await PreferencesService.saveWeight(newWeight);
                _loadData();
                Navigator.pop(context);
              }
            },
            child: const Text("Update"),
          )
        ],
      ),
    );
  }


  void addWater() {
    if (waterIntake < waterGoal) {
      setState(() { waterIntake++; });
      _saveData();
    }
  }

  void removeWater() {
    if (waterIntake > 0) {
      setState(() { waterIntake--; });
      _saveData();
    }
  }

  void addCalories(int amount) {
    setState(() { caloriesConsumed += amount; });
    _saveData();
  }
  void _showAddCalorieDialog() {
    TextEditingController calorieInputController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add Calories"),
        content: TextField(
          controller: calorieInputController,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: "Calories (kcal)",
            hintText: "e.g. 450",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              int? val = int.tryParse(calorieInputController.text);
              if (val != null) addCalories(val);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  void _onItemTapped(int index) {
    setState(() { _selectedIndex = index; });
  }

  List<Widget> get _pages => [
    _buildDashboardContent(),
    const HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(_selectedIndex == 0 ? "Fitness Tracker" : "History"),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: "History"),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.teal,
        onTap: _onItemTapped,
      ),
    );
  }

  Widget _buildDashboardContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Hello, Champion!", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          const Text("Here is your daily summary", style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 20),
          _buildBMICard(),
          const SizedBox(height: 20),
          Row(children: [Expanded(child: _buildWaterCard()), const SizedBox(width: 16), Expanded(child: _buildCalorieCard())]),
          const SizedBox(height: 25),


          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Weight Progress", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              TextButton.icon(
                onPressed: _showUpdateWeightDialog,
                icon: const Icon(Icons.edit, size: 18),
                label: const Text("Update"),
              )
            ],
          ),
          const SizedBox(height: 10),
          _buildWeightChart(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }


  Widget _buildWeightChart() {
    return Container(
      height: 250,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)],
      ),
      child: weightSpots.isEmpty
          ? const Center(child: Text("No weight data yet. Update your weight!"))
          : LineChart(
        LineChartData(
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          titlesData: const FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (weightSpots.length - 1).toDouble(),
          minY: minWeight,
          maxY: maxWeight,
          lineBarsData: [
            LineChartBarData(
              spots: weightSpots,
              isCurved: true,
              color: Colors.teal,
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(show: true, color: Colors.teal.withOpacity(0.2)),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildBMICard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.teal,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.teal.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text("BMI Score", style: TextStyle(color: Colors.white70, fontSize: 16)),
            const SizedBox(height: 5),
            Text(bmiScore.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
            Text(bmiStatus, style: TextStyle(color: bmiStatusColor, fontWeight: FontWeight.bold)),
          ]),
          const Icon(Icons.monitor_weight_outlined, color: Colors.white, size: 60),
        ],
      ),
    );
  }

  Widget _buildWaterCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)],
      ),
      child: Column(children: [
        const Icon(Icons.water_drop, color: Colors.blueAccent, size: 40),
        const SizedBox(height: 10),
        const Text("Water", style: TextStyle(fontWeight: FontWeight.bold)),
        Text("$waterIntake / $waterGoal 250 ml", style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 10),
        LinearProgressIndicator(value: waterIntake / waterGoal, backgroundColor: Colors.grey[200], color: Colors.blueAccent, minHeight: 8, borderRadius: BorderRadius.circular(5)),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          InkWell(onTap: removeWater, child: const Icon(Icons.remove_circle_outline, color: Colors.grey)),
          const SizedBox(width: 15),
          InkWell(onTap: addWater, child: const Icon(Icons.add_circle, color: Colors.blueAccent, size: 30)),
        ])
      ]),
    );
  }

  Widget _buildCalorieCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)],
      ),
      child: Column(children: [
        const Icon(Icons.local_fire_department, color: Colors.orange, size: 40),
        const SizedBox(height: 10),
        const Text("Calories", style: TextStyle(fontWeight: FontWeight.bold)),
        Text("$caloriesConsumed / $calorieGoal", style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 10),
        LinearProgressIndicator(value: caloriesConsumed / calorieGoal, backgroundColor: Colors.grey[200], color: Colors.orange, minHeight: 8, borderRadius: BorderRadius.circular(5)),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: _showAddCalorieDialog,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white, minimumSize: const Size(60, 30), padding: EdgeInsets.zero),
          child: const Text("+ Meal", style: TextStyle(fontSize: 12)),
        ),
      ]),
    );
  }
}