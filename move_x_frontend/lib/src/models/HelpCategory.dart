class HelpCategory {
  final String id;
  final String title;
  final String icon;
  final List<HelpTopic> topics;

  HelpCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.topics,
  });
}

class HelpTopic {
  final String id;
  final String title;
  final String? description;
  final String? action; // For special actions like loading trip history

  HelpTopic({
    required this.id,
    required this.title,
    this.description,
    this.action,
  });
}