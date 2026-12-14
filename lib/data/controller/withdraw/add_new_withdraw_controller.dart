import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:viser_gold/core/helper/string_format_helper.dart';
import 'package:viser_gold/data/model/global/user/user_response_model.dart';
import 'package:viser_gold/data/model/withdraw/withdraw_request_response_model.dart';
import 'package:viser_gold/view/components/snack_bar/show_custom_snackbar.dart';
import 'package:get/get.dart';
import '../../../core/route/route.dart';
import '../../../core/utils/my_strings.dart';
import '../../model/global/response_model/response_model.dart';
import '../../model/withdraw/withdraw_method_response_model.dart';
import '../../repo/withdraw/withdraw_repo.dart';

class AddNewWithdrawController extends GetxController {
  WithdrawRepo repo;
  AddNewWithdrawController({required this.repo});

  bool isLoading = true;
  String currency = '';
  String currencySym = '';

  List<WithdrawMethod> withdrawMethodList = [];
  TextEditingController amountController = TextEditingController();
  WithdrawMethod? withdrawMethod = WithdrawMethod();

  String withdrawLimit = '';
  String charge = '';
  String payableText = '';
  String conversionRate = '';
  String inLocal = '';

  List<String> authorizationList = [];
  String? selectedAuthorizationMode;

  GlobalUser? user;

  void changeAuthorizationMode(String? value) {
    if (value != null) {
      selectedAuthorizationMode = value;
      update();
    }
  }

  double rate = 1;
  double mainAmount = 0;
  setWithdrawMethod(WithdrawMethod? method) {
    withdrawMethod = method;
    withdrawLimit = '${MyStrings.depositLimit.tr}: ${AppConverter.formatNumber(method?.minLimit ?? '-1')} - ${AppConverter.formatNumber(method?.maxLimit?.toString() ?? '-1')} ${method?.currency}';
    charge = '${MyStrings.charge.tr}: ${AppConverter.formatNumber(method?.fixedCharge?.toString() ?? '0')} + ${AppConverter.formatNumber(method?.percentCharge?.toString() ?? '0')} %';
    update();

    String amt = amountController.text.toString();
    mainAmount = amt.isEmpty ? 0 : double.tryParse(amt) ?? 0;

    withdrawLimit = '${AppConverter.formatNumber(method?.minLimit?.toString() ?? '-1')} - ${AppConverter.formatNumber(method?.maxLimit?.toString() ?? '-1')} $currency';
    changeInfoWidgetValue(mainAmount);
    update();
  }

  void changeInfoWidgetValue(double amount) {
    mainAmount = amount;
    double percent = double.tryParse(withdrawMethod?.percentCharge ?? '0') ?? 0;
    double percentCharge = (amount * percent) / 100;
    double temCharge = double.tryParse(withdrawMethod?.fixedCharge ?? '0') ?? 0;
    double totalCharge = percentCharge + temCharge;
    double payable = amount - totalCharge;
    payableText = '$payable $currency';
    charge = '${AppConverter.formatNumber('$totalCharge')} $currency';

    rate = double.tryParse(withdrawMethod?.rate ?? '0') ?? 0;
    conversionRate = '1 $currency = $rate ${withdrawMethod?.currency ?? ''}';
    inLocal = AppConverter.formatNumber('${payable * rate}');

    update();

    return;
  }

  Future<void> loadDepositMethod() async {
    currency = repo.apiClient.getCurrencyOrUsername();
    currencySym = repo.apiClient.getCurrencyOrUsername(isSymbol: true);
    clearPreviousValue();
    user = null;
    // WithdrawMethod method1 = WithdrawMethod(id: -1, name: MyStrings.selectOne, currency: "", minLimit: "0", maxLimit: "0", percentCharge: "", fixedCharge: "", rate: "");
    // withdrawMethodList.insert(0, method1);
    //setWithdrawMethod(withdrawMethodList[0]);

    isLoading = true;
    update();

    ResponseModel responseModel = await repo.getAllWithdrawMethod();

    if (responseModel.statusCode == 200) {
      WithdrawMethodResponseModel model = WithdrawMethodResponseModel.fromJson(jsonDecode(responseModel.responseJson));

      if (model.status == 'success') {
        List<WithdrawMethod>? tempMethodList = model.data?.withdrawMethod;
        if (tempMethodList != null && tempMethodList.isNotEmpty) {
          withdrawMethodList.addAll(tempMethodList);
        }
        user = model.data?.user;
      } else {
        CustomSnackBar.error(
          errorList: model.message?.error ?? [MyStrings.somethingWentWrong],
        );
      }
    } else {
      CustomSnackBar.error(errorList: [responseModel.message]);
    }
    isLoading = false;
    update();
  }

  bool submitLoading = false;
  Future<void> submitWithdrawRequest() async {
    String amount = amountController.text;
    String id = withdrawMethod?.id.toString() ?? '-1';

    if (amount.isEmpty) {
      CustomSnackBar.error(errorList: ['${MyStrings.please.tr} ${MyStrings.enterAmount.toLowerCase()}']);
      return;
    }

    if (id == '-1') {
      CustomSnackBar.error(errorList: ['${MyStrings.please.tr} ${MyStrings.selectPaymentMethod.toLowerCase()}']);
      return;
    }

    if (authorizationList.length > 1 && selectedAuthorizationMode?.toLowerCase() == MyStrings.selectOne) {
      CustomSnackBar.error(errorList: [MyStrings.selectAuthModeMsg.tr]);
      return;
    }

    double amount1 = 0;
    double maxAmount = 0;

    try {
      amount1 = double.parse(amount);
      maxAmount = double.parse(withdrawMethod?.maxLimit ?? '0');
    } catch (e) {
      return;
    }

    if (maxAmount == 0 || amount1 == 0) {
      List<String> errorList = [MyStrings.invalidAmount.tr];
      CustomSnackBar.error(errorList: errorList);
      return;
    }

    submitLoading = true;
    update();

    ResponseModel response = await repo.addWithdrawRequest(withdrawMethod?.id ?? -1, amount1, selectedAuthorizationMode);

    if (response.statusCode == 200) {
      WithdrawRequestResponseModel model = WithdrawRequestResponseModel.fromJson(jsonDecode(response.responseJson));
      if (model.status == MyStrings.success) {
        Get.offAndToNamed(RouteHelper.confirmWithdrawScreen, arguments: [model, withdrawMethod?.name]);
      } else {
        CustomSnackBar.error(errorList: model.message?.error ?? [MyStrings.requestFail]);
      }
    } else {
      CustomSnackBar.error(errorList: [response.message]);
    }

    submitLoading = false;
    update();
  }

  bool isShowRate() {
    if (rate > 1 && currency.toLowerCase() != withdrawMethod?.currency?.toLowerCase()) {
      return true;
    } else {
      return false;
    }
  }

  void clearPreviousValue() {
    withdrawMethodList.clear();
    amountController.text = '';
    rate = 1;
    submitLoading = false;
    withdrawMethod = WithdrawMethod();
  }
}
