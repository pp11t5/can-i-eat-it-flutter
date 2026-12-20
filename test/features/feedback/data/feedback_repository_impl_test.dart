import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:can_i_eat_it/core/error/failure.dart';
import 'package:can_i_eat_it/features/feedback/data/repositories/feedback_repository_impl.dart';
import 'package:can_i_eat_it/features/feedback/domain/entities/feedback.dart';

/// 요청을 기록하고 경로별로 정해 둔 봉투 응답을 돌려주는 어댑터.
class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.responses);

  /// 경로 → 응답 바디. 없는 경로는 바디 없는 200.
  final Map<String, Object?> responses;
  final requests = <RequestOptions>[];
  final uploadedBytes = <String, int>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (requestStream != null) {
      uploadedBytes[options.uri.toString()] =
          await requestStream.fold<int>(0, (sum, chunk) => sum + chunk.length);
    }
    final body = responses[options.path];
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> _success(Object? result) => {
      'isSuccess': true,
      'code': 'SUCCESS',
      'message': 'ok',
      'result': result,
    };

void main() {
  late _RecordingAdapter api;
  late _RecordingAdapter storage;
  late FeedbackRepositoryImpl repository;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('feedback_repo_test');
    api = _RecordingAdapter({
      '/inquiries/feature': _success({'inquiryId': 1}),
      '/inquiries/bug': _success({'inquiryId': 2}),
      '/inquiries/images/presign': _success({
        'uploads': [
          {
            'sessionId': 11,
            'key': 'k1',
            'uploadUrl': 'https://storage.test/u1',
            'expiresInSeconds': 600,
          },
          {
            'sessionId': 12,
            'key': 'k2',
            'uploadUrl': 'https://storage.test/u2',
            'expiresInSeconds': 600,
          },
        ],
      }),
      '/inquiries/images/11/complete': _success('VERIFIED'),
      '/inquiries/images/12/complete': _success('VERIFIED'),
    });
    storage = _RecordingAdapter({});
    repository = FeedbackRepositoryImpl(
      dio: Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = api,
      uploadDio: Dio()..httpClientAdapter = storage,
    );
  });

  tearDown(() => tempDir.delete(recursive: true));

  Future<String> writeImage(String name, int length) async {
    final file = File('${tempDir.path}/$name');
    await file.writeAsBytes(List.filled(length, 1));
    return file.path;
  }

  test('기능 제안은 내용과 이메일만 보낸다', () async {
    await repository.submit(
      const FeedbackSubmission(
        type: FeedbackType.feature,
        content: ' 다크 모드 ',
        email: 'me@example.com',
      ),
    );

    final request = api.requests.single;
    expect(request.path, '/inquiries/feature');
    expect(request.data, {'content': '다크 모드', 'email': 'me@example.com'});
  });

  test('이메일이 없으면 email 필드를 보내지 않는다', () async {
    await repository.submit(
      const FeedbackSubmission(type: FeedbackType.feature, content: '의견'),
    );

    expect(api.requests.single.data, {'content': '의견'});
  });

  test('오류 신고는 사진을 업로드·완료 처리한 뒤 세션 ID로 접수한다', () async {
    final first = await writeImage('a.png', 10);
    final second = await writeImage('b.jpg', 20);

    await repository.submit(
      FeedbackSubmission(
        type: FeedbackType.bug,
        content: '앱이 꺼져요',
        imagePaths: [first, second],
      ),
    );

    final presign = api.requests.first;
    expect(presign.path, '/inquiries/images/presign');
    expect(presign.data, {
      'images': [
        {'fileName': 'a.png', 'contentType': 'image/png', 'contentLength': 10},
        {'fileName': 'b.jpg', 'contentType': 'image/jpeg', 'contentLength': 20},
      ],
    });

    expect(storage.uploadedBytes, {
      'https://storage.test/u1': 10,
      'https://storage.test/u2': 20,
    });
    expect(
      storage.requests.map((r) => r.headers[Headers.contentTypeHeader]),
      ['image/png', 'image/jpeg'],
    );

    expect(
      api.requests.map((r) => r.path),
      containsAll([
        '/inquiries/images/11/complete',
        '/inquiries/images/12/complete',
      ]),
    );
    final submit = api.requests.last;
    expect(submit.path, '/inquiries/bug');
    expect(submit.data, {
      'content': '앱이 꺼져요',
      'imageSessionIds': [11, 12],
    });
  });

  test('서버가 실패 봉투를 주면 Failure를 던진다', () async {
    api.responses['/inquiries/feature'] = {
      'isSuccess': false,
      'code': 'COMMON400',
      'message': '의견 내용은 필수입니다.',
      'result': null,
    };

    expect(
      () => repository.submit(
        const FeedbackSubmission(type: FeedbackType.feature, content: '의견'),
      ),
      throwsA(isA<Failure>()),
    );
  });
}
