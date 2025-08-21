import 'package:flutter/material.dart';
import 'package:letgologin/list/chatTabPage.dart';
import 'package:letgologin/list/friendTabPage.dart';
import 'package:letgologin/list/homeTabPage.dart';
import 'package:letgologin/list/matchTabPage.dart';
import 'package:letgologin/list/myTabPage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// --- 앱 탭 정의 & 헬퍼 ------------------------------------------------------

enum MainTab { homeTab, matchTab, friendTab, chatTab, myTab }

extension on MainTab {
  IconData get icon => switch (this) {
    MainTab.homeTab => Icons.home,
    MainTab.matchTab => Icons.location_on,
    MainTab.friendTab => Icons.people,
    MainTab.chatTab => Icons.chat,
    MainTab.myTab => Icons.person,
  };

  String get label => switch (this) {
    MainTab.homeTab => '홈',
    MainTab.matchTab => '직관 매칭',
    MainTab.friendTab => '친구',
    MainTab.chatTab => '채팅',
    MainTab.myTab => '마이페이지',
  };
}

/// --- MainPage --------------------------------------------------------------

class MainPage extends StatefulWidget {
  const MainPage({super.key});
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  MainTab _tab = MainTab.homeTab;

  // 탭 내용 (필요시 각 파일로 분리하세요: tabs/home_tab.dart 등)
  late final List<Widget> _tabs = const [
    KeepAliveWrapper(child: HomeTab()),
    KeepAliveWrapper(child: MatchTab()),
    KeepAliveWrapper(child: FriendTab()),
    KeepAliveWrapper(child: ChatTab()),
    KeepAliveWrapper(child: MyTab()),
  ];

  @override
  void initState() {
    super.initState();
    _showDailyPopups();
  }

  Future<void> _showDailyPopups() async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final prefs = await SharedPreferences.getInstance();
      final today = DateTime.now().toIso8601String().split('T').first;

      // 퀴즈 팝업
      final lastQuiz = prefs.getString('last_quiz_date');
      if (lastQuiz != today) {
        _showPopup(
          PromoDialog(
            title: "퀴즈 풀러 가기",
            subtitle: "매일매일 퀴즈를 통해 포인트를 얻을 수 있어요!",
            asset: "assets/icons/quiz.png",
            buttonText: "퀴즈 풀러 가기",
            onPressed: () {
              prefs.setString('last_quiz_date', today);
              Navigator.of(context).pop();
              //_goToQuizPage();
            },
          ),
        );
      }

      // 출석 팝업
      final lastAttendance = prefs.getString('last_attendance_date');
      if (lastAttendance != today) {
        _showPopup(
          PromoDialog(
            title: "출석 체크 이벤트",
            subtitle: "매일 출석하고, 포인트로 혜택을 누려보세요!",
            asset: "assets/icons/attendance.png",
            buttonText: "출석체크 바로가기",
            onPressed: () {
              prefs.setString('last_attendance_date', today);
              Navigator.of(context).pop();
            },
          ),
        );
      }
    });
  }

  void _showPopup(Widget dialog) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => dialog,
    );
  }

  void _switchTab(MainTab tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _tab.index, children: _tabs), // ✅ 탭 상태 유지
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab.index,
        type: BottomNavigationBarType.fixed,
        onTap: (i) => _switchTab(MainTab.values[i]),
        items: [
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/icons/navigation_bar/home_inaction.png',
              width: 24,
              height: 24,
            ),
            activeIcon: Image.asset(
              'assets/icons/navigation_bar/home_action.png',
              width: 24,
              height: 24,
            ),
            label: '홈',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/icons/navigation_bar/matching_inaction.png',
              width: 24,
              height: 24,
            ),
            activeIcon: Image.asset(
              'assets/icons/navigation_bar/matching_action.png',
              width: 24,
              height: 24,
            ),
            label: '직관 매칭',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/icons/navigation_bar/friends_inaction.png',
              width: 24,
              height: 24,
            ),
            activeIcon: Image.asset(
              'assets/icons/navigation_bar/friends_action.png',
              width: 24,
              height: 24,
            ),
            label: '친구',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/icons/navigation_bar/chat_inaction.png',
              width: 24,
              height: 24,
            ),
            activeIcon: Image.asset(
              'assets/icons/navigation_bar/chat_action.png',
              width: 24,
              height: 24,
            ),
            label: '채팅',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/icons/navigation_bar/mypage_inaction.png',
              width: 24,
              height: 24,
            ),
            activeIcon: Image.asset(
              'assets/icons/navigation_bar/mypage_action.png',
              width: 24,
              height: 24,
            ),
            label: '마이페이지',
          ),
        ],
      ),
    );
  }
}

/// --- 공통 팝업 위젯 ---------------------------------------------------------
class PromoDialog extends StatelessWidget {
  const PromoDialog({
    super.key,
    required this.title,
    required this.subtitle,
    required this.asset,
    required this.buttonText,
    required this.onPressed,
    this.leadingEmoji,
  });

  final String title;
  final String subtitle;
  final String asset;
  final String buttonText;
  final VoidCallback onPressed;
  final String? leadingEmoji;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 닫기 버튼
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(height: 8),

            // 타이틀
            Text(
              '${leadingEmoji ?? ''} $title',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            // 서브 타이틀
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // 이미지
            SizedBox(
              height: 120,
              child: Image.asset(asset, fit: BoxFit.contain),
            ),
            const SizedBox(height: 20),

            // 버튼
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E90FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: Text(
                  buttonText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// --- 탭 위젯들 (실사용에선 파일로 분리하세요: lib/tabs/*.dart) -------------

class KeepAliveWrapper extends StatefulWidget {
  const KeepAliveWrapper({super.key, required this.child});
  final Widget child;
  @override
  State<KeepAliveWrapper> createState() => _KeepAliveWrapperState();
}

class _KeepAliveWrapperState extends State<KeepAliveWrapper>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true; // 탭 상태 유지
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

// 아래 5개는 placeholder입니다. 파일로 쪼개서 실제 UI로 교체하세요.

class QuizTab extends StatelessWidget {
  const QuizTab({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: Text('퀴즈 화면'));
}

class AttendancePopup extends StatelessWidget {
  const AttendancePopup({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 306,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 닫기 버튼
            Align(
              alignment: Alignment.topRight,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: const Icon(Icons.close, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 8),

            // 제목
            const Text(
              "출석체크 이벤트",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),

            // 부제
            const Text(
              "매일 출석하고, 포인트로 혜택을 누려보세요!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // 캘린더 아이콘 (예시: assets/calendar.png)
            SizedBox(
              height: 120,
              child: Image.asset(
                "assets/calendar.png", // 실제 이미지 경로 넣기
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 24),

            // 버튼
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  // 버튼 눌렀을 때 실행할 코드
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E90FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text(
                  "출석체크 바로가기",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
