import 'dart:io';

import 'package:uplink_sdk/uplink_sdk.dart';

Future<void> main() async {
  final keys = Keys.fromHex(Platform.environment['UPLINK_KEY'] ?? '');
  final space = Space.fromLink(Platform.environment['UPLINK_SPACE'] ?? '');
  final hub = await Hub.connect('wss://satellite.im/hub', keys, 'acme-server');

  // #region open
  final chat = await SpaceChat.open(hub, space, 'Acme');
  // #endregion

  // #region history
  for (final m in chat.messages) {
    print('${m.name} ${m.text} ${DateTime.fromMillisecondsSinceEpoch(m.at)}');
  }
  // #endregion

  // #region events
  final listening = chat.events.listen((e) {
    switch (e) {
      case MessageEvent(:final message):
        print('${message.name}: ${message.text}');
      case EditedEvent(:final id, :final text):
        print('$id now says $text');
      case DeletedEvent(:final id):
        print('$id was taken away');
      case HelloEvent(:final person):
        print('${person.name} is here');
      case LeftEvent(:final id):
        print('$id left');
      case ReactionEvent(:final id, :final from, :final emoji, :final on):
        print('$from ${on ? 'reacted' : 'took back'} $emoji on $id');
      case RemovedEvent(:final banned):
        print(banned ? 'banned' : 'removed');
      case ChatClosed():
        print('the connection closed');
      default:
    }
  });
  // #endregion

  // #region send
  final hi = await chat.send('Hello, everyone');
  await chat.send('Hello to you', replyTo: hi.id);
  await chat.send('A thread under it', thread: hi.id);
  // #endregion

  // #region threads
  final post = await chat.send('Long BTC into the close.');
  final comment = await chat.send('In with you.', thread: post.id); // depth 1, a comment
  final reply = await chat.send('Where is your stop?', thread: comment.id); // depth 2, a reply
  final last = await chat.send('Under the 4h low.', thread: reply.id); // depth 3, the deepest
  print('${last.thread == post.id} ${last.parent == reply.id} ${last.depth}'); // true true 3
  try {
    await chat.send('One more', thread: last.id);
  } on ArgumentError catch (e) {
    print(e.message); // too deep: replies nest 3 levels at most
  }
  // #endregion

  // #region tree
  void show(ThreadNode n) {
    print('${'  ' * n.depth}${n.message?.text ?? '(deleted)'}');
    n.children.forEach(show);
  }

  final tree = chat.tree(post.id); // null where the post isn't here
  if (tree != null) show(tree);
  print(chat.children(comment.id).map((m) => m.text)); // what is right under the comment
  print('${chat.childCount(comment.id)} ${chat.replyCount(post.id)}'); // 1 3
  // #endregion

  // #region deleted
  chat.delete(comment.id);
  if (chat.childCount(comment.id) > 0) print('show a placeholder: its replies stay under it');
  // #endregion

  // #region reactions
  chat.react(post.id, '🔥');
  chat.react(post.id, '👍');
  chat.unreact(post.id, '👍');
  for (final r in chat.reactions(post.id)) {
    print('${r.emoji} ${r.count} ${r.by} ${r.mine}'); // 🔥 1 [your id] true
  }
  // #endregion

  // #region edit
  chat.edit(hi.id, 'Hello, everyone!');
  chat.delete(hi.id);
  // #endregion

  // #region typing
  chat.typing(true);
  // #endregion

  // #region people
  for (final p in chat.people) {
    print('${p.id} ${p.name} ${p.username ?? ''}');
  }
  // #endregion

  // #region close
  await listening.cancel();
  await chat.close();
  await hub.close();
  // #endregion
}
