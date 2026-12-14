import 'dart:io';
import 'package:flutter/material.dart';
import 'package:viser_gold/core/helper/string_format_helper.dart';
import 'package:viser_gold/core/utils/my_animation.dart';
import 'package:viser_gold/core/utils/my_color.dart';
import 'package:viser_gold/core/utils/my_strings.dart';
import 'package:viser_gold/data/controller/qr/qr_code_controller.dart';
import 'package:viser_gold/data/repo/qr/qr_repo.dart';
import 'package:viser_gold/data/services/api_service.dart';
import 'package:viser_gold/view/components/app-bar/custom_appbar.dart';
import 'package:viser_gold/view/components/snack_bar/show_custom_snackbar.dart';
import 'package:viser_gold/view/screens/annonateWidget.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

class QrCodeScannerScreen extends StatefulWidget {
  const QrCodeScannerScreen({super.key});

  @override
  State<QrCodeScannerScreen> createState() => _QrCodeScannerScreenState();
}

class _QrCodeScannerScreenState extends State<QrCodeScannerScreen> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  Barcode? result;
  QRViewController? qrController;

  bool isGlobalQrCode = false;
  String expectedType = "-1";
  String nextRouteName = "-1";

  @override
  void initState() {
    Get.put(ApiClient(sharedPreferences: Get.find()));
    Get.put(QrCodeRepo(apiClient: Get.find()));
    Get.put(QrCodeController(qrCodeRepo: Get.find()));

    isGlobalQrCode = Get.arguments != null ? false : true;
    if (!isGlobalQrCode) {
      expectedType = Get.arguments != null ? Get.arguments[0] : "-1";
      nextRouteName = Get.arguments != null ? Get.arguments[1] : "-1";
    }

    super.initState();
  }

  void _onQRViewCreated(QRViewController qrController) {
    setState(() {
      this.qrController = qrController;
    });
    qrController.scannedDataStream.listen((scanData) {
      result = scanData;
      String? myQrCode = result?.code != null && result!.code.toString().isNotEmpty ? result?.code.toString() : '';
      if (myQrCode != null && myQrCode.isNotEmpty) {
        manageQRData(myQrCode);
      }
    });
  }

  void manageQRData(String myQrCode) async {
    final controller = Get.find<QrCodeController>();

    qrController?.stopCamera();

    String requestStatus = await controller.submitQrData(
      scannedData: myQrCode,
      expectedType: expectedType,
      nextRouteName: nextRouteName,
    );

    if (requestStatus != "-1" && requestStatus != '' && requestStatus != 'null') {
      qrController?.stopCamera();
      Get.back(result: requestStatus);
    }
  }

  @override
  void reassemble() {
    if (Platform.isAndroid) {
      qrController?.pauseCamera();
    } else if (Platform.isIOS) {
      qrController?.resumeCamera();
    }
    super.reassemble();
  }

  @override
  void dispose() {
    qrController?.dispose();
    qrController?.stopCamera();
    super.dispose();
  }

  void _onPermissionSet(BuildContext context, QRViewController ctrl, bool p) {
    loggerX('${DateTime.now().toIso8601String()}_onPermissionSet $p');
    if (!p) {
      CustomSnackBar.error(errorList: [MyStrings.noPermissionFound.tr]);
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (qrController != null && mounted) {
      qrController!.pauseCamera();
      qrController!.resumeCamera();
    }

    return GetBuilder<QrCodeController>(
      builder: (viewController) => AnoNateWidget(
        child: Scaffold(
          backgroundColor: MyColor.backgroundColor,
          appBar: CustomAppBar(title: MyStrings.qrScan.tr, isShowBackBtn: true),
          body: Stack(
            children: [
              !viewController.isScannerLoading
                  ? Column(
                      children: [
                        Expanded(
                          child: QRView(
                            key: qrKey,
                            onQRViewCreated: _onQRViewCreated,
                            cameraFacing: CameraFacing.back,
                            overlay: QrScannerOverlayShape(
                              borderColor: MyColor.primaryColor,
                              borderRadius: 5,
                              borderLength: 30,
                              borderWidth: 10,
                              cutOutSize: (MediaQuery.of(context).size.width < 400 || MediaQuery.of(context).size.height < 400) ? 250.0 : 300.0,
                            ),
                            onPermissionSet: (ctrl, p) => _onPermissionSet(context, ctrl, p),
                          ),
                        ),
                      ],
                    )
                  : Align(
                      alignment: Alignment.center,
                      child: Lottie.asset(MyAnimation.time, height: 150),
                    )
            ],
          ),
        ),
      ),
    );
  }
}
