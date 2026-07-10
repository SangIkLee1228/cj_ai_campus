import 'package:flutter/material.dart';

/// 앱바에 쓰는 "뉴스플로우" 로고 마크 + 이름.
class AppLogoTitle extends StatelessWidget {
  const AppLogoTitle({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ColorFiltered(
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          child: Image.asset(
            'assets/images/nf_mark.png',
            width: 18,
            height: 27,
          ),
        ),
        const SizedBox(width: 6),
        const Text('뉴스플로우', style: TextStyle(fontWeight: FontWeight.w800)),
      ],
    );
  }
}
