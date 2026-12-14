import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:viser_gold/core/helper/string_format_helper.dart';

class GlobalKYCForm {
  GlobalKYCForm({List<GlobalFormModel>? list}) {
    _list = list;
  }

  List<GlobalFormModel>? _list = [];
  List<GlobalFormModel>? get list => _list;

  GlobalKYCForm.fromJson(dynamic json) {
    try {
      var map = Map.from(json).map((key, value) => MapEntry(key, value));
      List<GlobalFormModel>? list = map.entries
          .map(
            (e) => GlobalFormModel(
              name: e.value['name'],
              label: e.value['label'],
              isRequired: e.value['is_required'].toString(),
              instruction: e.value['instruction'],
              extensions: e.value['extensions'],
              options: (e.value['options'] as List).map((e) => e as String).toList(),
              type: e.value['type'].toString(),
              selectedValue: '',
              cbSelected: [],
              imageFile: null,
              textEditingController: TextEditingController(),
            ),
          )
          .toList();

      if (list.isNotEmpty) {
        list.removeWhere((element) => element.toString().isEmpty);
        _list?.addAll(list);
      }
      _list;
    } catch (e) {
      if (kDebugMode) {
        printX(e.toString());
      }
    }
  }
}

class GlobalFormModel {
  String? name;
  String? label;
  String? isRequired;
  String? extensions;
  String? instruction;
  List<String>? options;
  String? type;
  dynamic selectedValue;
  TextEditingController? textEditingController;
  File? imageFile;
  List<String>? cbSelected;

  GlobalFormModel({
    this.name,
    this.label,
    this.isRequired,
    this.instruction,
    this.extensions,
    this.options,
    this.type,
    this.selectedValue,
    this.cbSelected,
    this.imageFile,
    this.textEditingController,
  });
}
