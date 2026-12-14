import 'package:flutter/material.dart';
import 'package:viser_gold/core/utils/dimensions.dart';
import 'package:viser_gold/core/utils/my_color.dart';
import 'package:viser_gold/core/utils/style.dart';
import 'package:get/get.dart';

class ChipWidget extends StatelessWidget {
  final String name;
  final bool hasError;

  const ChipWidget({super.key, required this.name, required this.hasError});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Chip(
          avatar: Icon(hasError ? Icons.cancel : Icons.check_circle, color: hasError ? Colors.red : Colors.green, size: 15),
          shape: StadiumBorder(side: BorderSide(color: hasError ? Colors.red : Colors.green, width: 1)),
          label: Text(
            name.tr,
            style: regularDefault.copyWith(fontSize: Dimensions.fontExtraSmall, color: hasError ? Colors.red : Colors.green),
          ),
          backgroundColor: MyColor.cardBgColor,
        ),
        const SizedBox(
          width: 5,
        ),
      ],
    );
  }
}
