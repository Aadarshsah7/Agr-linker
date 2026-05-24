import 'package:flutter/material.dart';

class ResponsiveLayout extends StatelessWidget {
  final Widget desktop; // width >= 1024
  final Widget tablet; // width >= 768
  final Widget mobile; // width < 768

  const ResponsiveLayout({
    super.key,
    required this.desktop,
    required this.tablet,
    required this.mobile,
  });

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    if (w >= 1024) return desktop;
    if (w >= 768) return tablet;
    return mobile;
  }
}
