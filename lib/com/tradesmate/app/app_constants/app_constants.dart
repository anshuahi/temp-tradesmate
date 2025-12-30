import 'package:flutter/material.dart';

import '../utils/utils.dart';

class AppConstants {
  static const appFontFamily = 'Avenir';
  static const String moEngageAppId = 'KEOV3LEQVEDCYW3DTP9H7LTT';
  static const String appDefaultLanguage = 'en';
  static const tabletDesignSize = Size(800, 1280);
  static const mobileDesignSize = Size(375, 667);
  static double feedImageHeight = isTabletDevice() ? 360 : 220;
  static double feedTabBarHeight = isTabletDevice() ? 52 : 50;
  static double feedExpandedHeight = isTabletDevice() ? 508 : 308;

  static const feedDefaultLanguage = 'ENGLISH';
  static const myLibraryPerPageCount = 200;

  static double consumptionExpandedHeight = isTabletDevice() ? 340 : 265;
  static double liveClassCarouselViewHeight = isTabletDevice() ? 366 : 235;
  static double cconsumptionPersistentHeaderHeight = isTabletDevice() ? 53 : 43;
  static double purchaseCardAspectRatio = isTabletDevice() ? 4.0 : 2.7;
  static double purchaseCardInnerAspectRatio = isTabletDevice() ? 1.5 : 1.53;

  /// Hero tags
  static const phoneInputHeroTag = 'phone_input';
  static const loginContinueBtnHeroTag = 'login_continue_btn';
  static const loginTitleHeroTag = 'login_title';

  static const loginTroubleWhatsAppNumber = '917703861353';
  static const privacyPolicyURL = "https://www.studyiq.com/privacy-policy";
  static String loaderDarkMode = 'assets/animations/loader_dark_mode.json';
  static String loaderLightMode = 'assets/animations/loader_light_mode.json';
  static String answerSubmittedLottie =
      'assets/animations/answer_submit_lottie.json';
  static String uploadLottie = 'assets/animations/uploading_animation.json';
  static String feedbackSubmitted =
      'assets/animations/feedback_submitted_lottie.json';
}
