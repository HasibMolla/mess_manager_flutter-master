import 'package:flutter/material.dart';

class EndFloatUpLocation extends FloatingActionButtonLocation {
  final double offsetY;
  EndFloatUpLocation({this.offsetY = 120});

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final double fabX = scaffoldGeometry.scaffoldSize.width -
        scaffoldGeometry.floatingActionButtonSize.width -
        scaffoldGeometry.minInsets.right - 16;

    final double fabY = scaffoldGeometry.scaffoldSize.height -
        scaffoldGeometry.floatingActionButtonSize.height -
        scaffoldGeometry.minInsets.bottom - offsetY;

    return Offset(fabX, fabY);
  }
}
