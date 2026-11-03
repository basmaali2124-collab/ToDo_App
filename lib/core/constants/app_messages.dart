abstract class AppMessages {
  static const taskAdded = 'Task added';
  static const taskUpdated = 'Task updated';
  static const taskDeleted = 'Task deleted';
  static const finishSubtasks = 'Finish all subtasks first';
  static const genericError = 'Something went wrong, please try again';

  static String tasksAdded(int count) => '$count tasks added';

  static String partiallyAdded(int added, int skipped) =>
      '$added added, $skipped skipped (time already passed)';

  static const analyzeFailed = 'Could not analyze the text, try again';
  static const timePassed = 'That time has already passed, try again';
  static const nothingHeard = "Didn't hear anything, hold the button and speak";
  static const speechUnavailable = 'Speech not available';

  static const aiNotConfigured = 'AI is not configured';
  static const aiInvalidKey = 'AI key is invalid (401)';
  static const aiNoCredits = 'AI account is out of credits (402)';
  static const aiBusy = 'AI is busy (429), try again in a moment';
  static const offline = 'No internet connection';

  static String? speechError(String? code) => switch (code) {
        null => null,
        'error_no_match' ||
        'error_speech_timeout' =>
          "Didn't hear anything, try again",
        'error_permission' => 'Microphone permission is required',
        'error_language_not_supported' ||
        'error_language_unavailable' =>
          'Arabic speech recognition is not available on this device',
        'error_network' ||
        'error_network_timeout' =>
          'Speech recognition needs an internet connection',
        _ => 'Speech recognition failed ($code)',
      };
}