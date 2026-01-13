import 'package:flutter/material.dart';
import 'dart:ui';

void main() {
  runApp(const DecisionDebtApp());
}

class DecisionDebtApp extends StatelessWidget {
  const DecisionDebtApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Decision Debt',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.cyanAccent,
        scaffoldBackgroundColor: const Color(0xFF050505),
        navigationBarTheme: NavigationBarThemeData(
          indicatorColor: Colors.cyanAccent.withOpacity(0.2),
          labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ),
      ),
      home: const MainNavigation(),
    );
  }
}

class DecisionEntry {
  final String title;
  final double cost;
  final DateTime time;
  final double intensity;
  final IconData icon;

  DecisionEntry({
    required this.title,
    required this.cost,
    required this.time,
    required this.intensity,
    required this.icon,
  });
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  double _batteryLevel = 100.0;
  final List<DecisionEntry> _history = [];

  void _logDecision(String title, double baseCost, double multiplier, IconData icon) {
    final finalCost = baseCost *0.5*multiplier;
    setState(() {
      _batteryLevel = (_batteryLevel - finalCost).clamp(0.0, 100.0);
      _history.insert(0, DecisionEntry(
          title: title, 
          cost: finalCost, 
          time: DateTime.now(), 
          intensity: multiplier,
          icon: icon
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      DecisionDebtDashboard(batteryLevel: _batteryLevel, history: _history, onLog: _logDecision),
      HistoryPage(history: _history),
      MusicRechargePage(batteryLevel: _batteryLevel),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.blur_on_rounded), label: 'Status'),
          NavigationDestination(icon: Icon(Icons.stacked_line_chart), label: 'Analysis'),
          NavigationDestination(icon: Icon(Icons.waves_rounded), label: 'Restore'),
        ],
      ),
    );
  }
}

// --- Page 1: Dashboard ---
class DecisionDebtDashboard extends StatelessWidget {
  final double batteryLevel;
  final List<DecisionEntry> history;
  final Function(String, double, double, IconData) onLog;

  const DecisionDebtDashboard({super.key, required this.batteryLevel, required this.history, required this.onLog});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 1.5,
          colors: [Colors.cyanAccent.withOpacity(0.05), Colors.transparent],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _buildHeader(),
              const SizedBox(height: 30),
              _buildMainBattery(),
              const SizedBox(height: 40),
              const Text("QUICK TRACK", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.white70)),
              const SizedBox(height: 15),
              _buildActionGrid(context),
              const SizedBox(height: 30),
              if (history.isNotEmpty) _buildInsightCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("COMMANDER,", style: TextStyle(color: Colors.cyanAccent.withOpacity(0.7), fontSize: 12, fontWeight: FontWeight.bold)),
            const Text("Systems Check", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          ],
        ),
        const CircleAvatar(backgroundColor: Colors.white10, child: Icon(Icons.person_outline, color: Colors.white)),
      ],
    );
  }

  Widget _buildMainBattery() {
    Color statusColor = batteryLevel > 60 ? Colors.cyanAccent : (batteryLevel > 30 ? Colors.orangeAccent : Colors.redAccent);
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer Glow
          Container(
            width: 210, height: 210,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: statusColor.withOpacity(0.15), blurRadius: 40, spreadRadius: 5)],
            ),
          ),
          SizedBox(
            width: 180, height: 180,
            child: CircularProgressIndicator(
              value: batteryLevel / 100,
              strokeWidth: 12,
              backgroundColor: Colors.white10,
              color: statusColor,
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            children: [
              Text("${batteryLevel.toInt()}%", style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: -2)),
              const Text("NEURAL ENERGY", style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildActionGrid(BuildContext context) {
    final Map<String, Map<String, dynamic>> actions = {
      "Socials": {"cost": 8.0, "icon": Icons.alternate_email},
      "Work": {"cost": 15.0, "icon": Icons.terminal},
      "Food": {"cost": 5.0, "icon": Icons.fastfood_outlined},
      "Shopping": {"cost": 12.0, "icon": Icons.shopping_cart_outlined},
    };

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.5,
      children: actions.entries.map((e) => InkWell(
        onTap: () => _openSheet(context, e.key, e.value['cost'], e.value['icon']),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(e.value['icon'], size: 18, color: Colors.cyanAccent),
              const SizedBox(width: 8),
              Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      )).toList(),
    );
  }

  void _openSheet(BuildContext context, String title, double cost, IconData icon) {
    double localWeight = 1.0;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF111111),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              Text("HOW COMPLEX WAS THIS?", style: TextStyle(color: Colors.cyanAccent.withOpacity(0.6), fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Slider(
                value: localWeight, min: 1.0, max: 3.0, divisions: 2,
                activeColor: Colors.cyanAccent,
                onChanged: (v) => setModalState(() => localWeight = v),
              ),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [Text("Minor", style: TextStyle(color: Colors.white38)), Text("Heavy", style: TextStyle(color: Colors.white38))],
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: Colors.cyanAccent, foregroundColor: Colors.black),
                  onPressed: () {
                    onLog(title, cost, localWeight, icon);
                    Navigator.pop(context);
                  },
                  child: const Text("LOG ENERGY DEBT", style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInsightCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.cyanAccent.withOpacity(0.05),
            border: Border.all(color: Colors.cyanAccent.withOpacity(0.2)),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            children: [
              Icon(Icons.insights, color: Colors.cyanAccent),
              SizedBox(width: 15),
              Expanded(child: Text("High frequency of micro-decisions detected. Cognitive load is increasing.", style: TextStyle(fontSize: 13, height: 1.4))),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Page 2: History (The "Log" View) ---
class HistoryPage extends StatelessWidget {
  final List<DecisionEntry> history;
  const HistoryPage({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("NEURAL LOG"), centerTitle: true, backgroundColor: Colors.transparent),
      body: history.isEmpty 
        ? const Center(child: Text("No data streams recorded."))
        : ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: history.length,
            itemBuilder: (context, index) {
              final item = history[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(item.icon, color: Colors.white38),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text("${item.time.hour}:${item.time.minute}", style: const TextStyle(color: Colors.white30, fontSize: 12)),
                        ],
                      ),
                    ),
                    Text("-${item.cost.toInt()}%", style: TextStyle(color: item.intensity > 2 ? Colors.redAccent : Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
              );
            },
          ),
    );
  }
}

// --- Page 3: Recharge (Music) ---
class MusicRechargePage extends StatelessWidget {
  final double batteryLevel;
  const MusicRechargePage({super.key, required this.batteryLevel});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("RECOVERY", style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, letterSpacing: 2)),
              const Text("Soundscapes", style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
              const SizedBox(height: 30),
              const Text("RECOMMENDED FOR YOUR LEVEL", style: TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              SizedBox(
                height: 200,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildMusicCard("Deep Focus", "Alpha Waves", Colors.blue),
                    _buildMusicCard("Zen Mode", "Ambient Nature", Colors.teal),
                    _buildMusicCard("Lo-Fi Recharge", "Soft Beats", Colors.purple),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.cyanAccent.withOpacity(0.2), Colors.transparent]),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white10),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.timer_outlined, size: 40, color: Colors.cyanAccent),
                    SizedBox(height: 10),
                    Text("Protocol: 4-7-8 Breathing", style: TextStyle(fontWeight: FontWeight.bold)),
                    Text("Inhale for 4s, Hold for 7s, Exhale for 8s", textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMusicCard(String title, String sub, Color accent) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.play_circle_fill, size: 50, color: accent),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          Text(sub, style: const TextStyle(color: Colors.white38, fontSize: 10)),
        ],
      ),
    );
  }
}