import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:traveling_app/models/trip.dart';
import 'package:traveling_app/widgets/trip_item.dart';

class CanceledTripsScreen extends StatefulWidget {
  final List<Trip> canceledTrips;

  const CanceledTripsScreen(this.canceledTrips, {super.key});

  @override
  State<CanceledTripsScreen> createState() => _CanceledTripsScreenState();
}

class _CanceledTripsScreenState extends State<CanceledTripsScreen>
    with TickerProviderStateMixin {
  late AnimationController _listAnimController;

  final List<String> _quotes = [
    "Every canceled trip is just a postponed adventure. ✨",
    "Sometimes not going is also part of the journey. 🌱",
    "The road not taken will wait for you. 🌍",
    "A pause today means a greater journey tomorrow. 🛤️",
    "Canceled plans make space for new opportunities. 🚪",
  ];

  @override
  void initState() {
    super.initState();
    _listAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    if (widget.canceledTrips.isNotEmpty) {
      _listAnimController.forward();
    }
  }

  @override
  void dispose() {
    _listAnimController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {});
  }

  void _showCanceledStats() {
    final totalCanceled = widget.canceledTrips.length;
    final totalDaysLost = widget.canceledTrips.fold<int>(
        0, (sum, trip) => sum + (trip.duration ?? 0));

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
              "❌ Canceled Trip Stats",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            Text("Total Canceled: $totalCanceled"),
            Text("Total Days Lost: $totalDaysLost"),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final randomQuote = _quotes[Random().nextInt(_quotes.length)];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Canceled Trips",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.redAccent, Colors.deepOrange],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xffff512f), Color(0xffdd2476)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: widget.canceledTrips.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Lottie.asset("assets/cancel.json", width: 200, repeat: true),
                    const SizedBox(height: 10),
                    const Text(
                      "❌ No trips canceled yet!",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(
                      "💭 \"$randomQuote\"",
                      style: const TextStyle(
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: ListView.builder(
                        itemCount: widget.canceledTrips.length,
                        itemBuilder: (ctx, index) {
                          final trip = widget.canceledTrips[index];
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
      floatingActionButton: widget.canceledTrips.isNotEmpty
          ? FloatingActionButton(
              backgroundColor: Colors.redAccent,
              onPressed: _showCanceledStats,
              child: const Icon(Icons.bar_chart, color: Colors.white),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButtonAnimator: FloatingActionButtonAnimator.scaling,
    );
  }
}
