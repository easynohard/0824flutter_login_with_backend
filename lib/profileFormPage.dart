import 'package:flutter/material.dart';
import 'package:letgologin/mainPage.dart';

class ProfileFormPage extends StatefulWidget {
  const ProfileFormPage({
    super.key,
    required this.kakaoId,
    this.defaultNickname = '',
    this.defaultImageUrl = '',
  });

  final String kakaoId;
  final String defaultNickname;
  final String defaultImageUrl;

  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

enum Gender { female, male }

class _ProfileFormPageState extends State<ProfileFormPage> {
  final _formKey = GlobalKey<FormState>();

  // 폼 필드
  late final TextEditingController _nicknameCtrl;
  final TextEditingController _ageCtrl = TextEditingController();
  final TextEditingController _statusCtrl = TextEditingController();

  Gender? _gender;
  String? _team;
  String _mbti = 'INFJ';

  final _teams = const [
    'KIA',
    '두산',
    '키움',
    '롯데',
    '한화',
    '삼성',
    'KT',
    'LG',
    'NC',
    'SSG',
  ];

  final _mbtiList = const [
    'INTJ',
    'INTP',
    'ENTJ',
    'ENTP',
    'INFJ',
    'INFP',
    'ENFJ',
    'ENFP',
    'ISTJ',
    'ISFJ',
    'ESTJ',
    'ESFJ',
    'ISTP',
    'ISFP',
    'ESTP',
    'ESFP',
  ];

  @override
  void initState() {
    super.initState();
    _nicknameCtrl = TextEditingController(text: widget.defaultNickname);
  }

  @override
  void dispose() {
    _nicknameCtrl.dispose();
    _ageCtrl.dispose();
    _statusCtrl.dispose();
    super.dispose();
  }

  bool get _isValid {
    final age = int.tryParse(_ageCtrl.text);
    return (_nicknameCtrl.text.trim().isNotEmpty &&
        _gender != null &&
        (age != null && age >= 1 && age <= 120) &&
        _team != null);
  }

  Future<void> _submit() async {
    if (!_isValid) return;
    // TODO: 여기서 서버로 회원가입/프로필 저장 API 호출 (MySQL 연동)
    // 예) POST /auth/kakao/register
    // body: { kakaoId, nickname, gender, age, team, mbti, statusMessage }

    // 데모: 입력값 확인용 다이얼로그
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('입력값'),
        content: Text(
          'kakaoId: ${widget.kakaoId}\n'
          '닉네임: ${_nicknameCtrl.text}\n'
          '성별: ${_gender == Gender.female ? "여성" : "남성"}\n'
          '나이: ${_ageCtrl.text}\n'
          '응원팀: $_team\n'
          'MBTI: $_mbti\n'
          '상태메시지: ${_statusCtrl.text}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('확인'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    // ✅ 이전 화면들(로그인/프로필)을 스택에서 제거하고 MainPage로
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final divider = const SizedBox(height: 16);

    return Scaffold(
      appBar: AppBar(title: const Text('프로필 입력'), centerTitle: true),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    // 헤더
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CircleAvatar(
                          radius: 24,
                          child: Icon(Icons.sports_baseball),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '반가워요!\n크블래를 시작하기 위한\n기본 정보를 알려주세요',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    divider,

                    // 닉네임
                    Text('닉네임', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nicknameCtrl,
                      maxLength: 16,
                      decoration: const InputDecoration(
                        hintText: '닉네임',
                        counterText: '',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    divider,

                    // 성별 + 나이
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '성별',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: [
                                  ChoiceChip(
                                    label: const Text('여성'),
                                    selected: _gender == Gender.female,
                                    onSelected: (_) =>
                                        setState(() => _gender = Gender.female),
                                  ),
                                  ChoiceChip(
                                    label: const Text('남성'),
                                    selected: _gender == Gender.male,
                                    onSelected: (_) =>
                                        setState(() => _gender = Gender.male),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 120,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '나이',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _ageCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  suffixText: '세',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                  hintText: '예: 23',
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    divider,

                    // 응원팀
                    Text('응원팀', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _teams.map((t) {
                        final selected = _team == t;
                        return ChoiceChip(
                          label: Text(t),
                          selected: selected,
                          onSelected: (_) => setState(() => _team = t),
                        );
                      }).toList(),
                    ),
                    divider,

                    // MBTI
                    Text('MBTI', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _mbti,
                      isExpanded: true,
                      items: _mbtiList
                          .map(
                            (m) => DropdownMenuItem(value: m, child: Text(m)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _mbti = v ?? _mbti),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    divider,

                    // 상태메시지
                    Text(
                      '상태메시지',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _statusCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        hintText: '아무거나 자유롭게 자기소개를 입력해요.',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 다음 버튼
                    SizedBox(
                      height: 56,
                      child: FilledButton(
                        onPressed: _isValid ? _submit : null,
                        child: const Text('다음'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (!_isValid)
                      Text(
                        '닉네임/성별/나이/응원팀을 입력하면 다음 버튼이 활성화됩니다.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
