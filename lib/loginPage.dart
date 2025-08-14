import 'package:flutter/material.dart';
import 'package:letgologin/kakao_login.dart';
import 'package:letgologin/main_view_model.dart';
import 'package:letgologin/profileFormPage.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final viewModel = MainViewModel(KakaoLogin());
  bool _loading = false;

  Future<void> _handleLogin() async {
    //로그인 버튼을 누르면 발동.
    setState(() => _loading = true); //로딩 시작하고 버튼 비활성화
    final ok = await viewModel.login(); // 당신의 MainViewModel.login()
    setState(() => _loading = false); //로딩 종료

    if (!mounted) return; // 위젯이 dispose 되었으면 추가 동작 중단(안전 가드)

    if (viewModel.isLogined && viewModel.user != null) {
      // 로그인됨 && → 프로필 입력 화면으로 "교체" (뒤로가기 시 로그인화면 안 보이게)
      Navigator.of(context).pushReplacement(
        //다음 화면으로 이동
        MaterialPageRoute(
          builder: (_) => ProfileFormPage(
            kakaoId: viewModel.user!.id.toString(),
            defaultNickname:
                viewModel.user!.kakaoAccount?.profile?.nickname ?? '',
            // defaultImageUrl:
            //     viewModel.user!.kakaoAccount?.profile?.profileImageUrl ?? '',
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('로그인에 실패했습니다. 다시 시도해주세요.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        //노치/상단바 피해서 콘텐츠
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.sports_baseball, size: 72),
                  const SizedBox(height: 12),
                  Text(
                    '크블래에 오신 걸 환영해요!',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _loading ? null : _handleLogin,
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: _loading
                          ? const Text('로그인 중...')
                          : const Text('카카오로 시작하기'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(
                          0xFFFEE500,
                        ), // 카카오 컬러(가까운값)
                        foregroundColor: Colors.black87,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
