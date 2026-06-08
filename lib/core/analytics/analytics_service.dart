abstract class AnalyticsService {
  void logEvent(String name, Map<String, Object?> params);
}

class AnalyticsEvent {
  final String name;
  final Map<String, Object?> params;

  const AnalyticsEvent({required this.name, required this.params});
}

class MemoryAnalyticsService implements AnalyticsService {
  final List<AnalyticsEvent> events = <AnalyticsEvent>[];

  @override
  void logEvent(String name, Map<String, Object?> params) {
    events.add(
      AnalyticsEvent(name: name, params: Map<String, Object?>.from(params)),
    );
  }
}
