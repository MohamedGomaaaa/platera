import 'package:flutter/material.dart';
import 'package:viser_gold/core/helper/string_format_helper.dart';
import 'package:viser_gold/core/utils/dimensions.dart';
import 'package:viser_gold/core/utils/my_color.dart';
import 'package:viser_gold/core/utils/my_strings.dart';
import 'package:viser_gold/core/utils/style.dart';
import 'package:viser_gold/data/controller/gift/gift_controller.dart';
import 'package:viser_gold/data/model/gift/gift_gold_response_model.dart';
import 'package:viser_gold/view/components/dropdown/generic_drop_down.dart';
import 'package:get/get.dart';

class GiftGoldCategory extends StatelessWidget {
  const GiftGoldCategory({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 110,
      left: 15,
      right: 15,
      child: GetBuilder<GiftController>(builder: (controller) {
        return Container(
          width: MediaQuery.of(context).size.width,
          padding: EdgeInsets.all(Dimensions.space12),
          decoration: BoxDecoration(color: MyColor.cardBgColor, borderRadius: BorderRadius.circular(20), border: Border.all(color: MyColor.borderColor, width: 1)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GenericDropdown<UserGoldCategory>(
                title: "",
                isShowTitle: false,
                list: controller.goldCategories,
                displayItem: (value) => value.category?.name ?? "",
                selectedValue: controller.selectedGoldCategory,
                onChanged: (value) {
                  if (value != null) {
                    controller.updateSelectedGoldCategory(value);
                  }
                },
              ),
              SizedBox(height: Dimensions.space10),
              Text.rich(TextSpan(children: [
                TextSpan(text: AppConverter.formatNumber(controller.selectedGoldCategory?.quantity ?? "0", precision: 4), style: boldDefault.copyWith(fontSize: 28, color: MyColor.colorWhite)),
                TextSpan(text: " ${MyStrings.gramGold.tr}", style: regularDefault.copyWith(fontSize: 16, color: MyColor.colorWhite)),
              ])),
              Text(
                "${controller.currencySym}${AppConverter.mul(controller.selectedGoldCategory?.category?.price ?? "0", controller.selectedGoldCategory?.quantity ?? "0")} ${controller.currency}",
                style: semiBoldDefault.copyWith(fontSize: 18, color: MyColor.bodyTextColor),
              ),
            ],
          ),
        );
      }),
    );
  }
}
