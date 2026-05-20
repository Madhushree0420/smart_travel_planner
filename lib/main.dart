import 'package:flutter/material.dart';

void main() {
  runApp(const SmartTravelApp());
}

class SmartTravelApp extends StatelessWidget {
  const SmartTravelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ---------------- BUDGET ----------------
  double budget = 0;
  double totalExpense = 0;

  final budgetController = TextEditingController();
  final expenseController = TextEditingController();

  String category = "Food";

  List<Map<String, dynamic>> expenses = [];

  // ---------------- TRAVEL ----------------
  final sourceController = TextEditingController();
  final destinationController = TextEditingController();

  String source = "";
  String destination = "";
  double distance = 0;

  List<String> nearbyPlaces = [];

  Map<String, List<String>> placeData = {
    "mysore": ["Mysore Palace", "Zoo", "Brindavan Garden", "Chamundi Hills"],
    "bangalore": ["Lalbagh", "Cubbon Park", "UB City", "ISKCON Temple"],
    "goa": ["Baga Beach", "Calangute Beach", "Fort Aguada"],
    "delhi": ["India Gate", "Red Fort", "Lotus Temple"],
  };

  // ---------------- BUDGET FUNCTIONS ----------------
  void setBudget() {
    if (budgetController.text.isEmpty) return;

    setState(() {
      budget = double.tryParse(budgetController.text) ?? 0;
      budgetController.clear();
    });
  }

  void addExpense() {
    if (expenseController.text.isEmpty) return;

    double amount = double.tryParse(expenseController.text) ?? 0;

    setState(() {
      expenses.add({
        "amount": amount,
        "category": category,
      });

      totalExpense += amount;
      expenseController.clear();
    });
  }

  void deleteExpense(int index) {
    setState(() {
      totalExpense -= expenses[index]["amount"];
      expenses.removeAt(index);
    });
  }

  // ---------------- TRAVEL FUNCTIONS ----------------
  void findRoute() {
    String src = sourceController.text.toLowerCase().trim();
    String dest = destinationController.text.toLowerCase().trim();

    if (src.isEmpty || dest.isEmpty) return;

    setState(() {
      source = src;
      destination = dest;

      distance = (src.length + dest.length) * 10.0;

      nearbyPlaces = placeData[dest] ?? [
        "City Park",
        "Museum",
        "Local Market",
        "Tourist Spot"
      ];
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Route Calculated ✔"),
        backgroundColor: Colors.green,
      ),
    );
  }

  // ---------------- CALCULATIONS ----------------
  double get remaining => budget - totalExpense;

  double get progress {
    if (budget == 0) return 0;
    return (totalExpense / budget).clamp(0, 1);
  }

  double get costPerKm {
    if (distance == 0) return 0;
    return totalExpense / distance;
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Smart Travel Planner Pro"),
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue, Colors.indigo],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [

                // ================= BUDGET =================
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        const Text("BUDGET SYSTEM"),

                        TextField(
                          controller: budgetController,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(hintText: "Enter budget"),
                        ),

                        ElevatedButton(
                          onPressed: setBudget,
                          child: const Text("Set Budget"),
                        ),

                        LinearProgressIndicator(value: progress),

                        Text("Remaining: ₹${remaining.toStringAsFixed(2)}"),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // ================= EXPENSE =================
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        const Text("EXPENSE TRACKER"),

                        TextField(
                          controller: expenseController,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(hintText: "Enter amount"),
                        ),

                        DropdownButton<String>(
                          value: category,
                          items: const [
                            DropdownMenuItem(value: "Food", child: Text("Food")),
                            DropdownMenuItem(value: "Travel", child: Text("Travel")),
                            DropdownMenuItem(value: "Hotel", child: Text("Hotel")),
                          ],
                          onChanged: (val) {
                            setState(() {
                              category = val!;
                            });
                          },
                        ),

                        ElevatedButton(
                          onPressed: addExpense,
                          child: const Text("Add Expense"),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // ================= TRAVEL PLANNER =================
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        const Text("TRAVEL PLANNER"),

                        TextField(
                          controller: sourceController,
                          decoration:
                              const InputDecoration(hintText: "Source"),
                        ),

                        TextField(
                          controller: destinationController,
                          decoration:
                              const InputDecoration(hintText: "Destination"),
                        ),

                        ElevatedButton(
                          onPressed: findRoute,
                          child: const Text("Find Route"),
                        ),

                        if (source.isNotEmpty && destination.isNotEmpty)
                          Column(
                            children: [
                              Text("From: $source"),
                              Text("To: $destination"),
                              Text(
                                  "Distance: ${distance.toStringAsFixed(2)} km"),
                              Text(
                                  "Cost/km: ₹${costPerKm.toStringAsFixed(2)}"),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // ================= NEARBY PLACES =================
                if (nearbyPlaces.isNotEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          const Text("NEARBY PLACES"),

                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: nearbyPlaces.length,
                            itemBuilder: (context, index) {
                              return ListTile(
                                leading: const Icon(Icons.place),
                                title: Text(nearbyPlaces[index]),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 10),

                // ================= EXPENSE LIST =================
                const Text("EXPENSE LIST"),

                expenses.isEmpty
                    ? const Text("No expenses added")
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: expenses.length,
                        itemBuilder: (context, index) {
                          final item = expenses[index];

                          return ListTile(
                            title: Text("₹${item["amount"]}"),
                            subtitle: Text(item["category"]),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deleteExpense(index),
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}