import 'package:flutter_test/flutter_test.dart';
import 'package:visit_sync_starter/fake_visit_server.dart';

void main() {
  test('a logged-in clinician can list visits', () async {
    final server = FakeVisitServer();
    final login = await server.send(
      const ApiRequest(
        'POST',
        '/auth/login',
        body: {'clinicianId': FakeVisitServer.clinicianId},
      ),
    );

    final response = await server.send(
      ApiRequest(
        'GET',
        '/visits',
        headers: {'Authorization': 'Bearer ${login.body['accessToken']}'},
      ),
    );

    expect(response.status, 200);
    expect(response.body['visits'], hasLength(3));
  });
}
