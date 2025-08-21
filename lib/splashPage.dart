import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class splashPage extends StatelessWidget {
  const splashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(child: SvgPicture.asset('assets/icons/kbolaeChar.svg')),
    );
  }
}
