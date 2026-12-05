import 'dart:convert';
import 'dart:io';

import 'ons_account_id.dart';
import 'ons_room_invite.dart';
import 'ons_voice_warmup.dart';

class OnsVoiceError implements Exception {
  const OnsVoiceError(this.code);
  final String code;
}

class OnsRemoteRoom {
  const OnsRemoteRoom(this.id, this.name);
  final String id;
  final String name;
}

class OnsVoiceGrant {
  const OnsVoiceGrant({
    required this.appId,
    required this.room,
    required this.userId,
    required this.token,
    required this.isHost,
  });
  final int appId;
  final OnsRemoteRoom room;
  final String userId;
  final String token;
  final bool isHost;
}

abstract interface class OnsVoiceGateway {
  Future<OnsRemoteRoom> createRoom(String name);
  Future<OnsVoiceGrant> joinRoom(String id);
}

typedef OnsIdToken = Future<String> Function(bool forceRefresh);

class OnsHttpVoiceGateway implements OnsVoiceGateway, OnsAccountIdSource {
  OnsHttpVoiceGateway({required Uri endpoint, required this.idToken})
    : _endpoint = endpoint {
    if (endpoint.scheme != 'https' ||
        endpoint.host.isEmpty ||
        endpoint.userInfo.isNotEmpty ||
        endpoint.hasQuery ||
        endpoint.hasFragment) {
      throw const OnsVoiceError('bad_configuration');
    }
    if (endpoint.host.endsWith('.onrender.com')) {
      _warmup = OnsVoiceWarmup(_checkServerReady);
    }
  }

  final Uri _endpoint;
  OnsVoiceWarmup? _warmup;
  final OnsIdToken idToken;
  static const _timeout = Duration(seconds: 12);
  static final _id = RegExp(r'^ons_[0-9a-f]{16}$');
  static final _providerUser = RegExp(r'^ons_[a-f0-9]{32}$');

  Future<void> _checkServerReady() async {
    final client = HttpClient()..connectionTimeout = _timeout;
    try {
      final base = _endpoint.pathSegments.where((part) => part.isNotEmpty);
      final uri = _endpoint.replace(pathSegments: [...base, 'healthz']);
      final request = await client.getUrl(uri).timeout(_timeout);
      request.followRedirects = false;
      final response = await request.close().timeout(
        const Duration(seconds: 80),
      );
      if (response.statusCode != HttpStatus.ok) {
        throw const OnsVoiceError('voice_service_unavailable');
      }
      final bytes = <int>[];
      await for (final chunk in response.timeout(_timeout)) {
        if (bytes.length + chunk.length > 4096) {
          throw const OnsVoiceError('invalid_response');
        }
        bytes.addAll(chunk);
      }
      final status = jsonDecode(utf8.decode(bytes));
      if (status is! Map<String, dynamic> || status['ok'] != true) {
        throw const OnsVoiceError('voice_service_unavailable');
      }
    } finally {
      client.close(force: true);
    }
  }

  Future<Map<String, dynamic>> _post(
    List<String> path,
    Map<String, Object> body,
    int expected,
  ) async {
    await _warmup?.ensureReady();
    for (final refreshed in [false, true]) {
      final bearer = await idToken(refreshed).timeout(_timeout);
      final base = _endpoint.pathSegments.where((part) => part.isNotEmpty);
      final uri = _endpoint.replace(pathSegments: [...base, ...path]);
      final client = HttpClient()..connectionTimeout = _timeout;
      try {
        final request = await client.postUrl(uri).timeout(_timeout);
        request.followRedirects = false;
        request.headers.contentType = ContentType.json;
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $bearer');
        request.write(jsonEncode(body));
        final response = await request.close().timeout(_timeout);
        if (response.statusCode == HttpStatus.unauthorized && !refreshed) {
          continue; // One Firebase ID-token refresh, not an unlimited retry.
        }
        final buffer = <int>[];
        await for (final chunk in response.timeout(_timeout)) {
          if (buffer.length + chunk.length > 32768) {
            throw const OnsVoiceError('invalid_response');
          }
          buffer.addAll(chunk);
        }
        final decoded = jsonDecode(utf8.decode(buffer));
        if (decoded is! Map<String, dynamic>) {
          throw const OnsVoiceError('invalid_response');
        }
        if (response.statusCode != expected) {
          final code = decoded['error'];
          throw OnsVoiceError(code is String ? code : 'connection_failed');
        }
        _warmup?.noteTraffic();
        return decoded;
      } finally {
        client.close(force: true);
      }
    }
    throw const OnsVoiceError('authentication_required');
  }

  @override
  Future<OnsAccountId> getDisplayId() async {
    final data = await _post(['v1', 'profile'], {}, 200);
    final display = data['displayId'];
    final base = data['baseDisplayId'];
    final expiry = data['vipExpiresAtMs'];
    if (display is! String ||
        base is! String ||
        !RegExp(r'^(?:[1-9][0-9]{0,6}|0000000)$').hasMatch(display) ||
        !RegExp(r'^[1-9][0-9]{0,6}$').hasMatch(base) ||
        (expiry != null && (expiry is! int || expiry <= 0))) {
      throw const OnsVoiceError('invalid_response');
    }
    return OnsAccountId(display, base, expiry as int?);
  }

  @override
  Future<OnsRemoteRoom> createRoom(String name) async {
    final response = await _post(['v1', 'rooms'], {'name': name}, 201);
    final roomId = response['id'];
    final roomName = response['name'];
    if (roomId is! String ||
        !_id.hasMatch(roomId) ||
        roomName is! String ||
        roomName.isEmpty) {
      throw const OnsVoiceError('invalid_response');
    }
    return OnsRemoteRoom(roomId, roomName);
  }

  @override
  Future<OnsVoiceGrant> joinRoom(String id) async {
    if (OnsRoomInvite.parse(id) != id || !_id.hasMatch(id)) {
      throw const OnsVoiceError('room_unavailable');
    }
    final response = await _post(['v1', 'rooms', id, 'join'], {}, 200);
    final appId = response['appId'];
    final roomName = response['name'];
    final userId = response['userId'];
    final token = response['token'];
    final role = response['role'];
    if (response['roomId'] != id ||
        appId is! int ||
        appId <= 0 ||
        roomName is! String ||
        roomName.isEmpty ||
        userId is! String ||
        !_providerUser.hasMatch(userId) ||
        token is! String ||
        !token.startsWith('04') ||
        token.length < 32 ||
        (role != 'host' && role != 'audience')) {
      throw const OnsVoiceError('invalid_response');
    }
    return OnsVoiceGrant(
      appId: appId,
      room: OnsRemoteRoom(id, roomName),
      userId: userId,
      token: token,
      isHost: role == 'host',
    );
  }
}
