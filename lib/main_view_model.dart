import 'package:kakao_flutter_sdk/kakao_flutter_sdk.dart';
import 'package:letgologin/social_login.dart';

class MainViewModel {
  //로그인 여부/유저 데이터 보유
  final SocialLogin _socialLogin;
  bool isLogined = false;
  User? user;

  MainViewModel(
    this._socialLogin,
  ); //생성자에서 받은 값을 곧바로 필드에 넣기 위해서 사용한다. 우리는 카카오로그인을 이 자리에 받을 것임.

  Future login() async {
    isLogined = await _socialLogin.login();
    // print('$isLogined');
    if (isLogined) {
      user = await UserApi.instance.me();
      return true;
    } //로그인 되면 api에서 객체 중에서 내 정보를 가져옴.
    else {
      user = null;
      return false;
    }
  }

  Future logout() async {
    await _socialLogin.logout();
    isLogined = false;
  }
}
