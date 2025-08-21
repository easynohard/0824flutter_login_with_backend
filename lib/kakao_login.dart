import 'package:kakao_flutter_sdk/kakao_flutter_sdk.dart';
import 'package:letgologin/social_login.dart';

class KakaoLogin implements SocialLogin {
  @override
  Future<bool> login() async {
    try {
      bool isInstalled = await isKakaoTalkInstalled();
      if (isInstalled) {
        try {
          await UserApi.instance.loginWithKakaoTalk();
          // print('logined~1');

          return true;
        } catch (e) {
          // print('notlogined2');
          return false;
        }
      } else {
        //not installed
        try {
          await UserApi.instance.loginWithKakaoAccount();
          // print('logined~3');
          return true;
        } catch (e) {
          // print("$e");
          // print('notlogined4');
          return false;
        }
      }
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> logout() async {
    try {
      await UserApi.instance.logout();
      return true;
    } catch (error) {
      return false;
    }
  }
}
