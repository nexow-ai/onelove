import 'dart:typed_data';

import 'package:camera/camera.dart' show XFile;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:onelove/shared/upload.dart';

void main() {
  test('a dropped connection resumes where the server stopped', () async {
    final video = Uint8List.fromList(List.generate(2 * uploadPart + 1000, (i) => i % 251));
    final received = BytesBuilder();
    final requests = <String>[];
    var dropNext = true;

    final server = MockClient((request) async {
      requests.add('${request.method} ${request.headers['upload-offset'] ?? ''}'.trim());
      switch (request.method) {
        case 'POST':
          expect(request.headers['upload-length'], '${video.length}');
          expect(request.headers['upload-metadata'], contains('objectName dXNlci92aWRlby5tcDQ=')); // user/video.mp4
          return http.Response('', 201, headers: {'location': '/storage/v1/upload/resumable/abc'});
        case 'HEAD':
          return http.Response('', 200, headers: {'upload-offset': '${received.length}'});
        default:
          expect(request.url.toString(), 'http://127.0.0.1:55321/storage/v1/upload/resumable/abc');
          expect(int.parse(request.headers['upload-offset']!), received.length);
          if (received.length == uploadPart && dropNext) {
            dropNext = false;
            throw http.ClientException('connection lost');
          }
          received.add(request.bodyBytes);
          return http.Response('', 204, headers: {'upload-offset': '${received.length}'});
      }
    });

    final progress = <double>[];
    await uploadResumable(
      server,
      endpoint: Uri.parse('http://127.0.0.1:55321/storage/v1/upload/resumable'),
      headers: const {'Authorization': 'Bearer token'},
      bucket: 'raw',
      objectName: 'user/video.mp4',
      file: XFile.fromData(video),
      onProgress: progress.add,
      retryDelay: Duration.zero,
    );

    expect(received.takeBytes(), video);
    expect(requests, ['POST', 'PATCH 0', 'PATCH $uploadPart', 'HEAD', 'PATCH $uploadPart', 'PATCH ${2 * uploadPart}']);
    expect(progress.last, 1.0);
  });

  test('gives up after five failures in a row', () async {
    final offline = MockClient((request) async {
      if (request.method == 'POST') return http.Response('', 201, headers: {'location': 'abc'});
      throw http.ClientException('offline');
    });
    await expectLater(
      uploadResumable(
        offline,
        endpoint: Uri.parse('http://127.0.0.1:55321/storage/v1/upload/resumable/'),
        headers: const {},
        bucket: 'raw',
        objectName: 'user/video.mp4',
        file: XFile.fromData(Uint8List(10)),
        retryDelay: Duration.zero,
      ),
      throwsA(isA<http.ClientException>()),
    );
  });
}
