import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// 로딩 중인 화면에 표시할 뼈대(skeleton) placeholder들을 감싸서, 하나의
/// 하이라이트가 전체를 훑고 지나가는 shimmer 효과를 준다. 화면 하나당
/// [SkeletonBox]/[SkeletonCircle] 트리 전체를 이걸로 한 번만 감싸면 된다.
class Shimmer extends StatefulWidget {
  final Widget child;

  const Shimmer({super.key, required this.child});

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // -1.5 ~ 1.5 사이로 움직여서 하이라이트가 화면 밖에서 자연스럽게
        // 나타났다 사라지도록 한다.
        final dx = _controller.value * 3 - 1.5;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            colors: [palette.surface1, palette.borderStrong, palette.surface1],
            stops: const [0.4, 0.5, 0.6],
            begin: Alignment(dx - 1, 0),
            end: Alignment(dx + 1, 0),
          ).createShader(bounds),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// 둥근 사각형 placeholder. [Shimmer] 아래에서 쓰면 채우기 색은 shader가
/// 덮어쓰므로 중요하지 않지만, 단독으로 써도 자연스럽도록 실제 색을 준다.
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final double radius;

  const SkeletonBox({super.key, this.width, this.height, this.radius = 6});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.palette.surface1,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// 원형 placeholder. 아바타 등에 사용.
class SkeletonCircle extends StatelessWidget {
  final double size;

  const SkeletonCircle({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.palette.surface1,
        shape: BoxShape.circle,
      ),
    );
  }
}
