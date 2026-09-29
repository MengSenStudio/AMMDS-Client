import 'package:ammds_client/core/utils/resource_uri.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final base = Uri.parse('http://192.168.1.10:8080/');

  group('ResourceUri', () {
    test('远端地址原样保留', () {
      expect(
        ResourceUri.resolve('https://cdn.example.com/a.jpg', base: base)
            .toString(),
        'https://cdn.example.com/a.jpg',
      );
      expect(
        ResourceUri.resolve('http://cdn.example.com/a.jpg', base: base)
            .toString(),
        'http://cdn.example.com/a.jpg',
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
      expect(uris.first.toString(), 'https://a.jpg');
      expect(
        uris.last.toString(),
        'http://192.168.1.10:8080/api/pub/resource/image?path=data%2Fb.jpg',
      );
    });
  });
}
