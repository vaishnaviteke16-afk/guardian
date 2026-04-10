import 'package:flutter/foundation.dart';

import 'step_model.dart';

enum ScanPayScenario { safe, fraud }

class ScanPayController extends ChangeNotifier {
  ScanPayScenario _scenario = ScanPayScenario.safe;
  int _stepIndex = 0;
  bool _fraudWarningShown = false;
  bool _isCompleted = false;
  bool _didProceedInFraud = false;
  int _score = 100;

  static const String safeMerchant = 'ABC Store';
  static const String safeUpi = 'abcstore@upi';
  static const String fraudMerchant = 'QXZP-8K91';
  static const String fraudUpi = 'quickdeal-prize@upi';

  final List<SimulationStep> _safeSteps = const [
    SimulationStep(
      instruction: 'Align the QR code within the frame to scan',
      targetId: 'simulate_scan',
      voiceText: 'Align the QR code within the frame to scan.',
    ),
    SimulationStep(
      instruction: 'Always check the merchant name before proceeding',
      targetId: 'merchant_panel',
      voiceText: 'Always check the merchant name before proceeding.',
    ),
    SimulationStep(
      instruction: 'Enter the amount carefully',
      targetId: 'amount_input',
      voiceText: 'Enter the amount carefully.',
    ),
    SimulationStep(
      instruction: 'Tap proceed after verifying all details',
      targetId: 'proceed_button',
      voiceText: 'Tap proceed after verifying all details.',
    ),
    SimulationStep(
      instruction: 'Enter your UPI PIN to complete payment',
      targetId: 'pin_pad',
      voiceText:
          'Enter your UPI PIN to complete payment. Never share your UPI PIN with anyone.',
    ),
  ];

  final List<SimulationStep> _fraudSteps = const [
    SimulationStep(
      instruction: 'Align the QR code within the frame to scan',
      targetId: 'simulate_scan',
      voiceText: 'Align the QR code within the frame to scan.',
    ),
    SimulationStep(
      instruction: 'Verify merchant details. This one looks suspicious.',
      targetId: 'merchant_panel',
      voiceText:
          'Verify merchant details. This one looks suspicious. Compare it with expected shop details.',
    ),
    SimulationStep(
      instruction: 'Choose safely: avoid paying suspicious QR codes',
      targetId: 'fraud_choice',
      voiceText: 'This QR code looks suspicious. Choose a safe action.',
    ),
  ];

  ScanPayScenario get scenario => _scenario;
  int get stepIndex => _stepIndex;
  bool get fraudWarningShown => _fraudWarningShown;
  bool get isCompleted => _isCompleted;
  bool get didProceedInFraud => _didProceedInFraud;
  int get score => _score.clamp(0, 100);

  bool get isSafeScenario => _scenario == ScanPayScenario.safe;
  bool get isFraudScenario => _scenario == ScanPayScenario.fraud;

  List<SimulationStep> get steps =>
      isSafeScenario ? _safeSteps : _fraudSteps;
  SimulationStep get currentStep => steps[_stepIndex];

  String get merchantName => isSafeScenario ? safeMerchant : fraudMerchant;
  String get upiId => isSafeScenario ? safeUpi : fraudUpi;

  String get progressText => 'Step ${_stepIndex + 1} of ${steps.length}';
  double get progressValue => (_stepIndex + 1) / steps.length;

  bool get showMerchantPanel => _stepIndex >= 1;
  bool get showAmountSection => isSafeScenario && _stepIndex >= 2;
  bool get showPinSection => isSafeScenario && _stepIndex >= 4;
  bool get showFraudChoice => isFraudScenario && _stepIndex >= 2;
  bool get isOnScanStep => !_isCompleted && currentStep.targetId == 'simulate_scan';

  void setScenario(ScanPayScenario value) {
    _scenario = value;
    _stepIndex = 0;
    _fraudWarningShown = false;
    _isCompleted = false;
    _didProceedInFraud = false;
    _score = 100;
    notifyListeners();
  }

  /// Called after a real QR is detected from camera stream.
  /// This simulator classifies the payload into safe/fraud learning paths.
  bool handleQrDetected(String rawValue) {
    if (!isOnScanStep) return false;

    final value = rawValue.toLowerCase();
    final looksSafe = value.contains(safeUpi.toLowerCase()) ||
        value.contains(safeMerchant.toLowerCase()) ||
        value.contains('upi://pay');

    _scenario = looksSafe ? ScanPayScenario.safe : ScanPayScenario.fraud;
    completeCurrentStep();
    return true;
  }

  bool isCorrectTarget(String targetId) =>
      !_isCompleted && currentStep.targetId == targetId;

  void completeCurrentStep() {
    if (_isCompleted) return;
    if (_stepIndex < steps.length - 1) {
      _stepIndex += 1;
      notifyListeners();
      return;
    }
    _isCompleted = true;
    notifyListeners();
  }

  void markFraudWarningShown() {
    if (_fraudWarningShown) return;
    _fraudWarningShown = true;
    notifyListeners();
  }

  void markWrongAction() {
    _score -= 10;
    notifyListeners();
  }

  void completeFraudAvoided() {
    _didProceedInFraud = false;
    _isCompleted = true;
    _score += 10;
    notifyListeners();
  }

  void completeFraudProceeded() {
    _didProceedInFraud = true;
    _isCompleted = true;
    _score -= 40;
    notifyListeners();
  }
}
