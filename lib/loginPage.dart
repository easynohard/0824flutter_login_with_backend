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
    setState(() => _loading = true);
    try {
      final ok = await viewModel.login();
      if (!mounted) return;

      if (ok == true && viewModel.user != null) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ProfileFormPage(
              kakaoId: viewModel.user!.id.toString(),
              defaultNickname:
                  viewModel.user!.kakaoAccount?.profile?.nickname ?? '',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('로그인에 실패했습니다. 다시 시도해주세요.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ✅ 상단 내 이미지 (예: hero)
                  // 파일: assets/images/my_hero.png
                  Image.asset(
                    'assets/icons/kbolae_face.png',
                    width: 180,
                    height: 180,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.image_not_supported, size: 48),
                  ),
                  const SizedBox(height: 24),
                  Image.asset('assets/icons/kbolae_inkorean.png'),
                  const SizedBox(height: 150),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: _ImageButton(
                      asset: 'assets/icons/kakao_login_button.png',
                      onTap: _loading ? null : _handleLogin,
                      loading: _loading,
                      borderRadius: 12,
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

/// PNG/JPG용 이미지 버튼 위젯
class _ImageButton extends StatelessWidget {
  const _ImageButton({
    required this.asset,
    required this.onTap,
    this.loading = false,
    this.borderRadius = 12,
    this.fit = BoxFit.cover,
  });

  final String asset;
  final VoidCallback? onTap;
  final bool loading;
  final double borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      fit: StackFit.expand,
      children: [
        Material(
          color: Color(0xFF1E90FF),
          child: InkWell(
            onTap: loading ? null : onTap,
            borderRadius: BorderRadius.circular(borderRadius),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius),
              child: Opacity(
                opacity: loading ? 0.7 : 1,
                child: Image.asset(asset, fit: fit),
              ),
            ),
          ),
        ),
        if (loading)
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
      ],
    );
  }
}
