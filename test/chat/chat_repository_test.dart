import 'package:flutter_test/flutter_test.dart';
import 'package:jugnu/features/chat/services/chat_repository.dart';

void main() {
  group('ChatRepository.validateMessageText', () {
    test('accepts a normal message', () {
      expect(ChatRepository.validateMessageText('hello room'), isNull);
    });

    test('rejects empty and whitespace-only messages', () {
      expect(ChatRepository.validateMessageText(''), isNotNull);
      expect(ChatRepository.validateMessageText('   \n'), isNotNull);
    });

    test('rejects messages over the 1000 char limit', () {
      final long = 'a' * (ChatRepository.maxMessageLength + 1);
      expect(ChatRepository.validateMessageText(long), isNotNull);
    });

    test('accepts exactly 1000 characters', () {
      final exact = 'a' * ChatRepository.maxMessageLength;
      expect(ChatRepository.validateMessageText(exact), isNull);
    });

    test('page size is 15', () {
      expect(ChatRepository.pageSize, 15);
    });
  });
}
