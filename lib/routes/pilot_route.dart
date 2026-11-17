import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '/app/theme.dart';

/// Carousel prototype page carried over from the FlutterFlow project.
class PilotRoute extends StatefulWidget {
  const PilotRoute({super.key});

  static const String routeName = 'pilot';
  static const String routePath = '/pilot';

  @override
  State<PilotRoute> createState() => _PilotRouteState();
}

class _PilotRouteState extends State<PilotRoute> {
  final _carouselController = CarouselSliderController();

  static const _images = [
    'https://picsum.photos/seed/603/600',
    'https://picsum.photos/seed/54/600',
    'https://picsum.photos/seed/191/600',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: colors.primaryBackground,
        appBar: AppBar(
          backgroundColor: colors.primary,
          automaticallyImplyLeading: false,
          title: Text(
            'Page Title',
            style: GoogleFonts.interTight(
              color: Colors.white,
              fontSize: 22.0,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: false,
          elevation: 2.0,
        ),
        body: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 200.0,
            child: CarouselSlider(
              items: [
                for (final url in _images)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Image.network(
                      url,
                      width: 200.0,
                      height: 200.0,
                      fit: BoxFit.cover,
                    ),
                  ),
              ],
              carouselController: _carouselController,
              options: CarouselOptions(
                initialPage: 1,
                viewportFraction: 0.5,
                disableCenter: true,
                enlargeCenterPage: true,
                enlargeFactor: 0.25,
                enableInfiniteScroll: true,
                scrollDirection: Axis.horizontal,
                autoPlay: false,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
