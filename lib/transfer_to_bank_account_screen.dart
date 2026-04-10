import 'package:flutter/material.dart';
import 'main.dart'; // To reuse SimpleHeaderScaffold, blurOrb, etc.
import 'voice_service.dart';

class TransferToBankAccountScreen extends StatefulWidget {
  const TransferToBankAccountScreen({super.key});

  @override
  State<TransferToBankAccountScreen> createState() => _TransferToBankAccountScreenState();
}

class _TransferToBankAccountScreenState extends State<TransferToBankAccountScreen> {
  // Using VoiceService static
  final Set<String> _spokenFields = {};
  
  // Controllers
  final _nameController = TextEditingController();
  final _accountController = TextEditingController();
  final _confirmAccountController = TextEditingController();
  final _ifscController = TextEditingController();
  final _amountController = TextEditingController();
  
  // Focus Nodes
  final _nameFocus = FocusNode();
  final _accountFocus = FocusNode();
  final _confirmAccountFocus = FocusNode();
  final _ifscFocus = FocusNode();
  final _amountFocus = FocusNode();
  
  String? _transferType;

  @override
  void initState() {
    super.initState();
    
    // Add listeners for focus nodes to trigger voice assistant
    _nameFocus.addListener(() => _onFocusChange('name', _nameFocus, 'Enter the name of the person who owns the bank account. Make sure it matches bank records.'));
    _accountFocus.addListener(() => _onFocusChange('account', _accountFocus, 'Account number is a unique number used to identify a bank account. Always double-check before sending money.'));
    _confirmAccountFocus.addListener(() => _onFocusChange('confirm', _confirmAccountFocus, 'Re-enter the account number to ensure accuracy. One wrong digit can send money to the wrong account.'));
    _ifscFocus.addListener(() => _onFocusChange('ifsc', _ifscFocus, 'IFSC code is an 11-character code that identifies the bank branch for money transfer.'));
    _amountFocus.addListener(() => _onFocusChange('amount', _amountFocus, 'Enter the amount you want to transfer. Always verify before confirming.'));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _accountController.dispose();
    _confirmAccountController.dispose();
    _ifscController.dispose();
    _amountController.dispose();
    _nameFocus.dispose();
    _accountFocus.dispose();
    _confirmAccountFocus.dispose();
    _ifscFocus.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  void _onFocusChange(String fieldKey, FocusNode node, String text) {
    if (node.hasFocus && !_spokenFields.contains(fieldKey)) {
      _spokenFields.add(fieldKey);
      VoiceService.speak(text);
    }
  }

  void _speak(String text) {
    VoiceService.speak(text);
  }

  // YONO Style Colors
  static const yonoBlue = Color(0xFF19227D);
  static const yonoLightBlue = Color(0xFFE3F2FD);

  @override
  Widget build(BuildContext context) {
    return SimpleHeaderScaffold(
      title: 'Transfer to Bank Account',
      body: Stack(
        children: [
          Positioned(
            right: -20,
            top: 40,
            child: blurOrb(yonoLightBlue, 180),
          ),
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader('Beneficiary Details'),
                _buildCard([
                  _buildTextField(
                    controller: _nameController,
                    focusNode: _nameFocus,
                    label: 'Account Holder Name',
                    icon: Icons.person_outline,
                    hint: 'Enter Full Name',
                  ),
                  _buildTextField(
                    controller: _accountController,
                    focusNode: _accountFocus,
                    label: 'Account Number',
                    icon: Icons.account_balance_wallet_outlined,
                    hint: 'Enter Account Number',
                    keyboardType: TextInputType.number,
                  ),
                  _buildTextField(
                    controller: _confirmAccountController,
                    focusNode: _confirmAccountFocus,
                    label: 'Confirm Account Number',
                    icon: Icons.check_circle_outline,
                    hint: 'Re-enter Account Number',
                    keyboardType: TextInputType.number,
                  ),
                  _buildTextField(
                    controller: _ifscController,
                    focusNode: _ifscFocus,
                    label: 'IFSC Code',
                    icon: Icons.location_on_outlined,
                    hint: '11-character code (e.g. SBIN0001234)',
                  ),
                ]),
                const SizedBox(height: 20),
                _buildSectionHeader('Transfer Details'),
                _buildCard([
                  _buildTextField(
                    controller: _amountController,
                    focusNode: _amountFocus,
                    label: 'Amount',
                    icon: Icons.currency_rupee,
                    hint: 'Enter Amount',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  _buildDropdown(),
                ]),
                const SizedBox(height: 30),
                _buildSmartLearningSection(),
                const SizedBox(height: 30),
                _buildConfirmButton(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: yonoBlue,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required IconData icon,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                   // Manual trigger for voice
                   if (label.contains('Name')) _speak('Enter the name of the person who owns the bank account. Make sure it matches bank records.');
                   if (label.contains('Confirm')) _speak('Re-enter the account number to ensure accuracy. One wrong digit can send money to the wrong account.');
                   else if (label.contains('Number')) _speak('Account number is a unique number used to identify a bank account. Always double-check before sending money.');
                   if (label.contains('IFSC')) _speak('IFSC code is an 11-character code that identifies the bank branch for money transfer.');
                   if (label.contains('Amount')) _speak('Enter the amount you want to transfer. Always verify before confirming.');
                },
                child: const Icon(Icons.volume_up, size: 18, color: yonoBlue),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.normal, fontSize: 16),
              prefixIcon: Icon(icon, color: yonoBlue),
              filled: true,
              fillColor: Colors.grey.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: yonoBlue, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Text(
              'Transfer Type',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.volume_up, size: 18, color: yonoBlue),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _transferType,
              hint: const Text('Select Transfer Type'),
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down, color: yonoBlue),
              items: ['NEFT', 'IMPS', 'UPI'].map((String type) {
                return DropdownMenuItem<String>(
                  value: type,
                  child: Text(type, style: const TextStyle(fontWeight: FontWeight.bold)),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _transferType = newValue;
                });
                if (newValue == 'NEFT') {
                  _speak('NEFT means National Electronic Funds Transfer. It processes payments in batches.');
                } else if (newValue == 'IMPS') {
                  _speak('IMPS means Immediate Payment Service. It allows instant 24/7 transfers.');
                } else if (newValue == 'UPI') {
                  _speak('UPI is a real-time payment system used for instant transfers using mobile apps.');
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSmartLearningSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9C4), // Light Amber
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb_outline, color: Colors.amber, size: 28),
              SizedBox(width: 10),
              Text(
                'Did You Know?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildTip('Always verify beneficiary details before transferring money.'),
          _buildTip('IMPS transfers cannot always be reversed.'),
          _buildTip('Never trust unknown payment requests.'),
        ],
      ),
    );
  }

  Widget _buildTip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => _speak(text),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.arrow_right, color: Colors.amber),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
            ),
            const Icon(Icons.volume_up, size: 16, color: yonoBlue),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmButton() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: () {
          // Simulation success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.green,
              content: Text('Simulation: Transfer initiated successfully!'),
            ),
          );
        },
        style: FilledButton.styleFrom(
          backgroundColor: yonoBlue,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text(
          'Next',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }
}
