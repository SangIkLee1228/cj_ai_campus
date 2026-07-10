import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'thumb_placeholder.dart';

/// Flutter 웹(CanvasKit)은 CORS 헤더 없는 언론사 CDN 이미지를 디코딩하지
/// 못하므로, 웹 빌드는 기본적으로 로컬 백엔드 이미지 프록시를 거친다.
/// 다른 백엔드 주소를 쓰려면: flutter run --dart-define=VS_IMAGE_PROXY=...
/// 모바일 빌드는 원본 URL을 직접 로드한다(프록시 불필요).
const _imageProxyOverride = String.fromEnvironment('VS_IMAGE_PROXY');
String get _imageProxy => _imageProxyOverride.isNotEmpty
    ? _imageProxyOverride
    : (kIsWeb ? 'http://localhost:8000/img?u=' : '');

/// 웹(CanvasKit) CORS 우회용 프록시가 지정돼 있으면 경유하도록 URL을 감싼다.
String resolveImageUrl(String url) {
  if (_imageProxy.isEmpty) return url;
  return '$_imageProxy${Uri.encodeComponent(url)}';
}

/// 기사 대표 이미지 썸네일. URL이 없거나 로드에 실패하면
/// 기존 회색 플레이스홀더로 폴백한다.
/// 기본은 정사각형(size)이며, width/height를 따로 지정하면 배너 등
/// 정사각형이 아닌 비율로도 쓸 수 있다.
class NewsThumb extends StatelessWidget {
  final String? imageUrl;
  final double size;
  final double? width;
  final double? height;
  final double radius;

  const NewsThumb({
    super.key,
    required this.imageUrl,
    this.size = 64,
    this.width,
    this.height,
    this.radius = 10,
  });

  @override
  Widget build(BuildContext context) {
    final w = width ?? size;
    final h = height ?? size;
    final url = imageUrl;
    if (url == null || url.isEmpty) {
      return ThumbPlaceholder(width: w, height: h, radius: radius);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        resolveImageUrl(url),
        width: w,
        height: h,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            ThumbPlaceholder(width: w, height: h, radius: radius),
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : ThumbPlaceholder(width: w, height: h, radius: radius),
      ),
    );
  }
}
