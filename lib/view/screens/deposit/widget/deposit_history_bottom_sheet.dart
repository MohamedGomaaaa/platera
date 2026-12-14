import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:viser_gold/core/utils/dimensions.dart';
import 'package:viser_gold/core/utils/my_color.dart';
import 'package:viser_gold/core/utils/my_images.dart';
import 'package:viser_gold/core/utils/my_strings.dart';
import 'package:viser_gold/core/utils/style.dart';
import 'package:viser_gold/data/controller/deposit/deposit_history_controller.dart';
import 'package:viser_gold/view/components/buttons/circle_icon_button.dart';
import 'package:viser_gold/view/components/container/custom_container.dart';
import 'package:viser_gold/view/components/divider/custom_divider.dart';
import 'package:get/get.dart';

class DepositHistoryBottomSheet extends StatefulWidget {
  final int index;
  const DepositHistoryBottomSheet({super.key, required this.index});

  @override
  State<DepositHistoryBottomSheet> createState() => _DepositHistoryBottomSheetState();
}

class _DepositHistoryBottomSheetState extends State<DepositHistoryBottomSheet> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<DepositController>(builder: (controller) {
      var transaction = controller.depositList[widget.index];
      return Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut,
            padding: EdgeInsets.symmetric(horizontal: Dimensions.space20, vertical: Dimensions.space15),
            decoration: BoxDecoration(
              boxShadow: [BoxShadow(color: MyColor.primaryColor.withValues(alpha: 0.1), blurRadius: 10, offset: Offset(0, -10))],
              borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
              gradient: LinearGradient(colors: [MyColor.colorBlack, MyColor.colorBlack.withValues(alpha: 0.01)], begin: Alignment.topLeft, end: Alignment.bottomRight, stops: [0.0, 0.1]),
              image: DecorationImage(image: AssetImage(MyImages.bgShape), fit: BoxFit.cover, colorFilter: ColorFilter.mode(Colors.black12.withValues(alpha: 0.4), BlendMode.srcOver)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: MyColor.colorGrey, borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                SizedBox(height: Dimensions.space20),
                Text(MyStrings.details.tr, style: semiBoldDefault.copyWith(fontSize: 20, color: MyColor.colorWhite)),
                SizedBox(height: Dimensions.space20),
                CustomContainer(
                  width: MediaQuery.of(context).size.width,
                  padding: EdgeInsets.symmetric(horizontal: Dimensions.space20, vertical: Dimensions.space15),
                  color: MyColor.colorWhite.withValues(alpha: 0.05),
                  radius: 12,
                  child: Column(
                    children: List.generate(
                      transaction.detail?.length ?? 0,
                      (index) {
                        var detail = transaction.detail?[index];
                        return infoRow(
                          detail?.name ?? '',
                          detail?.value ?? '',
                          isLast: index == (transaction.detail?.length ?? 0) - 1,
                          isFile: detail?.type == "file",
                        );
                      },
                    ),
                  ),
                ),
                SizedBox(height: Dimensions.space10),
                if (transaction.adminFeedback.toString() != "null") ...[
                  CustomContainer(
                    width: MediaQuery.of(context).size.width,
                    padding: EdgeInsets.symmetric(horizontal: Dimensions.space20, vertical: Dimensions.space15),
                    color: MyColor.colorWhite.withValues(alpha: 0.05),
                    radius: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(MyStrings.adminFeedback.tr, style: boldDefault.copyWith(fontSize: 16)),
                        Text(transaction.adminFeedback ?? '', style: lightDefault.copyWith(fontSize: 12, color: MyColor.colorWhite)),
                      ],
                    ),
                  ),
                  SizedBox(height: Dimensions.space20),
                ],
              ],
            ),
          ),
          Positioned(
            top: -20,
            right: 10,
            child: GestureDetector(
              onTap: () => Get.back(),
              child: CircleIconButton(color: MyColor.cardBgColor, icon: Icon(Icons.keyboard_double_arrow_down, color: MyColor.redCancelTextColor)).animate().fadeIn(delay: 100.ms, duration: 300.ms, begin: 0, curve: Curves.easeInOut),
            ),
          ),
        ],
      );
    });
  }

  Widget infoRow(String title, String value, {bool isLast = false, bool isFile = false}) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: lightDefault.copyWith(color: MyColor.bodyTextColor)),
            isFile
                ? GestureDetector(
                    onTap: () => Get.find<DepositController>().downloadAttachment(value, context),
                    child: Container(
                      alignment: Alignment.centerRight,
                      padding: EdgeInsets.symmetric(horizontal: Dimensions.space10, vertical: Dimensions.space5),
                      decoration: BoxDecoration(
                        color: MyColor.highPriorityPurpleColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(Dimensions.mediumRadius),
                        border: Border.all(color: MyColor.highPriorityPurpleColor, width: .5),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.file_present, color: MyColor.highPriorityPurpleColor),
                          SizedBox(width: Dimensions.space5),
                          if (Get.find<DepositController>().downloadId == value) ...[
                            Text(MyStrings.downloading.tr, style: lightDefault.copyWith(color: MyColor.highPriorityPurpleColor)),
                          ] else ...[
                            Text(MyStrings.attachment.tr, style: lightDefault.copyWith(color: MyColor.highPriorityPurpleColor)),
                          ],
                        ],
                      ),
                    ),
                  )
                : Expanded(
                    child: Text(
                      value,
                      style: regularDefault.copyWith(color: MyColor.colorWhite),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  ),
          ],
        ),
        if (!isLast) CustomDivider(color: MyColor.colorWhite.withValues(alpha: 0.1), height: 1, space: Dimensions.space10),
      ],
    );
  }
}
