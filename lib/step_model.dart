class SimulationStep {
  final String instruction;
  final String targetId;
  final String voiceText;

  const SimulationStep({
    required this.instruction,
    required this.targetId,
    required this.voiceText,
  });
}
