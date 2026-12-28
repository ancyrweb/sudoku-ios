import Foundation

extension Duration {
  /// How to show this time spent: minutes and seconds, with hours from one hour on.
  var clockFormat: Duration.TimeFormatStyle {
    self < .seconds(3600) ? .time(pattern: .minuteSecond) : .time(pattern: .hourMinuteSecond)
  }
}
