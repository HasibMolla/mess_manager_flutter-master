import 'package:flutter/material.dart';
import 'package:mass_manager/core/constants/colors.dart';

AppBar CustomAppBar( barName){
  return AppBar(
    backgroundColor: AppColors.primary,
    title:  Center(
      child: Text(
        barName,
        style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            fontFamily: 'kalpurush',
            color: Colors.white),
      ),
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        bottom: Radius.circular(20), // Adjust the radius for circular edges
      ),
    ),
  );
}


