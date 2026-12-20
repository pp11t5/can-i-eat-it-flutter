import 'package:flutter_test/flutter_test.dart';

import 'package:can_i_eat_it/features/feedback/domain/entities/feedback.dart';

void main() {
  group('isValidFeedbackEmail', () {
    for (final email in [
      'me@example.com',
      'first.last+tag@mail.example.co.kr',
      'a_b-c@my-site.io',
    ]) {
      test('허용: $email', () => expect(isValidFeedbackEmail(email), isTrue));
    }

    for (final email in [
      'not-an-email',
      'me@example',
      'me@example..com',
      'me..you@example.com',
      '.me@example.com',
      'me.@example.com',
      'me@-example.com',
      'me@example.com.',
      'me @example.com',
      'me@you@example.com',
    ]) {
      test('거절: $email', () => expect(isValidFeedbackEmail(email), isFalse));
    }

    test('254자까지만 허용한다', () {
      String ofLength(int length) =>
          'me@${'a' * (length - 'me@.com'.length)}.com';

      expect(isValidFeedbackEmail(ofLength(254)), isTrue);
      expect(isValidFeedbackEmail(ofLength(255)), isFalse);
    });
  });
}
