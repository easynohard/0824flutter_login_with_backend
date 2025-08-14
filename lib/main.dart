import 'package:flutter/material.dart';
import 'package:kakao_flutter_sdk_common/kakao_flutter_sdk_common.dart';
import 'package:letgologin/loginPage.dart';
import 'package:letgologin/splashPage.dart';

void main() {
  KakaoSdk.init(
    // 카카오 sdk에 키를 등록해 sdk가 내부적으로 인증요청을 만들 수 있게 한다.
    nativeAppKey: 'a6d4e92db9160c47b5a9b8b56bb57ea6',
  );
  runApp(const MyApp());
}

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
        future: Future.delayed(
          const Duration(seconds: 3),
          () => 'intro completed.',
        ),
        builder:
            (
              context,
              snapshot /* future의 현재 상태와 결과, 에러 정보가 포함. asyncsnapshot는 future의 결과와 에러 정보를 저장하고 snapshot의 모든 상태를 포함. */,
            ) {
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 1000),
                child: _splashLoadingWidget(snapshot),
              );
            },
      ),
    );
  }
}

Widget _splashLoadingWidget(AsyncSnapshot<Object?> snapshot) {
  if (snapshot.hasError) {
    return const Text('error!!!!');
  } else if (snapshot.hasData) {
    return const LoginPage();
  } else {
    return const splashPage();
  }
}
