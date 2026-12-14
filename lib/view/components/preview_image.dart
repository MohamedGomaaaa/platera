import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:viser_gold/core/utils/dimensions.dart';
import 'package:viser_gold/core/utils/my_color.dart';
import 'package:viser_gold/core/utils/my_strings.dart';
import 'package:viser_gold/core/utils/style.dart';
import 'package:viser_gold/data/model/authorization/authorization_response_model.dart';
import 'package:viser_gold/data/services/api_service.dart';
import 'package:viser_gold/view/components/gradient/gradient_widget.dart';
import 'package:viser_gold/view/components/snack_bar/show_custom_snackbar.dart';
import 'package:viser_gold/view/screens/annonateWidget.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
//

class PreviewImage extends StatefulWidget {
  String url;
  PreviewImage({super.key, required this.url});

  @override
  State<PreviewImage> createState() => _PreviewImageState();
}

class _PreviewImageState extends State<PreviewImage> {
  bool isSubmitLoading = false;

  @override
  void initState() {
    widget.url = Get.arguments;
    super.initState();
  }

  //download pdf
  TargetPlatform? platform;

  Future<String?> _findLocalPath() async {
    if (Platform.isAndroid) {
      final directory = await getExternalStorageDirectory();
      if (directory != null) {
        return directory.path;
      } else {
        return (await getExternalStorageDirectory())?.path ?? "";
      }
    } else if (Platform.isIOS) {
      return (await getApplicationDocumentsDirectory()).path;
    } else {
      return null;
    }
  }

  String _localPath = '';
  Future<void> _prepareSaveDir() async {
    _localPath = (await _findLocalPath())!;
    final savedDir = Directory(_localPath);
    bool hasExisted = await savedDir.exists();
    if (!hasExisted) {
      await savedDir.create();
    }
  }

  Future<void> downloadAttachment(
    String url,
  ) async {
    _prepareSaveDir();
    String extention = url.split('.')[1];
    isSubmitLoading = true;
    setState(() {});
    final headers = {
      'Authorization': "Bearer ${Get.find<ApiClient>().token}",
      'content-type': "application/pdf",
      "dev-token": "\$2y\$12\$mEVBW3QASB5HMBv8igls3ejh6zw2A0Xb480HWAmYq6BY9xEifyBjG",
    };

    final response = await http.get(Uri.parse(url), headers: headers);
    if (response.statusCode == 200) {
      final bytes = response.bodyBytes;

      await saveAndOpenFile(bytes, '${MyStrings.appName} ${DateTime.now()}.$extention');
    } else {
      try {
        AuthorizationResponseModel model = AuthorizationResponseModel.fromJson(jsonDecode(response.body));
        CustomSnackBar.error(errorList: model.message?.error ?? [MyStrings.somethingWentWrong]);
      } catch (e) {
        CustomSnackBar.error(errorList: [MyStrings.somethingWentWrong]);
      }
    }

    isSubmitLoading = false;
    setState(() {});
  }

  Future<void> saveAndOpenFile(List<int> bytes, String fileName) async {
    final path = '$_localPath/$fileName';
    final file = File(path);
    await file.writeAsBytes(bytes);
    await openPDF(path);
  }

  Future<void> openPDF(String path) async {
    final file = File(path);
    if (await file.exists()) {
      final result = await OpenFile.open(path);
      if (result.type == ResultType.done) {
      } else {
        CustomSnackBar.error(errorList: [MyStrings.fileNotFound]);
      }
    } else {
      CustomSnackBar.error(errorList: [MyStrings.fileNotFound]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnoNateWidget(
      child: Scaffold(
        backgroundColor: MyColor.backgroundColor,
        appBar: AppBar(
          backgroundColor: MyColor.backgroundColor,
          title: GradientText(
            text: "Image Preview",
            style: semiBoldDefault.copyWith(fontSize: 28),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios, color: MyColor.colorWhite),
            onPressed: () {
              Get.back();
            },
          ),
          actions: [
            InkWell(
              onTap: () {
                if (isSubmitLoading == false) {
                  downloadAttachment(widget.url);
                }
              },
              borderRadius: BorderRadius.circular(Dimensions.space20),
              splashColor: MyColor.primaryColor,
              highlightColor: MyColor.primaryColor,
              child: Container(
                padding: EdgeInsets.all(Dimensions.space12),
                decoration: BoxDecoration(shape: BoxShape.circle, color: MyColor.primaryColor),
                child: Icon(Icons.download, color: MyColor.colorWhite, size: 20),
              ),
            ),
            SizedBox(width: Dimensions.space10),
          ],
        ),
        body: Stack(
          children: [
            Opacity(
              opacity: isSubmitLoading ? 0.3 : 1,
              child: Container(
                padding: EdgeInsets.all(Dimensions.space10),
                child: InteractiveViewer(
                  child: CachedNetworkImage(
                    imageUrl: widget.url.toString(),
                    imageBuilder: (context, imageProvider) => Container(decoration: BoxDecoration(image: DecorationImage(image: imageProvider, fit: BoxFit.contain))),
                    placeholder: (context, url) => SizedBox(
                      child: ClipRRect(borderRadius: BorderRadius.circular(Dimensions.mediumRadius), child: Center(child: SpinKitFadingCube(color: MyColor.getPrimaryColor().withValues(alpha: 0.3), size: Dimensions.space20))),
                    ),
                    errorWidget: (context, url, error) => SizedBox(
                      child: ClipRRect(borderRadius: BorderRadius.circular(Dimensions.mediumRadius), child: Center(child: Icon(Icons.image, color: MyColor.colorGrey.withValues(alpha: 0.5)))),
                    ),
                  ),
                ),
              ),
            ),
            if (isSubmitLoading) ...[
              Container(
                height: context.height,
                width: context.width,
                color: MyColor.primaryColor.withValues(alpha: 0.1),
                child: const SpinKitFadingCircle(
                  color: MyColor.primaryColor,
                ),
              )
            ]
          ],
        ),
      ),
    );
  }
}
