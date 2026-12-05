// Fork: tests for the post time the reply action's caller hands to Kotlin
// (tyne-chat/tyne#1124). Kotlin attaches the reply action only to a copy of
// the notification posted at or after that time, so it never posts a stale
// copy over Dart's update (ForkReplyActionAttachTest covers that side).

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/push/android/reply_bridge.dart';

const MethodChannel _channel = MethodChannel('fluxer_app/notification_reply');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final List<MethodCall> calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (MethodCall call) async {
          calls.add(call);
          return true;
        });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  Future<bool> attach({int? postedFromMs}) => attachAndroidNotificationReply(
    forkPostedFromMs: postedFromMs,
    id: 7,
    channelId: '1',
    messageId: '2',
    userId: '3',
    title: 'Reply',
    hint: 'Message',
    failureTitle: 'Messages',
    failureBody: 'Failed',
    markReadTitle: 'Mark as read',
    markReadFailureBody: 'Failed',
    replyMention: true,
    tag: 'conversation',
  );

  Map<Object?, Object?> onlyArguments() {
    expect(calls, hasLength(1));
    expect(calls.single.method, 'attachReplyAction');
    return calls.single.arguments as Map<Object?, Object?>;
  }

  test('hands the time before the post to Kotlin', () async {
    expect(await attach(postedFromMs: 1764970790000), isTrue);

    final Map<Object?, Object?> arguments = onlyArguments();
    expect(arguments['forkPostedFromMs'], 1764970790000);
    expect(arguments['id'], 7);
    expect(arguments['tag'], 'conversation');
  });

  test('without a time, Kotlin goes ahead as upstream did', () async {
    expect(await attach(), isTrue);

    final Map<Object?, Object?> arguments = onlyArguments();
    expect(arguments.containsKey('forkPostedFromMs'), isTrue);
    expect(arguments['forkPostedFromMs'], isNull);
  });

  // The conversation path needs the notifications plugin and the platform, so
  // this reads its source: the time is taken before the post and handed on.
  test('the conversation post takes the time first and hands it on', () {
    final String source = File(
      'lib/core/push/android/local_notifications.dart',
    ).readAsStringSync();
    final int taken = source.indexOf(
      'final int forkPostedFromMs = DateTime.now().millisecondsSinceEpoch;',
    );
    final int posted = source.indexOf(
      'await _showAndroidConversationNotification(',
      taken,
    );
    final int handedOn = source.indexOf(
      'forkPostedFromMs: forkPostedFromMs,',
      posted,
    );
    final int attached = source.indexOf('await _attachAndroidReply(', posted);

    expect(taken, isNonNegative, reason: 'the time is taken');
    expect(posted, greaterThan(taken), reason: 'before the post');
    expect(attached, greaterThan(posted));
    expect(handedOn, greaterThan(attached), reason: 'and handed to the attach');
    expect(
      source.indexOf(
        'forkPostedFromMs: forkPostedFromMs,',
        source.indexOf('await attachAndroidNotificationReply('),
      ),
      isNonNegative,
      reason: '_attachAndroidReply passes it to the bridge',
    );
  });
}
