import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:camera/camera.dart' show XFile;
import 'package:http/http.dart' as http;

/// Supabase Storage takes resumable uploads (TUS) in parts of exactly this size.
const int uploadPart = 6 * 1024 * 1024;

/// Uploads [file] part by part. After a dropped connection it asks how much arrived and goes on from there,
/// five times at most in a row.
/// ponytail: only while the app stays open; the 15-minute deadline for a recording limits the loss anyway.
Future<void> uploadResumable(
  http.Client client, {
  required Uri endpoint,
  required Map<String, String> headers,
  required String bucket,
  required String objectName,
  required XFile file,
  void Function(double done)? onProgress,
  Duration retryDelay = const Duration(seconds: 2),
}) async {
  String meta(String value) => base64.encode(utf8.encode(value));
  final tus = {...headers, 'Tus-Resumable': '1.0.0'};
  final size = await file.length();
  final created = await client.post(
    endpoint,
    headers: {
      ...tus,
      'Upload-Length': '$size',
      'Upload-Metadata': 'bucketName ${meta(bucket)},objectName ${meta(objectName)},contentType ${meta('video/mp4')}',
    },
  );
  if (created.statusCode != 201) throw http.ClientException('Upload refused (${created.statusCode})', endpoint);
  final location = endpoint.resolve(created.headers['location']!);

  var offset = 0;
  var failures = 0;
  var lost = false;
  while (offset < size) {
    try {
      if (lost) {
        final head = await client.head(location, headers: tus);
        offset = int.parse(head.headers['upload-offset']!);
        lost = false;
        continue;
      }
      final sent = await client.patch(
        location,
        headers: {...tus, 'Upload-Offset': '$offset', 'Content-Type': 'application/offset+octet-stream'},
        body: await _read(file, offset, min(offset + uploadPart, size)),
      );
      if (sent.statusCode != 204) throw http.ClientException('Part refused (${sent.statusCode})', location);
      offset = int.parse(sent.headers['upload-offset']!);
      failures = 0;
      onProgress?.call(offset / size);
    } on Exception {
      if (++failures > 5) rethrow;
      lost = true;
      await Future<void>.delayed(retryDelay * failures);
    }
  }
}

Future<Uint8List> _read(XFile file, int start, int end) async {
  final bytes = BytesBuilder(copy: false);
  await file.openRead(start, end).forEach(bytes.add);
  return bytes.takeBytes();
}
