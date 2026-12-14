import 'dart:convert';

import 'package:viser_gold/core/utils/my_strings.dart';
import 'package:viser_gold/data/model/global/response_model/response_model.dart';
import 'package:viser_gold/data/model/notification/notification_response_model.dart';
import 'package:viser_gold/view/components/snack_bar/show_custom_snackbar.dart';
import 'package:get/get.dart';

import '../../../core/helper/shared_preference_helper.dart';
import '../../model/authorization/authorization_response_model.dart' as auth_model;
import '../../repo/notification_repo/notification_repo.dart';

class NotificationsController extends GetxController {
  NotificationRepo repo;
  bool isLoading = true;

  NotificationsController({required this.repo});

  String? nextPageUrl;
  String? imageUrl;

  List<Data> notificationList = [];

  int page = 0;

  void clearActiveNotificationInfo() {
    repo.apiClient.sharedPreferences.setBool(SharedPreferenceHelper.hasNewNotificationKey, false);
  }

  Future<void> initData() async {
    page = page + 1;

    if (page == 1) {
      notificationList.clear();
      isLoading = true;
      update();
    }

    ResponseModel response = await repo.loadAllNotification(page);
    if (response.statusCode == 200) {
      NotificationResponseModel model = NotificationResponseModel.fromJson(jsonDecode(response.responseJson));

      nextPageUrl = model.data?.notifications?.nextPageUrl;
      if (model.status?.toLowerCase() == MyStrings.success.toLowerCase()) {
        List<Data>? tempList = model.data?.notifications?.data;
        if (tempList != null && tempList.isNotEmpty) {
          notificationList.addAll(tempList);
        }
      } else {
        CustomSnackBar.error(errorList: model.message?.error ?? [MyStrings.somethingWentWrong]);
      }
    } else {
      CustomSnackBar.error(errorList: [response.message]);
    }

    if (page == 1) {
      isLoading = false;
    }
    update();
  }

  bool hasNext() {
    return nextPageUrl != null && nextPageUrl!.isNotEmpty && nextPageUrl!.toLowerCase() != 'null' ? true : false;
  }

  Future<bool> markAsReadAndGotoThePage(int index) async {
    int? id = notificationList[index].id;
    ResponseModel response = await repo.readNotification(id ?? 0);
    if (response.statusCode == 200) {
      auth_model.AuthorizationResponseModel model = auth_model.AuthorizationResponseModel.fromJson(jsonDecode(response.responseJson));
      if (model.status!.toLowerCase() == MyStrings.success.toLowerCase()) {
        //checkAndRedirect(remark, clickValue);
      } else {
        CustomSnackBar.error(errorList: model.message?.error ?? [MyStrings.somethingWentWrong]);
      }
    } else {
      CustomSnackBar.error(errorList: [response.message]);
    }

    return true;
  }

  checkAndRedirect(String remark, String? tradeId) async {}
}
