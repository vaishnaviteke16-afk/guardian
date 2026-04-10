import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'scan_pay_controller.dart';
import 'voice_service.dart';

class ScanPaySimulationScreen extends StatefulWidget {
  const ScanPaySimulationScreen({super.key});

  @override
  State<ScanPaySimulationScreen> createState() => _ScanPaySimulationScreenState();
}

class _ScanPaySimulationScreenState extends State<ScanPaySimulationScreen> {
  final ScanPayController _controller = ScanPayController();
  // Using VoiceService static
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();

  int _lastSpokenStep = -1;
  String _lastSpokenText = '';
  bool _scanCaptured = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onStateChanged);
    _initTts();
  }

  Future<void> _initTts() async {
    _speakCurrentStep();
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChanged);
    _controller.dispose();
    _scannerController.dispose();
    _amountController.dispose();
    _pinController.dispose();
    VoiceService.stop();
    super.dispose();
  }

  void _onStateChanged() {
    _speakCurrentStep();
    if (_controller.isCompleted && _controller.isSafeScenario) {
      HapticFeedback.lightImpact(); // Success haptics
      VoiceService.speak('Payment Successful. Always confirm that the payment is transferred to the intended person before leaving the screen.');
    } else if (_controller.isCompleted && _controller.isFraudScenario) {
      VoiceService.speak(
        _controller.didProceedInFraud
            ? 'You might have been scammed. Always verify before paying.'
            : 'Great choice. You avoided a suspicious payment request.',
      );
    }
  }

  void _speakCurrentStep() {
    if (_controller.isCompleted) return;
    final step = _controller.currentStep;
    if (_lastSpokenStep == _controller.stepIndex &&
        _lastSpokenText == step.voiceText) {
      return;
    }
    _lastSpokenStep = _controller.stepIndex;
    _lastSpokenText = step.voiceText;
    VoiceService.speak(step.voiceText);
  }

  void _wrongStep() {
    _controller.markWrongAction();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('This is not the correct step. Try again.')),
    );
  }

  Future<void> _tapTarget(String id, Future<void> Function() action) async {
    if (!_controller.isCorrectTarget(id)) {
      _wrongStep();
      return;
    }
    await action();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_scanCaptured || !_controller.isOnScanStep) return;
    if (capture.barcodes.isEmpty) return;
    final raw = capture.barcodes.first.rawValue;
    if (raw == null || raw.trim().isEmpty) return;

    _scanCaptured = true;
    await HapticFeedback.mediumImpact();
    _controller.handleQrDetected(raw.trim());
    await _scannerController.stop();
  }

  Future<void> _confirmMerchant() async {
    await _tapTarget('merchant_panel', () async {
      if (_controller.isSafeScenario && !_controller.fraudWarningShown) {
        _controller.markFraudWarningShown();
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Fraud Warning'),
            content: const Text(
              'Fake QR codes can redirect your payment to scammers. Always verify the merchant before paying.',
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Understood'),
              ),
            ],
          ),
        );
      }
      _controller.completeCurrentStep();
    });
  }

  Future<void> _onProceed() async {
    await _tapTarget('proceed_button', () async {
      if (_amountController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter an amount.')),
        );
        return;
      }
      _controller.completeCurrentStep();
    });
  }

  Future<void> _onPinPay() async {
    await _tapTarget('pin_pad', () async {
      if (_pinController.text.trim().length != 4) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter 4-digit UPI PIN (simulation).')),
        );
        return;
      }
      _controller.completeCurrentStep();
    });
  }

  Future<void> _fraudDecision(bool proceed) async {
    await _tapTarget('fraud_choice', () async {
      if (proceed) {
        _controller.completeFraudProceeded();
      } else {
        _controller.completeFraudAvoided();
      }
    });
  }

  void _scanAgain() {
    _amountController.clear();
    _pinController.clear();
    _lastSpokenStep = -1;
    _lastSpokenText = '';
    _scanCaptured = false;
    _controller.setScenario(_controller.scenario);
    _scannerController.start();
    _speakCurrentStep();
  }

  void _switchScenario(ScanPayScenario scenario) {
    _amountController.clear();
    _pinController.clear();
    _lastSpokenStep = -1;
    _lastSpokenText = '';
    _scanCaptured = false;
    _controller.setScenario(scenario);
    _scannerController.start();
    _speakCurrentStep();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFF0B1120),
          appBar: AppBar(
            backgroundColor: const Color(0xFF111827),
            foregroundColor: Colors.white,
            title: const Text('Scan & Pay Simulation'),
            actions: [
              IconButton(
                onPressed: _scanAgain,
                icon: const Icon(Icons.replay),
                tooltip: 'Scan Again',
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                _topProgress(),
                _scenarioSelector(),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 320),
                    child: _controller.isCompleted
                        ? _resultScreen()
                        : _simulationBody(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _topProgress() {
    return Container(
      width: double.infinity,
      color: const Color(0xFF111827),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _controller.progressText,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              minHeight: 8,
              value: _controller.progressValue,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF22D3EE)),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _controller.currentStep.instruction,
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _scenarioSelector() {
    return Container(
      color: const Color(0xFF0F172A),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: _scenarioChip(
              label: 'Safe QR Scenario',
              active: _controller.isSafeScenario,
              onTap: () => _switchScenario(ScanPayScenario.safe),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _scenarioChip(
              label: 'Fake QR Scenario',
              active: _controller.isFraudScenario,
              onTap: () => _switchScenario(ScanPayScenario.fraud),
            ),
          ),
        ],
      ),
    );
  }

  Widget _scenarioChip({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: active ? const Color(0xFF1D4ED8) : const Color(0xFF1E293B),
          border: Border.all(
            color: active ? const Color(0xFF93C5FD) : const Color(0xFF334155),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _simulationBody() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _highlightTarget(id: 'simulate_scan', child: _scannerCard()),
        const SizedBox(height: 14),
        if (_controller.showMerchantPanel)
          _highlightTarget(id: 'merchant_panel', child: _merchantPanel()),
        const SizedBox(height: 14),
        if (_controller.showAmountSection)
          _highlightTarget(
            id: 'amount_input',
            extraTargetId: 'proceed_button', // Fix: allow interaction during proceed step
            child: _amountPanel(),
          ),
        const SizedBox(height: 14),
        if (_controller.showPinSection)
          _highlightTarget(id: 'pin_pad', child: _pinPanel()),
        if (_controller.showFraudChoice) ...[
          const SizedBox(height: 14),
          _highlightTarget(id: 'fraud_choice', child: _fraudPanel()),
        ],
      ],
    );
  }

  Widget _scannerCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Scanner',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            height: 300,
            decoration: BoxDecoration(
              color: const Color(0xFF020617),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AbsorbPointer(
                    absorbing: !_controller.isOnScanStep,
                    child: MobileScanner(
                      controller: _scannerController,
                      onDetect: _onDetect,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                IgnorePointer(
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFF22D3EE),
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const Positioned(
                  bottom: 14,
                  left: 14,
                  right: 14,
                  child: Text(
                    'Align the QR code within the frame to scan',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _merchantPanel() {
    final isFraud = _controller.isFraudScenario;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _panelDecoration(
        borderColor: isFraud ? const Color(0xFFF59E0B) : const Color(0xFF334155),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isFraud ? Icons.warning_amber_rounded : Icons.storefront,
                color: isFraud ? const Color(0xFFF59E0B) : const Color(0xFF93C5FD),
              ),
              const SizedBox(width: 8),
              Text(
                isFraud ? 'Suspicious Merchant Details' : 'Merchant Details',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Merchant Name: ${_controller.merchantName}',
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text('UPI ID: ${_controller.upiId}', style: const TextStyle(color: Colors.white)),
          if (isFraud) ...[
            const SizedBox(height: 8),
            const Text(
              'Expected shop: ABC Store (mismatch detected)',
              style: TextStyle(color: Color(0xFFFDE68A), fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'This QR code looks suspicious. Do you want to proceed?',
              style: TextStyle(color: Color(0xFFFCA5A5)),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _confirmMerchant,
              child: Text(isFraud ? 'Review Warning' : 'Looks Good, Continue'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _amountPanel() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Enter Amount Carefully',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Amount',
              hintStyle: const TextStyle(color: Colors.white60),
              prefixText: 'Rs ',
              prefixStyle: const TextStyle(color: Colors.white),
              filled: true,
              fillColor: const Color(0xFF111827),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onTap: () {
              if (!_controller.isCorrectTarget('amount_input')) _wrongStep();
            },
            onChanged: (_) {
              if (_controller.isCorrectTarget('amount_input')) {
                _controller.completeCurrentStep();
              }
            },
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: _onProceed, child: const Text('Proceed')),
          ),
        ],
      ),
    );
  }

  Widget _pinPanel() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Enter UPI PIN',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'Never share your UPI PIN with anyone',
            style: TextStyle(color: Color(0xFFFCA5A5)),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _pinController,
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 4,
            style: const TextStyle(color: Colors.white, letterSpacing: 8),
            decoration: InputDecoration(
              counterText: '',
              hintText: '****',
              hintStyle: const TextStyle(color: Colors.white60, letterSpacing: 8),
              filled: true,
              fillColor: const Color(0xFF111827),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: _onPinPay, child: const Text('Pay Now')),
          ),
        ],
      ),
    );
  }

  Widget _fraudPanel() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _panelDecoration(borderColor: const Color(0xFFF59E0B)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Fraud Check',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'This QR code looks suspicious. Do you want to proceed?',
            style: TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _fraudDecision(false),
                  child: const Text('Cancel Payment'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: () => _fraudDecision(true),
                  child: const Text('Proceed Anyway'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _resultScreen() {
    if (_controller.isSafeScenario) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Opacity(
                      opacity: value.clamp(0.0, 1.0),
                      child: const Icon(
                        Icons.check_circle,
                        color: Color(0xFF22C55E),
                        size: 110,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Payment Successful',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Safety Score: ${_controller.score}',
                  style: const TextStyle(color: Color(0xFF22D3EE), fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: _scanAgain,
                icon: const Icon(Icons.replay),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1E293B),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                label: const Text('Back to Scanner'),
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _controller.didProceedInFraud ? Icons.error : Icons.verified_user,
              color: _controller.didProceedInFraud
                  ? const Color(0xFFF97316)
                  : const Color(0xFF22C55E),
              size: 90,
            ),
            const SizedBox(height: 12),
            Text(
              _controller.didProceedInFraud
                  ? 'You might have been scammed. Always verify before paying.'
                  : 'Great! You avoided a suspicious QR payment.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Safety Score: ${_controller.score}',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _scanAgain,
              icon: const Icon(Icons.replay),
              label: const Text('Scan Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _highlightTarget({
    required String id,
    String? extraTargetId,
    required Widget child,
  }) {
    final active = _controller.currentStep.targetId == id ||
        (extraTargetId != null && _controller.currentStep.targetId == extraTargetId);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: active
            ? const [
                BoxShadow(
                  color: Color(0x8022D3EE),
                  blurRadius: 18,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: IgnorePointer(
        ignoring: !active && id != 'simulate_scan',
        child: child,
      ),
    );
  }

  BoxDecoration _panelDecoration({Color borderColor = const Color(0xFF334155)}) {
    return BoxDecoration(
      color: const Color(0xFF0F172A),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: borderColor),
    );
  }
}
