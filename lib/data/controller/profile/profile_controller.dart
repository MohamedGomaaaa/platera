import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:viser_gold/core/helper/shared_preference_helper.dart';
import 'package:viser_gold/core/helper/string_format_helper.dart';
import 'package:viser_gold/core/utils/my_strings.dart';
import 'package:viser_gold/core/utils/url_container.dart';
import 'package:viser_gold/data/model/global/response_model/response_model.dart';
import 'package:viser_gold/data/model/profile/profile_post_model.dart';
import 'package:viser_gold/data/model/profile/profile_response_model.dart';
import 'package:viser_gold/data/model/global/user/user_response_model.dart';
import 'package:viser_gold/data/repo/account/profile_repo.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  ProfileRepo profileRepo;
  ProfileResponseModel model = ProfileResponseModel();

  ProfileController({required this.profileRepo});

  String imageUrl = '';
  GlobalUser user = GlobalUser();

  bool isLoading = false;
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController mobileNoController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController stateController = TextEditingController();
  TextEditingController zipCodeController = TextEditingController();
  TextEditingController cityController = TextEditingController();

  FocusNode firstNameFocusNode = FocusNode();
  FocusNode lastNameFocusNode = FocusNode();
  FocusNode emailFocusNode = FocusNode();
  FocusNode mobileNoFocusNode = FocusNode();
  FocusNode addressFocusNode = FocusNode();
  FocusNode stateFocusNode = FocusNode();
  FocusNode zipCodeFocusNode = FocusNode();
  FocusNode cityFocusNode = FocusNode();
  FocusNode countryFocusNode = FocusNode();

  File? imageFile;

  loadProfileInfo() async {
    isLoading = true;
    update();
    ResponseModel response = await profileRepo.loadProfileInfo();
    if (response.statusCode == 200) {
      ProfileResponseModel model = ProfileResponseModel.fromJson(jsonDecode(response.responseJson));
      if (model.status?.toLowerCase() == MyStrings.success.toLowerCase()) {
        loadData(model);
      } else {
        isLoading = false;
        update();
      }
    } else {
      isLoading = false;
      update();
    }
  }

  bool isSubmitLoading = false;
  updateProfile() async {
    isSubmitLoading = true;
    update();

    try {
      bool b = await profileRepo.updateProfile(getProfilePostModel(), true, image: imageFile);
      if (b) {
        await loadProfileInfo();
      }
    } catch (e) {
      printX(e);
    } finally {
      isSubmitLoading = false;
      update();
    }
  }

  ProfilePostModel getProfilePostModel() {
    return ProfilePostModel(
      firstname: firstNameController.text,
      lastName: lastNameController.text,
      address: addressController.text,
      state: stateController.text,
      zip: zipCodeController.text,
      city: cityController.text,
    );
  }

  bool user2faIsOne = false;
  void loadData(ProfileResponseModel? model) {
    user = model?.data?.user ?? GlobalUser();
    firstNameController.text = model?.data?.user?.firstname ?? '';
    profileRepo.apiClient.sharedPreferences.setString(SharedPreferenceHelper.userNameKey, '${model?.data?.user?.username}');
    lastNameController.text = model?.data?.user?.lastname ?? '';
    emailController.text = model?.data?.user?.email ?? '';
    mobileNoController.text = model?.data?.user?.mobile ?? '';
    addressController.text = model?.data?.user?.address ?? '';
    stateController.text = model?.data?.user?.state ?? '';
    zipCodeController.text = model?.data?.user?.zip ?? '';
    cityController.text = model?.data?.user?.city ?? '';
    imageUrl = model?.data?.user?.image == null ? '' : '${model?.data?.user?.image}';
    user2faIsOne = model?.data?.user?.ts == '1' ? true : false;

    if (imageUrl.isNotEmpty && imageUrl != 'null') {
      imageUrl = '${UrlContainer.domainUrl}/assets/images/user/profile/$imageUrl';
    }

    isLoading = false;
    update();
  }

  void uploadImage() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(allowMultiple: false, type: FileType.image);
    if (result != null) {
      imageFile = File(result.files.single.path!);
      update();
    }
  }

  void clearImage() {
    imageFile = null;
    update();
  }

  bool isVerifiedUser() {
    if (user.ev == '0') {
      return false;
    } else if (user.profileComplete == '0') {
      return false;
    } else if (user.sv == '0') {
      return false;
    }
    return true;
  }

  //
  bool isVerified({bool isEmail = false, bool isMobile = false, bool isTwoFactor = false, bool isKYC = false}) {
    if (user.id == null) {
      return false;
    }
    if (isEmail) {
      return user.ev == '1' ? true : false;
    }
    if (isMobile) {
      return user.sv == '1' ? true : false;
    }
    if (isKYC) {
      return user.kv == '1' ? true : false;
    }
    if (isTwoFactor) {
      return user.ts == '1' ? true : false;
    }

    return false;
  }
}
