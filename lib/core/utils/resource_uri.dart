/// 服务端资源地址解析（文档 #46 / #71）。
///
/// 服务端数据库中的封面 / 海报 / 章节图片可能是：
///
/// * 远端绝对地址：`https://host/a.jpg`
/// * 根路径地址：`/static/a.jpg`
/// * 仓库相对路径：`data\images\a.jpg`（Windows 反斜杠）或 `data/images/a.jpg`
///
/// 后两者不能直接交给图片组件加载，必须统一转换为可访问的 URL：
/// 根路径按服务端地址补全，仓库相对路径走公开图片接口
/// `/api/pub/resource/image?path=<urlencode>`（与 Web 端规则一致）。
///
/// 新版服务端（`clientV1` 方言）已在响应中完成归一化，
/// 本工具主要服务于旧版服务端（`ammdsPublic` 方言）与本地兜底。
library;

/// 资源地址解析工具。
abstract final class ResourceUri {
  /// 公开图片读取接口路径。
  static const String imageEndpoint = '/api/pub/resource/image';

  /// 把服务端返回的资源值解析为可访问地址。
  ///
  /// [base] 为服务端根地址；为 null 时仅返回解析结果（可能是相对地址）。
  static Uri? resolve(Object? value, {Uri? base}) {
    final raw = _text(value);
    if (raw == null) {
      return null;
    }
    final lower = raw.toLowerCase();
    if (lower.startsWith('http://') ||
        lower.startsWith('https://') ||
        lower.startsWith('data:')) {
      return Uri.tryParse(raw);
    }
    if (raw.startsWith('/')) {
      final parsed = Uri.tryParse(raw);
      if (parsed == null) {
        return null;
      }
      return base == null ? parsed : base.resolveUri(parsed);
    }
    // 仓库相对路径：反斜杠统一为正斜杠后交给公开图片接口
    final relative = Uri(
      path: imageEndpoint,
      queryParameters: <String, String>{'path': raw.replaceAll('\\', '/')},
    );
    return base == null ? relative : base.resolveUri(relative);
  }

  /// 把 JSON 中的字符串列表解析为可访问地址列表。
  static List<Uri> resolveAll(Object? value, {Uri? base}) {
    if (value is! List) {
      return const <Uri>[];
    }
    final result = <Uri>[];
    for (final item in value) {
      final uri = resolve(item, base: base);
      if (uri != null) {
        result.add(uri);
      }
    }
    return result;
  }

  static String? _text(Object? value) {
    if (value == null) {
      return null;
    }
    final text = value is String ? value.trim() : '$value'.trim();
    return text.isEmpty ? null : text;
  }
}
