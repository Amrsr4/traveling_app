import 'package:flutter/material.dart';
import 'package:traveling_app/screens/category_trips_screen.dart';

class CategoryItem extends StatelessWidget {
  final String id;
  final String title;
  final String imageUrl;

  const CategoryItem({
    super.key,
    required this.title,
    required this.imageUrl,
    required this.id,
  });

  void selectCategory(BuildContext ctx) {
    Navigator.of(ctx).pushNamed(
      CategoryTripsScreen.screenRoute,
      arguments: {
        'id': id,
        'title': title,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(15),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => selectCategory(context),
        splashColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // الصورة
            Ink.image(
              image: NetworkImage(imageUrl),
              height: 250,
              fit: BoxFit.cover,
            ),
            // طبقة سوداء شفافة (fade effect)
            Container(
              height: 250,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.4), // درجة التعتيم
              ),
            ),
            // النص فوق الصورة
            Text(
              title,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                shadows: [
                  Shadow(
                    offset: Offset(1.0, 1.0),
                    blurRadius: 3.0,
                    color: Color.fromARGB(200, 0, 0, 0),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
