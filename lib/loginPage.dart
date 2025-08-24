import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:letgologin/profileFormPage.dart';
import 'package:letgologin/mainPage.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // ── 상수들: 키/URL은 프로젝트 값으로 교체하세요 ──────────────────────────────
  static const String _restApiKey =
      'afd8fb657b767e2706e4f18ed0e219b7'; // 예: 809bd8...
  static const String _serverBase = 'https://www.kbolae.kro.kr';
  static const String _serverCallback =
      'https://www.kbolae.kro.kr/auth/kakao/login';

  // 앱 딥링크 (서버가 최종적으로 리다이렉트할 대상)
  static const String _appScheme = 'kbolae';
  static const String _appHost = 'auth';
  static const String _appCallbackPath = '/callback';

  final _storage = const FlutterSecureStorage();
  bool _loading = false;
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    _listenDeepLinks(); // 앱이 백엔드의 302 딥링크를 받을 준비
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  // 1) 카카오 인가화면 띄우기 (브라우저/탭)
  Future<void> _startKakaoAuth() async {
    setState(() => _loading = true);
    try {
      final uri = Uri.https('kauth.kakao.com', '/oauth/authorize', {
        'response_type': 'code',
        'client_id': _restApiKey, // 카카오 REST API 키
        'redirect_uri': _serverCallback, // 카카오 콘솔에도 반드시 등록되어 있어야 함
        // 선택: CSRF 방지용 state
        'state': 'mobile-${DateTime.now().millisecondsSinceEpoch}',
      });

      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        throw Exception('카카오 로그인 페이지를 열 수 없습니다.');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('로그인 시작 실패: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // 2) 딥링크 수신 (서버가 처리 후 kbolae://auth/callback?... 로 보냄)
  Future<void> _listenDeepLinks() async {
    // (1) 앱이 죽어있다가 딥링크로 실행된 경우
    try {
      final initial = await getInitialUri();
      if (initial != null) {
        _handleIncomingUri(initial);
      }
    } catch (_) {}

    // (2) 실행 중에 받는 경우
    _sub = uriLinkStream.listen(
      (uri) {
        if (uri != null) {
          _handleIncomingUri(uri);
        }
      },
      onError: (e) {
        // 무시하거나 로깅
      },
    );
  }

  // 3) 딥링크 파싱 → 라우팅
  Future<void> _handleIncomingUri(Uri uri) async {
    // kbolae://auth/callback?... 만 처리
    if (uri.scheme != _appScheme ||
        uri.host != _appHost ||
        uri.path != _appCallbackPath) {
      return;
    }

    final isNew =
        (uri.queryParameters['isNew'] ?? 'false').toLowerCase() == 'true';
    final kakaoId = uri.queryParameters['kakaoId'] ?? '';
    final nickname = uri.queryParameters['nickname'] ?? '';
    final profileImageUrl = uri.queryParameters['profileImageUrl'] ?? '';
    final jwt = uri.queryParameters['jwt'] ?? '';

    if (!mounted) return;

    if (isNew) {
      // 신규 가입 라우팅
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ProfileFormPage(
            kakaoId: kakaoId,
            defaultNickname: nickname,
            defaultImageUrl: profileImageUrl,
          ),
        ),
      );
    } else {
      // 기존 유저: jwt 보관 후 메인으로
      if (jwt.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('로그인 응답에 JWT가 없습니다.')));
        return;
      }
      await _storage.write(key: 'jwt', value: jwt);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainPage()),
        (route) => false,
      );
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
                  Image.asset(
                    'assets/icons/kbolae_face.png',
                    width: 180,
                    height: 180,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 24),
                  Image.asset('assets/icons/kbolae_inkorean.png'),
                  const SizedBox(height: 150),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: _ImageButton(
                      asset: 'assets/icons/kakao_login_button.png',
                      onTap: _loading ? null : _startKakaoAuth, // ← 여기!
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

/// PNG/JPG용 이미지 버튼 위젯 (그대로 사용)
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
          color: Colors.transparent,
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
