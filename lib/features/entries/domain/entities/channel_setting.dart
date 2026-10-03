/// A payment channel and whether the vendor hides it (the platform's channels and the vendor's own).
class ChannelSetting {
  const ChannelSetting({
    required this.id,
    required this.label,
    required this.isGlobal,
    required this.hidden,
  });

  final String id;
  final String label;
  final bool isGlobal;
  final bool hidden;
}
