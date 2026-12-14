import 'package:viser_gold/core/helper/string_format_helper.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:viser_gold/core/utils/dimensions.dart';
import 'package:viser_gold/core/utils/my_color.dart';
import 'package:viser_gold/core/utils/my_images.dart';
import 'package:viser_gold/core/utils/my_strings.dart';
import 'package:viser_gold/core/utils/style.dart';
import 'package:viser_gold/data/controller/gift/gift_controller.dart';
import 'package:viser_gold/view/components/buttons/circle_icon_button.dart';
import 'package:viser_gold/view/components/buttons/rounded_button.dart';
import 'package:viser_gold/view/components/container/custom_container.dart';

class GiftChargeBottomSheet extends StatefulWidget {
  final String amount;
  const GiftChargeBottomSheet({super.key, required this.amount});

  @override
  State<GiftChargeBottomSheet> createState() => _GiftChargeBottomSheetState();
}

class _GiftChargeBottomSheetState extends State<GiftChargeBottomSheet> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<GiftController>(
      builder: (controller) {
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
                  CustomContainer(
                    width: MediaQuery.of(context).size.width,
                    padding: EdgeInsets.symmetric(horizontal: Dimensions.space20, vertical: Dimensions.space15),
                    color: MyColor.colorWhite.withValues(alpha: 0.05),
                    radius: 12,
                    child: Column(
                      children: [
                        infoRow(MyStrings.goldQuantity.tr, "${(AppConverter.formatDouble(widget.amount) / AppConverter.formatDouble(controller.selectedGoldCategory?.category?.price ?? "0")).toStringAsFixed(4)} ${MyStrings.gram.tr}"),
                        SizedBox(height: Dimensions.space15),
                        infoRow(MyStrings.goldValue.tr, "${controller.currencySym}${AppConverter.formatNumber(widget.amount)}"),
                        SizedBox(height: Dimensions.space15),
                        infoRow(
                          "${MyStrings.charge.tr} (${controller.currencySym}${AppConverter.formatNumber(controller.chargeLimit?.fixedCharge ?? "0")} + ${AppConverter.formatNumber(controller.chargeLimit?.percentCharge ?? "0")}%)",
                          "${controller.currencySym}${AppConverter.sum(AppConverter.formatNumber(controller.chargeLimit?.fixedCharge ?? "0"), AppConverter.calculatePercentage(widget.amount, controller.chargeLimit?.percentCharge ?? "0"))} ${controller.currency}",
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: Dimensions.space20),
                  RoundedButton(
                    text: MyStrings.submit,
                    onTap: () {
                      Get.back();
                      controller.submitGiftGold(widget.amount);
                    },
                    isLoading: controller.isSubmitLoading,
                  ),
                ],
              ),
            ),
            Positioned(
              top: -20,
              right: 10,
              child: GestureDetector(
                onTap: () => Get.back(),
                child: CircleIconButton(
                  color: MyColor.cardBgColor,
                  icon: Icon(Icons.keyboard_double_arrow_down, color: MyColor.redCancelTextColor),
                ).animate().fadeIn(delay: 100.ms, duration: 300.ms, begin: 0, curve: Curves.easeInOut),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget infoRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: lightDefault.copyWith(fontSize: 16, color: MyColor.bodyTextColor)),
        Text(value, style: boldDefault.copyWith(fontSize: 16, color: MyColor.colorWhite)),
      ],
    );
  }
}
