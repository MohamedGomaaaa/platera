import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:viser_gold/core/helper/string_format_helper.dart';
import 'package:get/get.dart';
import 'package:viser_gold/core/utils/my_strings.dart';
import 'package:viser_gold/data/model/global/response_model/response_model.dart';
import 'package:viser_gold/data/model/transctions/transaction_response_model.dart';
import 'package:viser_gold/view/components/snack_bar/show_custom_snackbar.dart';

import '../../../core/utils/my_color.dart';
import '../../repo/transaction/transaction_repo.dart';

class TransactionsController extends GetxController {
  TransactionRepo transactionRepo;
  TransactionsController({required this.transactionRepo});

  bool isLoading = true;
  final formKey = GlobalKey<FormState>();

  List<String> transactionTypeList = ["All", "Plus", "Minus"];
  List<Remarks> remarksList = [
    (Remarks(remark: "All")),
  ];

  List<TransactionData> transactionList = [];

  String? nextPageUrl;
  String trxSearchText = '';
  String currency = '';
  String currencySym = '';

  int page = 0;
  int index = 0;

  TextEditingController trxController = TextEditingController();

  Remarks? selectedRemark;
  String selectedTrxType = "All";

  void initData() async {
    page = 0;
    selectedRemark;
    selectedTrxType = "All";
    trxController.text = '';
    trxSearchText = '';
    transactionList.clear();
    isLoading = true;
    update();

    await loadTransaction();
    isLoading = false;
    update();
  }

  Future<void> loadTransaction() async {
    try {
      page = page + 1;

      if (page == 1) {
        currency = transactionRepo.apiClient.getCurrencyOrUsername();
        currencySym = transactionRepo.apiClient.getCurrencyOrUsername(isSymbol: true);
        remarksList = [];
        transactionList.clear();
      }

      ResponseModel responseModel = await transactionRepo.getTransactionList(page, type: selectedTrxType.toLowerCase(), remark: selectedRemark?.remark?.toLowerCase() ?? "", searchText: trxSearchText);

      if (responseModel.statusCode == 200) {
        TransactionResponseModel model = TransactionResponseModel.fromJson(jsonDecode(responseModel.responseJson));

        nextPageUrl = model.data?.transactions?.nextPageUrl;

        if (model.status.toString().toLowerCase() == MyStrings.success.toLowerCase()) {
          List<TransactionData>? tempDataList = model.data?.transactions?.data;
          if (page == 1) {
            remarksList.addAll(model.data?.remarks ?? []);
            remarksList.insert(0, Remarks(remark: "All"));
            selectedRemark = remarksList.first;
          }

          if (tempDataList != null && tempDataList.isNotEmpty) {
            transactionList.addAll(tempDataList);
          }
        } else {
          CustomSnackBar.error(errorList: model.message?.error ?? [MyStrings.somethingWentWrong]);
        }
      } else {
        CustomSnackBar.error(errorList: [responseModel.message]);
      }
    } catch (e) {
      printX(e);
    } finally {
      isLoading = false;
      update();
    }
  }

  void changeSelectedRemark(Remarks remarks) {
    selectedRemark = remarks;
    update();
  }

  void changeSelectedTrxType(String trxType) {
    selectedTrxType = trxType;
    update();
  }

  bool filterLoading = false;

  Future<void> filterData() async {
    trxSearchText = trxController.text;
    page = 0;
    filterLoading = true;
    update();
    transactionList.clear();

    await loadTransaction();

    filterLoading = false;
    update();
  }

  bool hasNext() {
    return nextPageUrl != null && nextPageUrl!.isNotEmpty && nextPageUrl != 'null' ? true : false;
  }

  bool isSearch = false;
  void changeSearchIcon() {
    isSearch = !isSearch;
    update();
    if (!isSearch) {
      initData();
    }
  }

  Color changeTextColor(String trxType) {
    return trxType == "+" ? MyColor.colorGreen : MyColor.colorRed;
  }

  int expandIndex = -1;
  void changeExpandIndex(int index) {
    expandIndex = expandIndex == index ? -1 : index;
    update();
  }
}
