# Visits API

The backend is `FakeVisitServer` in `lib/fake_visit_server.dart`. It runs inside the app and the tests. You reach it through `server.send(ApiRequest(...))`.

All data is invented. Treat it as real patient data anyway.

## Auth

| Route | Body | 200 response |
|---|---|---|
| `POST /auth/login` | `{"clinicianId": "clinician-1"}` | `{"accessToken", "refreshToken"}` |
| `POST /auth/refresh` | `{"refreshToken"}` | `{"accessToken", "refreshToken"}` |

Every other route needs `Authorization: Bearer <accessToken>`. Access tokens expire without notice; an expired one returns `401 {"code": "TOKEN_EXPIRED"}`. A refresh token works once.

## Visits

| Route | 200 response |
|---|---|
| `GET /visits` | `{"visits": [Visit]}` |
| `GET /visits/{id}` | `Visit` |
| `POST /visits/{id}/complete` | `Visit` |

`Visit` is `{"id", "patientName", "address", "scheduledAt", "status"}`. `status` is `scheduled`, `completed` or `cancelled`.

### Completing a visit

Body:

```json
{
  "vitals": {"systolic": 128, "diastolic": 82, "heartRate": 71, "temperatureC": 36.8},
  "note": "free text"
}
```

- `409 {"code": "VISIT_CANCELLED"}` when the visit was cancelled.
- `422 {"code": "INVALID_BODY"}` when `vitals` or `note` is missing.
- The server records every completion it accepts. It does not deduplicate on its own. Send an `Idempotency-Key` header and a repeat with the same key returns the first response without recording again.

## Network failures

`send` throws `NetworkException` when no response arrives. The server may already have processed the request.

## Fault switches

For your tests and your demo:

| Switch | Effect |
|---|---|
| `server.offline = true` | Every request fails before it reaches the server |
| `server.loseNextResponses = n` | The next `n` completions are recorded, then the response is lost |
| `server.cancelVisit(id)` | The visit is cancelled on the server |
| `server.expireAccessToken()` | Every access token issued so far stops working |

`server.requests` and `server.completions` show what the server received.
