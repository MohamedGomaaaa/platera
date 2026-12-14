import 'package:flutter/material.dart';
import 'package:viser_gold/core/utils/dimensions.dart';
import 'package:viser_gold/data/model/global/formdata/global_keyc_formData.dart';
import 'package:viser_gold/view/components/dropdown/custom_drop_down_button_with_text_field.dart';
import 'package:viser_gold/view/components/text/label_text.dart';

class KycSelectSection extends StatelessWidget {
  GlobalFormModel model;
  Function onChanged;
  KycSelectSection({
    super.key,
    required this.model,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelText(
          text: model.name ?? '',
          isRequired: model.isRequired == 'optional' ? false : true,
          instruction: model.instruction ?? '',
        ),
        const SizedBox(height: Dimensions.space5),
        CustomDropDownWithTextField(
          borderWidth: .5,
          list: model.options ?? [],
          onChanged: (value) => onChanged(value),
          selectedValue: model.selectedValue,
        ),
        const SizedBox(height: Dimensions.space10)
      ],
    );
  }
}
