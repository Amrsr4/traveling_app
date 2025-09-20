import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:traveling_app/models/trip.dart';
import 'package:traveling_app/screens/trip_detail_screen.dart';

class TripItem extends StatelessWidget {
  final String id;
  final String title;
  final String imageUrl;
  final int duration;
  final TripType tripType;
  final Season season;
  final Function removeItem;

  final Trip trip;

  const TripItem({
    super.key,
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.duration,
    required this.tripType,
    required this.season,
    required this.removeItem,
    required this.trip,
  });

  String get seasonText {
    switch (season) {
      case Season.Winter:
        return 'Winter';
      case Season.Spring:
        return 'Spring';
      case Season.Summer:
        return 'Summer';
      case Season.Autumn:
        return 'Autumn';
    }
  }

  String get tripTypeText {
    switch (tripType) {
      case TripType.Exploration:
        return 'Exploration';
      case TripType.Recovery:
        return 'Recovery';
      case TripType.Activities:
        return 'Activities';
      case TripType.Therapy:
        return 'Therapy';
      case TripType.Cultural:
        return 'Cultural';
      case TripType.Wellness:
        return 'Wellness';
      case TripType.Adventure:
        return 'Adventure';
      default:
        return 'Unknown';
    }
  }

  void selectTrip(BuildContext context) {
    Navigator.of(context)
        .pushNamed(
      TripDetailScreen.screenRoute,
      arguments: id,
    )
        .then((result) {
      if (result != null) {
        removeItem(result);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => selectTrip(context),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 5,
        margin: const EdgeInsets.all(10),
        child: Column(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (ctx, url) => Container(
                      height: 250,
                      color: Colors.grey.shade300,
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    errorWidget: (ctx, url, error) => Container(
                      height: 250,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.broken_image,
                          color: Colors.red, size: 40),
                    ),
                  ),
                ),
                // Title overlay at bottom
                Container(
                  height: 250,
                  alignment: Alignment.bottomLeft,
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0),
                        Colors.black.withOpacity(0.7),
                      ],
                      stops: const [0.6, 1],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      overflow: TextOverflow.ellipsis,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Icon(Icons.today, color: Colors.deepOrange),
                  const SizedBox(width: 6),
                  Text('$duration days'),
                  const Spacer(),
                  const Icon(Icons.category, color: Colors.deepOrange),
                  const SizedBox(width: 6),
                  Text(tripTypeText),
                  const Spacer(),
                  const Icon(Icons.wb_sunny, color: Colors.deepOrange),
                  const SizedBox(width: 6),
                  Text(seasonText),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
