import 'package:example/docs/docs.dart';
import 'package:example/docs/examples/chat_list/chat_list_assistant.dart';
import 'package:example/docs/examples/chat_list/chat_list_basic.dart';
import 'package:example/docs/examples/chat_list/chat_list_history.dart';
import 'package:example/docs/examples/chat_list/chat_list_stream.dart';

final chatListDoc = ComponentDoc(
  slug: 'chat_list',
  title: 'Chat List',
  description:
      'A conversation as a lazily built list of messages, anchored to the '
      'newest. `UnaChatList` is generic over your message type and '
      'controlled by its parent. Give it the messages, oldest first, an '
      '`idOf` and an `itemBuilder`. It animates what is added, removed or '
      'resized, keeps the end in view while the reader is there, and holds '
      'the view still once they have scrolled away. It goes to any message, '
      'however long the conversation, without building the ones between.',
  examples: [
    ComponentExample(
      id: 'chat_list_basic',
      title: 'Messages arriving',
      description:
          'A new message opens its height on a spring, so the ones above '
          'glide up, while it grows out of the corner its tail is in. '
          '`directionOf` says which side that is. `sameGroup` sets a run '
          'of one sender tighter, and `item.isLastInGroup` tells the '
          'builder which bubble keeps the tail. A reply that starts as a '
          '`UnaTypingIndicator` and becomes text keeps its id, so it is one '
          'bubble changing size, not two messages.',
      minPreviewHeight: 440,
      builder: (_) => const ChatListBasicExample(),
    ),
    ComponentExample(
      id: 'chat_list_stream',
      title: 'Following a streamed reply',
      description:
          'While the reader is within `UnaChatListTheme.followDistance` of '
          'the end, the list follows content that grows. Scroll back while '
          'the reply is still being written and the view holds exactly '
          'where it is. A `UnaChatListController` reports `atEnd` and '
          '`unseenCount` and scrolls back with `scrollToEnd`, which is what '
          'the round button does; pass `showJumpToLatest: false` to hide it '
          'or a `jumpToLatestBuilder` for your own.',
      minPreviewHeight: 440,
      builder: (_) => const ChatListStreamExample(),
    ),
    ComponentExample(
      id: 'chat_list_assistant',
      title: 'An assistant',
      description:
          'The question just asked is the `pinnedId`: it glides to the top '
          'of the view and stays there while the answer streams in below '
          'it, a `UnaMarkdown` (from `una_markdown`) that is still '
          '`streaming`. Once the answer '
          'is taller than the view the list follows its end; a scroll by '
          'the reader lets go of the pin. A `UnaMarkdownSelectionArea` '
          'around the list lets a selection run across the answers.',
      minPreviewHeight: 480,
      builder: (_) => const ChatListAssistantExample(),
    ),
    ComponentExample(
      id: 'chat_list_history',
      title: 'A long history',
      description:
          '`onStartReached` asks for an older page as the reader nears the '
          'oldest message loaded, once for each length of the list; added '
          'at the start, the page appears without moving the view by a '
          'pixel. `UnaChatListController.scrollTo` goes to any message that '
          'is loaded, at an `alignment` between the top and the bottom of '
          'the view, skipping most of the way without building what it '
          'passes. `initialId` opens the list on a message instead of the '
          'newest.',
      minPreviewHeight: 440,
      builder: (_) => const ChatListHistoryExample(),
    ),
  ],
);
