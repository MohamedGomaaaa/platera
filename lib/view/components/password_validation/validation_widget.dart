import 'package:flutter/material.dart';
import 'package:viser_gold/core/utils/dimensions.dart';
import 'package:viser_gold/data/model/model/error_model.dart';
import 'package:get/get.dart';
import 'validation_chip_widget.dart';

class ValidationWidget extends StatelessWidget {
  final List<ErrorModel> list;
  final bool fromReset;

  const ValidationWidget({super.key, required this.list, this.fromReset = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: Dimensions.space8),
        Wrap(
          children: list.map((item) => ChipWidget(name: item.text.tr, hasError: item.hasError)).toList(),
        ),
        fromReset ? const SizedBox(height: Dimensions.space12) : const SizedBox()
      ],
    );
  }
}
