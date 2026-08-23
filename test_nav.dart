import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';

void main() {
  NavBarConfig config = NavBarConfig(
    selectedIndex: 0,
    items: [
      ItemConfig(icon: Icon(Icons.home), title: 'Home'),
    ],
    onItemSelected: (index) {},
  );
  Widget navBar = Style15BottomNavBar(navBarConfig: config);
}
