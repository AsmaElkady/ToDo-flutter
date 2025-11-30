import 'package:flutter/material.dart';
import 'package:todo/core/ui_model/nav_item.dart';
import 'package:todo/features/home/home.dart';

class AppUiConstant {
  AppUiConstant._();

  static List<NavItem> navlist = [
    NavItem(title: "Home", route: HomeScreen(), icon: Icons.home),

  ];
}
