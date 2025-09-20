import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:confetti/confetti.dart';
import 'package:traveling_app/models/trip.dart';
import 'package:traveling_app/widgets/trip_item.dart';
import 'package:fl_chart/fl_chart.dart';

class BookedTripsScreen extends StatefulWidget {
  final List<Trip> bookedTrips;

  const BookedTripsScreen(this.bookedTrips, {super.key});

  @override
  State<BookedTripsScreen> createState() => _BookedTripsScreenState();
}

class _BookedTripsScreenState extends State<BookedTripsScreen>
    with TickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _listAnimController;
  late TextEditingController _searchController;

  String _searchQuery = "";
  final List<String> _quotes = [
    "Travel is the only thing you buy that makes you richer.",
    "Jobs fill your pocket, but adventures fill your soul.",
    "Life is short and the world is wide.",
    "Adventure may hurt you, but monotony will kill you.",
    "Don’t listen to what they say, go see.",
  ];

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));

    _listAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _searchController = TextEditingController();

    if (widget.bookedTrips.isNotEmpty) {
      _confettiController.play();
      _listAnimController.forward();
    }

    // Special surprise confetti if > 5 trips booked
    if (widget.bookedTrips.length >= 5) {
      Future.delayed(const Duration(seconds: 1), () {
        _confettiController.play();
        showDialog(
          context: context,
          builder: (_) => Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Lottie.asset("assets/celebration.json", width: 150),
                  const SizedBox(height: 10),
                  const Text(
                    "Wow! You're a travel star! 🌟",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Text("Keep exploring, the world is yours!"),
                ],
              ),
            ),
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _listAnimController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {});
  }

  void _showTripStats() {
    final totalTrips = widget.bookedTrips.length;
    final totalDays = widget.bookedTrips.fold<int>(
        0, (sum, trip) => sum + (trip.duration ?? 0));
    final avgDuration = totalTrips > 0 ? (totalDays / totalTrips).toStringAsFixed(1) : "0";

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "📊 Your Trip Stats",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(
                        color: Colors.blue,
                        value: totalTrips.toDouble(),
                        title: "$totalTrips Trips"),
                    PieChartSectionData(
                        color: Colors.green,
                        value: totalDays.toDouble(),
                        title: "$totalDays Days"),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),
            Text("Total Trips: $totalTrips"),
            Text("Total Duration: $totalDays days"),
            Text("Average Trip: $avgDuration days"),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final randomQuote = _quotes[Random().nextInt(_quotes.length)];
    final filteredTrips = widget.bookedTrips
        .where((trip) =>
            trip.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Booked Trips",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.indigo, Colors.purple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: "Search trips...",
                filled: true,
                fillColor: Colors.white.withOpacity(0.9),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xff6a11cb), Color(0xff2575fc)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: widget.bookedTrips.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Lottie.asset("assets/empty.json", width: 200, repeat: true),
                    const SizedBox(height: 10),
                    const Text(
                      "🛄 No trips booked yet!",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Book a Trip"),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(
                      "🌍 \"$randomQuote\"",
                      style: const TextStyle(
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: ListView.builder(
                        itemCount: filteredTrips.length,
                        itemBuilder: (ctx, index) {
                          final trip = filteredTrips[index];
                          final animation = Tween<double>(begin: 0, end: 1).animate(
                            CurvedAnimation(
                              parent: _listAnimController,
                              curve: Interval(index * 0.1, 1,
                                  curve: Curves.easeOut),
                            ),
                          );
                          return FadeTransition(
                            opacity: animation,
                            child: TripItem(
                              id: trip.id,
                              title: trip.title,
                              imageUrl: trip.imageUrl,
                              duration: trip.duration,
                              tripType: trip.tripType,
                              season: trip.season,
                              removeItem: (_) {},
                              trip: trip,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
      ),
      floatingActionButton: widget.bookedTrips.isNotEmpty
          ? FloatingActionButton(
              backgroundColor: Colors.deepPurple,
              onPressed: _showTripStats,
              child: const Icon(Icons.bar_chart, color: Colors.white),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButtonAnimator: FloatingActionButtonAnimator.scaling,
      persistentFooterButtons: [
        if (widget.bookedTrips.isNotEmpty)
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: [Colors.orange, Colors.pink, Colors.green, Colors.blue],
          ),
      ],
    );
  }
}
