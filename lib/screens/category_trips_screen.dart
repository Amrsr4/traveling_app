import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:traveling_app/models/trip.dart';
import 'package:traveling_app/widgets/trip_item.dart';

class CategoryTripsScreen extends StatefulWidget {
  static const screenRoute = '/category-trips';

  final List<Trip> availableTrips;

  const CategoryTripsScreen(this.availableTrips, {super.key});

  @override
  State<CategoryTripsScreen> createState() => _CategoryTripsScreenState();
}

class _CategoryTripsScreenState extends State<CategoryTripsScreen>
    with TickerProviderStateMixin {
  late String categoryTitle;
  late List<Trip> displayedTrips;
  late List<Trip> originalTrips;

  bool _loadedInitData = false;
  String _searchQuery = "";
  String _sortOption = "Default";

  late AnimationController _listAnimController;
  final List<String> _quotes = [
    "The journey of a thousand miles begins with a single step. 🌍",
    "Collect moments, not things. ✨",
    "Travel far enough, you meet yourself. 🧳",
    "Adventure awaits, go find it! 🏔️",
    "Don’t be a tourist, be a traveler. 🌎",
  ];

  @override
  void initState() {
    super.initState();
    _listAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void didChangeDependencies() {
    if (!_loadedInitData) {
      final routeArgs =
          ModalRoute.of(context)!.settings.arguments as Map<String, String>;

      final categoryId = routeArgs['id'] ?? '';
      categoryTitle = routeArgs['title'] ?? 'Category';

      originalTrips = widget.availableTrips.where((trip) {
        return trip.categories.contains(categoryId);
      }).toList();

      displayedTrips = List.from(originalTrips);

      _loadedInitData = true;
      _listAnimController.forward();
    }
    super.didChangeDependencies();
  }

  void _removeTrip(String tripId) {
    setState(() {
      displayedTrips.removeWhere((trip) => trip.id == tripId);
    });
  }

  void _applyFilters() {
    List<Trip> filtered = originalTrips
        .where((trip) =>
            trip.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    if (_sortOption == "Duration") {
      filtered.sort((a, b) => (a.duration ?? 0).compareTo(b.duration ?? 0));
    } else if (_sortOption == "Season") {
      filtered.sort((a, b) => a.season.index.compareTo(b.season.index));
    }

    setState(() {
      displayedTrips = filtered;
    });
  }

  @override
  void dispose() {
    _listAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final randomQuote = _quotes[Random().nextInt(_quotes.length)];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          categoryTitle,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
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
        elevation: 4,
        actions: [
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _sortOption,
              dropdownColor: Colors.indigo,
              icon: const Icon(Icons.sort, color: Colors.white),
              items: ["Default", "Duration", "Season"]
                  .map((option) => DropdownMenuItem(
                        value: option,
                        child: Text(option,
                            style: const TextStyle(color: Colors.white)),
                      ))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  _sortOption = val ?? "Default";
                  _applyFilters();
                });
              },
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xff6a11cb), Color(0xff2575fc)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: TextField(
                onChanged: (val) {
                  _searchQuery = val;
                  _applyFilters();
                },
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
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                "✨ $randomQuote",
                style: const TextStyle(
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: displayedTrips.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Lottie.asset("assets/empty.json", width: 200),
                          const SizedBox(height: 10),
                          const Text(
                            "No trips match your search/filters 😢",
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.white),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: displayedTrips.length,
                      itemBuilder: (ctx, index) {
                        final trip = displayedTrips[index];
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
                            removeItem: _removeTrip,
                            trip: trip,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
