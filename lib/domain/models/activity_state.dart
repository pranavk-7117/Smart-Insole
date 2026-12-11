import '../../core/constants.dart';

enum ActivityState {
  rest(0, 'Rest', InsoleConstants.gainRest),
  stand(1, 'Stand', InsoleConstants.gainStand),
  walk(2, 'Walk', InsoleConstants.gainWalk);

  const ActivityState(this.code, this.label, this.gainG);

  final int code;
  final String label;
  final double gainG;

  static ActivityState fromCode(int code) {
    switch (code) {
      case 0:
        return ActivityState.rest;
      case 1:
        return ActivityState.stand;
      case 2:
        return ActivityState.walk;
      default:
        return ActivityState.rest;
    }
  }
}
