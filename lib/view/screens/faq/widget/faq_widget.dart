import 'package:flutter/material.dart';
import 'package:viser_gold/core/utils/dimensions.dart';
import 'package:viser_gold/core/utils/my_color.dart';
import 'package:viser_gold/core/utils/style.dart';
import 'package:viser_gold/view/components/animated_widget/expanded_widget.dart';
import 'package:viser_gold/view/components/container/custom_container.dart';
import 'package:get/get.dart';

class FaqListItem extends StatelessWidget {
  final String question;
  final String answer;
  final int index;
  final int selectedIndex;
  final VoidCallback press;

  const FaqListItem({super.key, required this.answer, required this.question, required this.index, required this.press, required this.selectedIndex});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: press,
      child: CustomContainer(
        padding: EdgeInsets.symmetric(horizontal: Dimensions.space15, vertical: Dimensions.space20),
        color: MyColor.colorWhite.withValues(alpha: 0.05),
        radius: 8,
        border: Border.all(color: MyColor.colorWhite.withValues(alpha: 0.1), width: .5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.7,
                  child: Text(question.tr, style: lightDefault.copyWith(fontWeight: FontWeight.w600)),
                ),
                SizedBox(
                  height: 30,
                  width: 30,
                  child: Icon(index == selectedIndex ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: MyColor.iconColor, size: 20),
                )
              ],
            ),
            ExpandedSection(
              expand: index == selectedIndex,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: Dimensions.space10),
                  Text(
                    answer.tr,
                    style: lightDefault.copyWith(fontWeight: FontWeight.w500, color: MyColor.bodyTextColor),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
