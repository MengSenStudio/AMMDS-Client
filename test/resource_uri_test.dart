import 'package:ammds_client/core/utils/resource_uri.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final base = Uri.parse('http://192.168.1.10:8080/');

  group('ResourceUri', () {
    test('远端地址改写为服务端图片代理（防盗链 / 被墙的外链封面）', () {
      // 真实数据里的外链封面形如 http://pics.dmm.co.jp//digital/video/x/xpl.jpg：
      // 客户端没有 Referer 与浏览器 UA，直接请求会被源站拒绝，
      // 因此交给服务端代理转发（与 Web 端 getImg 的规则一致）。
      expect(
        ResourceUri.resolve('https://cdn.example.com/a.jpg', base: base)
            .toString(),
        'http://192.168.1.10:8080/api/pub/resource/proxyImage'
        '?url=https%3A%2F%2Fcdn.example.com%2Fa.jpg',
      );
      expect(
        ResourceUri.resolve(
          'http://pics.dmm.co.jp//digital/video/a/apl.jpg',
          base: base,
        ).toString(),
        'http://192.168.1.10:8080/api/pub/resource/proxyImage'
        '?url=http%3A%2F%2Fpics.dmm.co.jp%2F%2Fdigital%2Fvideo%2Fa%2Fapl.jpg',
      );
    });

    test('服务端自身地址不再重复代理', () {
      expect(
        ResourceUri.resolve(
          'http://192.168.1.10:8080/api/pub/resource/image?path=a.jpg',
          base: base,
        ).toString(),
        'http://192.168.1.10:8080/api/pub/resource/image?path=a.jpg',
      );
    });

    test('未提供服务端地址时远端地址原样保留', () {
      expect(
        ResourceUri.resolve('https://cdn.example.com/a.jpg').toString(),
        'https://cdn.example.com/a.jpg',
      );
    });

    test('根路径依据服务端地址补全', () {
      expect(
        ResourceUri.resolve('/static/covers/a.jpg', base: base).toString(),
        'http://192.168.1.10:8080/static/covers/a.jpg',
      );
    });

    test('仓库相对路径改写为公开图片接口', () {
      expect(
        ResourceUri.resolve('data/images/a.jpg', base: base).toString(),
        'http://192.168.1.10:8080/api/pub/resource/image?path=data%2Fimages%2Fa.jpg',
      );
    });

    test('Windows 反斜杠路径归一化为正斜杠', () {
      expect(
        ResourceUri.resolve(r'data\images\comic\1.jpg', base: base).toString(),
        'http://192.168.1.10:8080/api/pub/resource/image?path=data%2Fimages%2Fcomic%2F1.jpg',
      );
    });

    test('空值返回 null', () {
      expect(ResourceUri.resolve(null), isNull);
      expect(ResourceUri.resolve(''), isNull);
      expect(ResourceUri.resolve('   '), isNull);
    });

    test('列表解析保持顺序并剔除空值', () {
      final uris = ResourceUri.resolveAll(
        <Object?>['https://a.jpg', '', 'data/b.jpg'],
        base: base,
      );
      expect(uris.length, 2);
      expect(
        uris.first.toString(),
        'http://192.168.1.10:8080/api/pub/resource/proxyImage'
        '?url=https%3A%2F%2Fa.jpg',
      );
      expect(
        uris.last.toString(),
        'http://192.168.1.10:8080/api/pub/resource/image?path=data%2Fb.jpg',
      );
    });
  });
}
