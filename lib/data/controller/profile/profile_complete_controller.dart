import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:viser_gold/core/route/route.dart';
import 'package:viser_gold/core/utils/my_strings.dart';
import 'package:viser_gold/data/model/authorization/authorization_response_model.dart';
import 'package:viser_gold/data/model/country_model/country_model.dart';
import 'package:viser_gold/data/model/global/response_model/response_model.dart';
import 'package:viser_gold/data/model/profile/profile_response_model.dart';
import 'package:viser_gold/data/model/profile_complete/profile_complete_post_model.dart';
import 'package:viser_gold/data/repo/account/profile_repo.dart';
import 'package:viser_gold/view/components/snack_bar/show_custom_snackbar.dart';
import 'package:get/get.dart';

class ProfileCompleteController extends GetxController {
  ProfileRepo profileRepo;

  ProfileResponseModel model = ProfileResponseModel();

  ProfileCompleteController({required this.profileRepo});

  List<Countries> countries = [];
  Countries selectedCountry = Countries(country: MyStrings.selectACountry.tr, countryCode: "-1", dialCode: "-1");

  Future<void> loadCountries() async {
    isLoading = true;
    update();
    try {
      ResponseModel responseModel = await profileRepo.getCountryList();
      if (responseModel.statusCode == 200) {
        CountryResponseModel model = CountryResponseModel.fromJson(jsonDecode(responseModel.responseJson));
        if (model.status?.toLowerCase() == MyStrings.success) {
          countries = model.data?.countries ?? [];
        } else {
          CustomSnackBar.error(errorList: model.message?.error ?? [MyStrings.somethingWentWrong]);
        }
      } else {
        CustomSnackBar.error(errorList: [responseModel.message]);
      }
    } catch (e) {
      CustomSnackBar.error(errorList: [MyStrings.somethingWentWrong]);
    } finally {
      isLoading = false;
      update();
    }
  }

  void onCountrySelected(Countries country) {
    if (country.dialCode != "-1") {
      selectedCountry = country;
      update();
    }
  }

  bool isLoading = false;
  TextEditingController userNameController = TextEditingController();
  TextEditingController phoneNoController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController stateController = TextEditingController();
  TextEditingController zipCodeController = TextEditingController();
  TextEditingController cityController = TextEditingController();

  FocusNode userNameFocusNode = FocusNode();
  FocusNode addressFocusNode = FocusNode();
  FocusNode stateFocusNode = FocusNode();
  FocusNode zipCodeFocusNode = FocusNode();
  FocusNode cityFocusNode = FocusNode();

  bool submitLoading = false;
  updateProfile() async {
    String username = userNameController.text;
    String phoneNo = phoneNoController.text;
    String address = addressController.text.toString();
    String city = cityController.text.toString();
    String zip = zipCodeController.text.toString();
    String state = stateController.text.toString();

    submitLoading = true;
    update();

    ProfileCompletePostModel model = ProfileCompletePostModel(
      image: null,
      username: username,
      countryName: selectedCountry.country ?? "",
      countryCode: selectedCountry.countryCode ?? "",
      mobileNumber: phoneNo,
      mobileCode: selectedCountry.dialCode ?? "",
      address: address,
      state: state,
      zip: zip,
      city: city,
    );

    try {
      ResponseModel responseModel = await profileRepo.completeProfile(model);
      if (responseModel.statusCode == 200) {
        AuthorizationResponseModel model = AuthorizationResponseModel.fromJson(jsonDecode(responseModel.responseJson));
        if (model.status?.toLowerCase() == "success") {
          RouteHelper.checkUserStatusAndGoToNextStep(model.data?.user);
        } else {
          CustomSnackBar.error(errorList: model.message?.error ?? [MyStrings.somethingWentWrong]);
        }
      } else {
        CustomSnackBar.error(errorList: [responseModel.message]);
      }
    } catch (e) {
      CustomSnackBar.error(errorList: [MyStrings.somethingWentWrong]);
    } finally {
      submitLoading = false;
      update();
    }
  }
}
