import 'package:flutter/material.dart';
import 'package:viser_gold/core/helper/string_format_helper.dart';
import 'package:viser_gold/core/utils/dimensions.dart';
import 'package:viser_gold/core/utils/my_color.dart';
import 'package:viser_gold/core/utils/my_strings.dart';
import 'package:viser_gold/core/utils/style.dart';
import 'package:viser_gold/data/controller/sell/sell_gold_controller.dart';
import 'package:viser_gold/data/model/gift/gift_gold_response_model.dart';
import 'package:viser_gold/view/components/dropdown/generic_drop_down.dart';
import 'package:get/get.dart';

class SellGoldCategory extends StatelessWidget {
  const SellGoldCategory({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 150,
      left: 15,
      right: 15,
      child: GetBuilder<SellGoldController>(builder: (controller) {
        return Container(
            width: MediaQuery.of(context).size.width,
            padding: EdgeInsets.symmetric(horizontal: Dimensions.space20, vertical: Dimensions.space15),
            decoration: BoxDecoration(color: MyColor.cardBgColor, borderRadius: BorderRadius.circular(20), border: Border.all(color: MyColor.borderColor, width: 1)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IgnorePointer(
                  ignoring: controller.currentPage == 1,
                  child: GenericDropdown<UserGoldCategory>(
                    isShowArrow: controller.currentPage == 0,
                    title: "",
                    isShowTitle: false,
                    list: controller.goldCategories,
                    displayItem: (value) => value.category?.name ?? "",
                    selectedValue: controller.selectedGoldCategory,
                    onChanged: (value) {
                      if (controller.currentPage == 1) {
                        //
                      } else if (value != null) {
                        controller.selectGoldCategory(value);
                      }
                    },
                  ),
                ),
                SizedBox(height: Dimensions.space10),
                Text("${controller.currencySym}${AppConverter.formatNumber(controller.selectedGoldCategory.category?.price ?? "0")}/${MyStrings.g}", style: boldDefault.copyWith(fontSize: 28, color: MyColor.colorWhite)),
                // Text(MyStrings.marketToday.tr, style: lightDefault.copyWith(fontSize: 16, color: MyColor.bodyTextColor)),
              ],
            ));
      }),
    );
  }
}
