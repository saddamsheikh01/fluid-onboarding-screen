import 'package:flutter/material.dart';
import 'fluid_card.dart';
import 'fluid_carousel.dart';
import 'constants/app_constants.dart';

class Showcase extends StatefulWidget {
  const Showcase({super.key, required this.title});

  final String title;

  @override
  State<Showcase> createState() => _ShowcaseState();
}

class _ShowcaseState extends State<Showcase> {
  static const List<Map<String, dynamic>> _onboardingData = [
    {
      'color': 'Red',
      'altColor': AppConstants.redAltColor,
      'title': 'Discover Your\nInner Peace',
      'subtitle': 'Embark on a journey of mindfulness with guided meditation sessions designed to bring tranquility to your daily life.',
    },
    {
      'color': 'Yellow',
      'altColor': AppConstants.yellowAltColor,
      'title': 'Enhance Your\nFocus & Clarity',
      'subtitle': 'Boost productivity and mental clarity through scientifically-proven breathing techniques and concentration exercises.',
    },
    {
      'color': 'Blue',
      'altColor': AppConstants.blueAltColor,
      'title': 'Rest & Recharge\nYour Mind',
      'subtitle': 'Experience deep, restorative sleep with our collection of soothing sounds and calming bedtime stories.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FluidCarousel(
        children: _onboardingData.map((data) => FluidCard(
          color: data['color'] as String,
          altColor: data['altColor'] as Color,
          title: data['title'] as String,
          subtitle: data['subtitle'] as String,
        )).toList(),
      ),
    );
  }
}