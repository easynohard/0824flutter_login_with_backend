import 'package:flutter/material.dart';
import 'package:kakao_flutter_sdk_common/kakao_flutter_sdk_common.dart';
import 'package:letgologin/loginPage.dart';
import 'package:letgologin/splashPage.dart';

void main() {
  runApp(const MyApp());
}

Future<void> _initApp() async {
  KakaoSdk.init(
    // 카카오 sdk에 키를 등록해 sdk가 내부적으로 인증요청을 만들 수 있게 한다.
    nativeAppKey: 'a6d4e92db9160c47b5a9b8b56bb57ea6',
  );
}

//extends는 상속인데 클래스의 모든 내용을 재정의할 필요가 없고 implements는 크래스의 모든 내용을 재정의해야 한다.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // title: 'Flutter Demo',
      // theme: ThemeData(
      //   colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      // ),
      home: FutureBuilder(
        future: _initApp(),
        builder:
            (
              context,
              snapshot /* future의 현재 상태와 결과, 에러 정보가 포함. asyncsnapshot는 future의 결과와 에러 정보를 저장하고 snapshot의 모든 상태를 포함. */,
            ) {
              return showSplash(snapshot);
            },
      ),
    );
  }

  Widget showSplash(AsyncSnapshot<void> snapshot) {
    if (snapshot.hasError) {
      return const Text('error!!!!');
    } else if (snapshot.connectionState != ConnectionState.done) {
      return const splashPage();
    } else {
      return const LoginPage();
    }
  }
}
