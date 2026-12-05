import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';

import 'ons_voice_gateway.dart';
import 'royal_theme.dart';

class OnsConnectedVoiceRoom extends StatefulWidget {
  const OnsConnectedVoiceRoom({
    required this.grant,
    required this.gateway,
    super.key,
  });
  final OnsVoiceGrant grant;
  final OnsVoiceGateway gateway;

  @override
  State<OnsConnectedVoiceRoom> createState() => _OnsConnectedVoiceRoomState();
}

class _OnsConnectedVoiceRoomState extends State<OnsConnectedVoiceRoom> {
  bool renewing = false;

  Future<void> _renew() async {
    if (renewing || !mounted) return;
    renewing = true;
    final initial = widget.grant;
    try {
      final renewed = await widget.gateway.joinRoom(initial.room.id);
      if (!mounted) return;
      if (renewed.userId != initial.userId ||
          renewed.appId != initial.appId ||
          renewed.isHost != initial.isHost) {
        throw const OnsVoiceError('voice_identity_changed');
      }
      ZegoUIKitPrebuiltLiveAudioRoomController().room.renewToken(renewed.token);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'تعذّر تجديد الصوت. لو اتقطع، اخرج من المجلس وادخل تاني.',
            ),
          ),
        );
      }
    } finally {
      renewing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final grant = widget.grant;
    final config = grant.isHost
        ? ZegoUIKitPrebuiltLiveAudioRoomConfig.host()
        : ZegoUIKitPrebuiltLiveAudioRoomConfig.audience();
    config.background = const DecoratedBox(
      decoration: BoxDecoration(gradient: RoyalTheme.mainBgGradient),
    );
    config.seat.hostIndexes = [0];
    config.seat.soundWaveColor = RoyalTheme.goldPrimary;
    config.seat.closeWhenJoining = true;
    config.bottomMenuBar.audienceButtons = [
      ZegoLiveAudioRoomMenuBarButtonName.showMemberListButton,
    ];
    config.bottomMenuBar.hostButtons = [
      ZegoLiveAudioRoomMenuBarButtonName.toggleMicrophoneButton,
      ZegoLiveAudioRoomMenuBarButtonName.showMemberListButton,
    ];
    if (grant.isHost) config.seat.takeIndexWhenJoining = 0;
    config.seat.layout.rowConfigs = [
      ZegoLiveAudioRoomLayoutRowConfig(
        count: 1,
        alignment: ZegoLiveAudioRoomLayoutAlignment.center,
      ),
      for (var row = 0; row < 2; row++)
        ZegoLiveAudioRoomLayoutRowConfig(
          count: 4,
          alignment: ZegoLiveAudioRoomLayoutAlignment.spaceAround,
        ),
    ];
    return Scaffold(
      backgroundColor: RoyalTheme.bgDark,
      appBar: AppBar(
        foregroundColor: RoyalTheme.goldLight,
        title: Text(grant.room.name),
      ),
      body: SafeArea(
        child: ZegoUIKitPrebuiltLiveAudioRoom(
          appID: grant.appId,
          token: grant.token,
          userID: grant.userId,
          userName: grant.isHost ? 'ONS_Host' : 'ONS_Guest',
          roomID: grant.room.id,
          config: config,
          events: ZegoUIKitPrebuiltLiveAudioRoomEvents(
            room: ZegoLiveAudioRoomRoomEvents(
              onTokenExpired: (_) {
                unawaited(_renew());
                return null;
              },
            ),
          ),
        ),
      ),
    );
  }
}
