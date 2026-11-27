/// In-process stand-in for the visits backend. See API.md for the routes.
///
/// Do not change this file: your submission is tested against the original.
library;

class ApiRequest {
  const ApiRequest(
    this.method,
    this.path, {
    this.headers = const {},
    this.body,
  });

  final String method;
  final String path;
  final Map<String, String> headers;
  final Map<String, Object?>? body;
}

class ApiResponse {
  const ApiResponse(this.status, [this.body = const {}]);

  final int status;
  final Map<String, Object?> body;
}

/// Thrown when no response reaches the caller. The request may or may not
/// have been processed by the server.
class NetworkException implements Exception {
  const NetworkException(this.message);

  final String message;

  @override
  String toString() => 'NetworkException: $message';
}

typedef Transport = Future<ApiResponse> Function(ApiRequest request);

class FakeVisitServer {
  static const clinicianId = 'clinician-1';

  /// Every request fails before reaching the server.
  bool offline = false;

  /// The next N successful completions are committed, then their response is
  /// lost on the way back.
  int loseNextResponses = 0;

  /// Every request that reached the server, in order.
  final requests = <ApiRequest>[];

  /// Accepted completion payloads per visit id.
  final completions = <String, List<Map<String, Object?>>>{};

  final _visits = <String, Map<String, Object?>>{
    for (final v in [
      ('visit-101', 'Margaret Okafor', '14 Linden Row', 9),
      ('visit-102', 'Tomasz Brandt', '3 Quarry Lane, Flat 2', 11),
      ('visit-103', 'Ines Calloway', '88 Harbour Street', 14),
    ])
      v.$1: {
        'id': v.$1,
        'patientName': v.$2,
        'address': v.$3,
        'scheduledAt': DateTime(2026, 1, 15, v.$4).toIso8601String(),
        'status': 'scheduled',
      },
  };
  final _idempotent = <String, ApiResponse>{};
  var _tokenSeq = 1;
  var _refreshSeq = 1;

  String get _refreshToken => 'refresh-$_refreshSeq';

  String get _accessToken => 'access-$_tokenSeq';

  void cancelVisit(String visitId) => _visits[visitId]!['status'] = 'cancelled';

  /// Invalidates the access token every client currently holds.
  void expireAccessToken() => _tokenSeq++;

  Future<ApiResponse> send(ApiRequest request) async {
    await Future<void>.delayed(Duration.zero);
    if (offline) throw const NetworkException('no route to host');
    requests.add(request);
    final response = _handle(request);
    final isCompletion =
        request.method == 'POST' && request.path.endsWith('/complete');
    if (isCompletion && response.status == 200 && loseNextResponses > 0) {
      loseNextResponses--;
      throw const NetworkException('connection reset');
    }
    return response;
  }

  ApiResponse _handle(ApiRequest request) {
    final segments = request.path.split('/').where((s) => s.isNotEmpty).toList();
    final route = '${request.method} ${segments.take(1).join()}';

    if (route == 'POST auth') {
      if (segments.last == 'login' &&
          request.body?['clinicianId'] == clinicianId) {
        return ApiResponse(200, {
          'accessToken': _accessToken,
          'refreshToken': _refreshToken,
        });
      }
      if (segments.last == 'refresh' &&
          request.body?['refreshToken'] == _refreshToken) {
        _refreshSeq++;
        return ApiResponse(200, {
          'accessToken': _accessToken,
          'refreshToken': _refreshToken,
        });
      }
      return const ApiResponse(401, {'code': 'INVALID_CREDENTIALS'});
    }

    if (request.headers['Authorization'] != 'Bearer $_accessToken') {
      return const ApiResponse(401, {'code': 'TOKEN_EXPIRED'});
    }

    if (route == 'GET visits' && segments.length == 1) {
      return ApiResponse(200, {'visits': _visits.values.toList()});
    }

    final visit = segments.length > 1 ? _visits[segments[1]] : null;
    if (visit == null) return const ApiResponse(404, {'code': 'NOT_FOUND'});

    if (route == 'GET visits' && segments.length == 2) {
      return ApiResponse(200, visit);
    }

    if (route == 'POST visits' && segments.last == 'complete') {
      final key = request.headers['Idempotency-Key'];
      final replay = _idempotent[key];
      if (replay != null) return replay;
      if (visit['status'] == 'cancelled') {
        return const ApiResponse(409, {'code': 'VISIT_CANCELLED'});
      }
      final body = request.body;
      if (body?['vitals'] is! Map || body?['note'] is! String) {
        return const ApiResponse(422, {'code': 'INVALID_BODY'});
      }
      visit['status'] = 'completed';
      completions.putIfAbsent(segments[1], () => []).add(body!);
      final response = ApiResponse(200, visit);
      if (key != null) _idempotent[key] = response;
      return response;
    }

    return const ApiResponse(404, {'code': 'NOT_FOUND'});
  }
}
