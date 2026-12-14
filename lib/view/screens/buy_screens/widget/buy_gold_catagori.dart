import 'package:flutter/material.dart';
import 'package:viser_gold/core/helper/string_format_helper.dart';
import 'package:viser_gold/core/utils/dimensions.dart';
import 'package:viser_gold/core/utils/my_color.dart';
import 'package:viser_gold/core/utils/my_strings.dart';
import 'package:viser_gold/core/utils/style.dart';
import 'package:viser_gold/data/controller/buy/buy_gold_controller.dart';
import 'package:viser_gold/data/model/buy/gold_catagori_model.dart';
import 'package:viser_gold/view/components/dropdown/generic_drop_down.dart';
import 'package:get/get.dart';

class BuyGoldCategory extends StatelessWidget {
  const BuyGoldCategory({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 130,
      left: 15,
      right: 15,
      child: GetBuilder<BuyGoldController>(builder: (controller) {
        return Container(
          width: MediaQuery.of(context).size.width,
          padding: EdgeInsets.symmetric(horizontal: Dimensions.space20, vertical: Dimensions.space15),
          decoration: BoxDecoration(color: MyColor.cardBgColor, borderRadius: BorderRadius.circular(20), border: Border.all(color: MyColor.borderColor, width: 1)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GenericDropdown<GoldCategory>(
                title: "",
                isShowTitle: false,
                list: controller.goldCategories,
                displayItem: (value) => value.name ?? "",
                selectedValue: controller.selectedGoldCategory,
                onChanged: (value) {
                  if (value != null) {
                    controller.selectGoldCategory(value);
                  }
                },
              ),
              SizedBox(height: Dimensions.space10),
              Text("${controller.currencySym}${AppConverter.formatNumber(controller.selectedGoldCategory.price ?? "0.00")} ${controller.currency}/${MyStrings.g.tr}", style: boldDefault.copyWith(fontSize: 28, color: MyColor.colorWhite)),
              Text(MyStrings.marketToday.tr, style: lightDefault.copyWith(fontSize: 16, color: MyColor.bodyTextColor)),
            ],
          ),
        );
      }),
    );
  }
}
