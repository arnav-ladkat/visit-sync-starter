import 'package:flutter/material.dart';

import 'fake_visit_server.dart';
import 'models.dart';

final server = FakeVisitServer();

void main() => runApp(const VisitApp());

class VisitApp extends StatelessWidget {
  const VisitApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Home visits',
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    home: const VisitListScreen(),
  );
}

class VisitListScreen extends StatefulWidget {
  const VisitListScreen({super.key});

  @override
  State<VisitListScreen> createState() => _VisitListScreenState();
}

class _VisitListScreenState extends State<VisitListScreen> {
  late Future<List<Visit>> _visits = _load();

  Future<List<Visit>> _load() async {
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
    return (response.body['visits'] as List)
        .cast<Map<String, Object?>>()
        .map(Visit.fromJson)
        .toList();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text("Today's visits"),
      actions: [
        // Stands in for losing coverage, so the offline flow can be demoed.
        IconButton(
          tooltip: server.offline ? 'Go online' : 'Go offline',
          icon: Icon(server.offline ? Icons.wifi_off : Icons.wifi),
          onPressed: () => setState(() {
            server.offline = !server.offline;
            _visits = _load();
          }),
        ),
      ],
    ),
    body: FutureBuilder(
      future: _visits,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Could not load visits: ${snapshot.error}'));
        }
        final visits = snapshot.data;
        if (visits == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          children: [
            for (final visit in visits)
              ListTile(
                title: Text(visit.patientName),
                subtitle: Text(visit.address),
                trailing: Text(visit.status),
              ),
          ],
        );
      },
    ),
  );
}
