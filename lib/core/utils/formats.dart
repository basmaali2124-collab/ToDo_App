import 'package:intl/intl.dart';

abstract class AppFormats {
  static final dayMonth = DateFormat('dd MMM');
  static final date = DateFormat('dd MMM yyyy');
  static final time = DateFormat('hh:mm a');
}