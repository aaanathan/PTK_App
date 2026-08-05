import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:barcode/barcode.dart' as bc;
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/features/qrcode_tools/bloc/qrcode_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class QrCodeGeneratorScreen extends StatefulWidget {
  final int initialTab;
  const QrCodeGeneratorScreen({this.initialTab = 0, super.key});

  @override
  State<QrCodeGeneratorScreen> createState() => _QrCodeGeneratorScreenState();
}

class _QrCodeGeneratorScreenState extends State<QrCodeGeneratorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => QrCodeBloc(
        repository: context.read<PdfRepository>(),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('QR & Barcode Generator'),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(icon: Icon(Icons.qr_code_2_rounded), text: 'QR Code'),
              Tab(icon: Icon(Icons.line_weight_rounded), text: 'Barcode'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: const [
            _QrCodeTab(),
            _BarcodeTab(),
          ],
        ),
      ),
    );
  }
}

class _QrCodeTab extends StatefulWidget {
  const _QrCodeTab();

  @override
  State<_QrCodeTab> createState() => _QrCodeTabState();
}

class _QrCodeTabState extends State<_QrCodeTab> {
  final TextEditingController _textController = TextEditingController();

  String _selectedType = 'text';

  // WiFi controllers
  final TextEditingController _wifiSsidController = TextEditingController();
  final TextEditingController _wifiPasswordController = TextEditingController();
  String _wifiSecurity = 'WPA';

  // vCard controllers
  final TextEditingController _vcardFirstNameController = TextEditingController();
  final TextEditingController _vcardLastNameController = TextEditingController();
  final TextEditingController _vcardPhoneController = TextEditingController();
  final TextEditingController _vcardEmailController = TextEditingController();
  final TextEditingController _vcardCompanyController = TextEditingController();

  // Email controllers
  final TextEditingController _emailRecipientController = TextEditingController();
  final TextEditingController _emailSubjectController = TextEditingController();
  final TextEditingController _emailBodyController = TextEditingController();

  // SMS controllers
  final TextEditingController _smsPhoneController = TextEditingController();
  final TextEditingController _smsMessageController = TextEditingController();

  final List<int> _colorPresets = [
    0xFF6200EA, // Purple
    0xFF2196F3, // Blue
    0xFF009688, // Teal
    0xFF4CAF50, // Green
    0xFFF44336, // Red
    0xFF000000, // Black
    0xFFFFFFFF, // White
  ];

  @override
  void initState() {
    super.initState();
    _textController.addListener(_updateQrText);
    _wifiSsidController.addListener(_updateQrText);
    _wifiPasswordController.addListener(_updateQrText);
    _vcardFirstNameController.addListener(_updateQrText);
    _vcardLastNameController.addListener(_updateQrText);
    _vcardPhoneController.addListener(_updateQrText);
    _vcardEmailController.addListener(_updateQrText);
    _vcardCompanyController.addListener(_updateQrText);
    _emailRecipientController.addListener(_updateQrText);
    _emailSubjectController.addListener(_updateQrText);
    _emailBodyController.addListener(_updateQrText);
    _smsPhoneController.addListener(_updateQrText);
    _smsMessageController.addListener(_updateQrText);
  }

  @override
  void dispose() {
    _textController.dispose();
    _wifiSsidController.dispose();
    _wifiPasswordController.dispose();
    _vcardFirstNameController.dispose();
    _vcardLastNameController.dispose();
    _vcardPhoneController.dispose();
    _vcardEmailController.dispose();
    _vcardCompanyController.dispose();
    _emailRecipientController.dispose();
    _emailSubjectController.dispose();
    _emailBodyController.dispose();
    _smsPhoneController.dispose();
    _smsMessageController.dispose();
    super.dispose();
  }

  void _updateQrText() {
    String formatted = '';
    switch (_selectedType) {
      case 'text':
        formatted = _textController.text;
      case 'wifi':
        final ssid = _wifiSsidController.text;
        final pass = _wifiPasswordController.text;
        final escapedSsid = _escapeWifiString(ssid);
        final escapedPass = _escapeWifiString(pass);
        formatted = 'WIFI:S:$escapedSsid;T:$_wifiSecurity;P:$escapedPass;;';
      case 'vcard':
        final first = _vcardFirstNameController.text;
        final last = _vcardLastNameController.text;
        final phone = _vcardPhoneController.text;
        final email = _vcardEmailController.text;
        final company = _vcardCompanyController.text;
        formatted = 'BEGIN:VCARD\n'
            'VERSION:3.0\n'
            'N:$last;$first;;;\n'
            'FN:$first $last\n'
            'ORG:$company\n'
            'TEL:$phone\n'
            'EMAIL:$email\n'
            'END:VCARD';
      case 'email':
        final recipient = _emailRecipientController.text;
        final subject = Uri.encodeComponent(_emailSubjectController.text);
        final body = Uri.encodeComponent(_emailBodyController.text);
        formatted = 'mailto:$recipient?subject=$subject&body=$body';
      case 'sms':
        final phone = _smsPhoneController.text;
        final msg = _smsMessageController.text;
        formatted = 'SMSTO:$phone:$msg';
    }
    context.read<QrCodeBloc>().add(QrTextChanged(formatted));
  }

  String _escapeWifiString(String s) {
    return s
        .replaceAll('\\', '\\\\')
        .replaceAll(';', '\\;')
        .replaceAll(':', '\\:')
        .replaceAll(',', '\\,');
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'wifi':
        return Icons.wifi_rounded;
      case 'vcard':
        return Icons.contact_page_rounded;
      case 'email':
        return Icons.email_rounded;
      case 'sms':
        return Icons.sms_rounded;
      case 'text':
      default:
        return Icons.link_rounded;
    }
  }

  Widget _buildInputFields(ThemeData theme) {
    switch (_selectedType) {
      case 'wifi':
        return Column(
          key: const ValueKey('wifi'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _wifiSsidController,
              decoration: InputDecoration(
                labelText: 'Network Name (SSID)',
                hintText: 'My Home WiFi',
                prefixIcon: const Icon(Icons.wifi_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _wifiPasswordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: '••••••••',
                prefixIcon: const Icon(Icons.lock_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _wifiSecurity,
              decoration: InputDecoration(
                labelText: 'Security Type',
                prefixIcon: const Icon(Icons.security_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: const [
                DropdownMenuItem(value: 'WPA', child: Text('WPA/WPA2/WPA3')),
                DropdownMenuItem(value: 'WEP', child: Text('WEP')),
                DropdownMenuItem(value: 'nopass', child: Text('No Password (Open)')),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _wifiSecurity = val;
                  });
                  _updateQrText();
                }
              },
            ),
          ],
        );
      case 'vcard':
        return Column(
          key: const ValueKey('vcard'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _vcardFirstNameController,
                    decoration: InputDecoration(
                      labelText: 'First Name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _vcardLastNameController,
                    decoration: InputDecoration(
                      labelText: 'Last Name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _vcardPhoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: const Icon(Icons.phone_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _vcardEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email Address',
                prefixIcon: const Icon(Icons.email_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _vcardCompanyController,
              decoration: InputDecoration(
                labelText: 'Organization / Company',
                prefixIcon: const Icon(Icons.business_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        );
      case 'email':
        return Column(
          key: const ValueKey('email'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _emailRecipientController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Recipient Email',
                hintText: 'someone@example.com',
                prefixIcon: const Icon(Icons.email_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailSubjectController,
              decoration: InputDecoration(
                labelText: 'Subject',
                hintText: 'Hello from PTK',
                prefixIcon: const Icon(Icons.title_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailBodyController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Message Body',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        );
      case 'sms':
        return Column(
          key: const ValueKey('sms'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _smsPhoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Recipient Phone Number',
                prefixIcon: const Icon(Icons.phone_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _smsMessageController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Message Text',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        );
      case 'text':
      default:
        return TextField(
          key: const ValueKey('text'),
          controller: _textController,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            labelText: 'Website URL or Text',
            hintText: 'https://www.example.com',
            prefixIcon: const Icon(Icons.link_rounded),
            suffixIcon: _textController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      _textController.clear();
                      context.read<QrCodeBloc>().add(const QrTextChanged(''));
                    },
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
    }
  }

  int _mapErrorLevel(String level) {
    switch (level) {
      case 'L':
        return QrErrorCorrectLevel.L;
      case 'Q':
        return QrErrorCorrectLevel.Q;
      case 'H':
        return QrErrorCorrectLevel.H;
      case 'M':
      default:
        return QrErrorCorrectLevel.M;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocConsumer<QrCodeBloc, QrCodeState>(
      listener: (context, state) {
        if (state.status == QrCodeStatus.success && state.outputPath.isNotEmpty) {
          ResultSheet.show(
            context,
            outputFiles: [File(state.outputPath)],
            subject: 'Generated QR Code',
          );
        } else if (state.status == QrCodeStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Generation failed'),
              backgroundColor: theme.colorScheme.error,
            ),
          );
        }
      },
      builder: (context, state) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Live Preview Panel (Glassmorphism inspired card)
              Container(
                height: 250,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03),
                  border: Border.all(
                    color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
                  ),
                  boxShadow: [
                    if (isDark)
                      BoxShadow(
                        color: Color(state.qrFgColor).withValues(alpha: 0.15),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                  ],
                ),
                child: Center(
                  child: Container(
                    padding: EdgeInsets.all(state.qrMargin * 4 + 8),
                    decoration: BoxDecoration(
                      color: Color(state.qrBgColor),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: SizedBox(
                      width: 150,
                      height: 150,
                      child: QrImageView(
                        data: state.qrText.isNotEmpty ? state.qrText : 'PrivacyToolKit',
                        version: QrVersions.auto,
                        errorCorrectionLevel: _mapErrorLevel(state.qrErrorLevel),
                        eyeStyle: QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: Color(state.qrFgColor),
                        ),
                        dataModuleStyle: QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: Color(state.qrFgColor),
                        ),
                        gapless: true,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Content Type Selector
              Text('Content Type', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: InputDecoration(
                  prefixIcon: Icon(_getTypeIcon(_selectedType)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'text', child: Text('Text / URL')),
                  DropdownMenuItem(value: 'wifi', child: Text('WiFi Network')),
                  DropdownMenuItem(value: 'vcard', child: Text('vCard Contact')),
                  DropdownMenuItem(value: 'email', child: Text('Email')),
                  DropdownMenuItem(value: 'sms', child: Text('SMS')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedType = val;
                    });
                    _updateQrText();
                  }
                },
              ),
              const SizedBox(height: 20),

              // Dynamic Input Fields based on Type
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _buildInputFields(theme),
              ),
              const SizedBox(height: 20),

              // 3. Foreground Color Presets
              Text('Foreground Color', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _colorPresets.length,
                  itemBuilder: (context, index) {
                    final colorVal = _colorPresets[index];
                    final isSelected = state.qrFgColor == colorVal;
                    return GestureDetector(
                      onTap: () {
                        context.read<QrCodeBloc>().add(QrColorsChanged(
                              fgColor: colorVal,
                              bgColor: state.qrBgColor,
                            ));
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(colorVal),
                          border: Border.all(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                color: colorVal == 0xFFFFFFFF
                                    ? Colors.black
                                    : Colors.white,
                                size: 20,
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // 4. Background Color Presets
              Text('Background Color', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _colorPresets.length,
                  itemBuilder: (context, index) {
                    final colorVal = _colorPresets[index];
                    final isSelected = state.qrBgColor == colorVal;
                    return GestureDetector(
                      onTap: () {
                        context.read<QrCodeBloc>().add(QrColorsChanged(
                              fgColor: state.qrFgColor,
                              bgColor: colorVal,
                            ));
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(colorVal),
                          border: Border.all(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                color: colorVal == 0xFFFFFFFF
                                    ? Colors.black
                                    : Colors.white,
                                size: 20,
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // 5. Error Correction Levels
              Text('Error Correction Level', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'L', label: Text('Low L')),
                  ButtonSegment(value: 'M', label: Text('Medium M')),
                  ButtonSegment(value: 'Q', label: Text('High Q')),
                  ButtonSegment(value: 'H', label: Text('Max H')),
                ],
                selected: {state.qrErrorLevel},
                onSelectionChanged: (val) {
                  context.read<QrCodeBloc>().add(QrErrorLevelChanged(val.first));
                },
              ),
              const SizedBox(height: 20),

              // 6. Margin slider
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Quiet Zone (Margin)', style: theme.textTheme.titleSmall),
                  Text('${state.qrMargin.toInt()}x', style: theme.textTheme.bodyMedium),
                ],
              ),
              Slider(
                value: state.qrMargin,
                min: 0,
                max: 8,
                divisions: 8,
                onChanged: (margin) {
                  context.read<QrCodeBloc>().add(QrMarginChanged(margin));
                },
              ),
              const SizedBox(height: 20),

              // 7. Resolution / Size Select
              Text('Resolution (Width & Height)', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              DropdownButtonFormField<double>(
                value: state.qrSize,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 200.0, child: Text('200 x 200 px (Web/Email)')),
                  DropdownMenuItem(value: 512.0, child: Text('512 x 512 px (Standard)')),
                  DropdownMenuItem(value: 1024.0, child: Text('1024 x 1024 px (Print)')),
                  DropdownMenuItem(value: 2048.0, child: Text('2048 x 2048 px (HD Print)')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    context.read<QrCodeBloc>().add(QrSizeChanged(val));
                  }
                },
              ),
              const SizedBox(height: 32),

              // 8. Generate Button
              FilledButton.icon(
                onPressed: state.status == QrCodeStatus.loading
                    ? null
                    : () {
                        context.read<QrCodeBloc>().add(const GenerateQrCodeImage());
                      },
                icon: state.status == QrCodeStatus.loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.save_rounded),
                label: const Text('Generate & Save QR Code'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BarcodeTab extends StatefulWidget {
  const _BarcodeTab();

  @override
  State<_BarcodeTab> createState() => _BarcodeTabState();
}

class _BarcodeTabState extends State<_BarcodeTab> {
  final TextEditingController _barcodeTextController = TextEditingController();

  final List<int> _colorPresets = [
    0xFF000000, // Black
    0xFFFFFFFF, // White
    0xFF6200EA, // Purple
    0xFF2196F3, // Blue
    0xFF009688, // Teal
    0xFF4CAF50, // Green
    0xFFF44336, // Red
  ];

  @override
  void dispose() {
    _barcodeTextController.dispose();
    super.dispose();
  }

  bc.Barcode _getBarcode(String type) {
    switch (type) {
      case 'Code39':
        return bc.Barcode.code39();
      case 'EAN13':
        return bc.Barcode.ean13();
      case 'EAN8':
        return bc.Barcode.ean8();
      case 'UPCA':
        return bc.Barcode.upcA();
      case 'ITF':
        return bc.Barcode.itf();
      case 'Code128':
      default:
        return bc.Barcode.code128();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocConsumer<QrCodeBloc, QrCodeState>(
      listener: (context, state) {
        if (state.status == QrCodeStatus.success && state.outputPath.isNotEmpty) {
          ResultSheet.show(
            context,
            outputFiles: [File(state.outputPath)],
            subject: 'Generated Barcode',
          );
        } else if (state.status == QrCodeStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Generation failed'),
              backgroundColor: theme.colorScheme.error,
            ),
          );
        }
      },
      builder: (context, state) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Live Preview Panel (Custom paint of Barcode elements)
              Container(
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03),
                  border: Border.all(
                    color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
                  ),
                  boxShadow: [
                    if (isDark)
                      BoxShadow(
                        color: Color(state.barcodeFgColor).withValues(alpha: 0.1),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                  ],
                ),
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Color(state.barcodeBgColor),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    width: double.infinity,
                    height: 110,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CustomPaint(
                        painter: _BarcodePainter(
                          data: state.barcodeText.isNotEmpty ? state.barcodeText : '12345678',
                          barcode: _getBarcode(state.barcodeType),
                          fgColor: Color(state.barcodeFgColor),
                          bgColor: Color(state.barcodeBgColor),
                          drawText: state.barcodeShowText,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 2. Input Field
              TextField(
                controller: _barcodeTextController,
                decoration: InputDecoration(
                  labelText: 'Barcode Data',
                  hintText: 'Digits or alphanumeric values',
                  prefixIcon: const Icon(Icons.badge_rounded),
                  suffixIcon: _barcodeTextController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _barcodeTextController.clear();
                            context.read<QrCodeBloc>().add(const BarcodeTextChanged(''));
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (text) {
                  context.read<QrCodeBloc>().add(BarcodeTextChanged(text));
                },
              ),
              const SizedBox(height: 20),

              // 3. Format/Type Dropdown
              Text('Barcode Format', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: state.barcodeType,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'Code128', child: Text('Code 128 (Standard)')),
                  DropdownMenuItem(value: 'Code39', child: Text('Code 39 (Alphanumeric)')),
                  DropdownMenuItem(value: 'EAN13', child: Text('EAN 13 (International Retail)')),
                  DropdownMenuItem(value: 'EAN8', child: Text('EAN 8 (Small Product)')),
                  DropdownMenuItem(value: 'UPCA', child: Text('UPC A (US Retail)')),
                  DropdownMenuItem(value: 'ITF', child: Text('ITF (Interleaved 2 of 5)')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    context.read<QrCodeBloc>().add(BarcodeTypeChanged(val));
                  }
                },
              ),
              const SizedBox(height: 20),

              // 4. Foreground Color Presets
              Text('Foreground Color', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _colorPresets.length,
                  itemBuilder: (context, index) {
                    final colorVal = _colorPresets[index];
                    final isSelected = state.barcodeFgColor == colorVal;
                    return GestureDetector(
                      onTap: () {
                        context.read<QrCodeBloc>().add(BarcodeColorsChanged(
                              fgColor: colorVal,
                              bgColor: state.barcodeBgColor,
                            ));
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(colorVal),
                          border: Border.all(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                color: colorVal == 0xFFFFFFFF
                                    ? Colors.black
                                    : Colors.white,
                                size: 20,
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // 5. Background Color Presets
              Text('Background Color', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _colorPresets.length,
                  itemBuilder: (context, index) {
                    final colorVal = _colorPresets[index];
                    final isSelected = state.barcodeBgColor == colorVal;
                    return GestureDetector(
                      onTap: () {
                        context.read<QrCodeBloc>().add(BarcodeColorsChanged(
                              fgColor: state.barcodeFgColor,
                              bgColor: colorVal,
                            ));
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(colorVal),
                          border: Border.all(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                color: colorVal == 0xFFFFFFFF
                                    ? Colors.black
                                    : Colors.white,
                                size: 20,
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // 6. Show Text Label toggle
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Show Raw Value Label'),
                subtitle: const Text('Prints text beneath the barcode stripes'),
                value: state.barcodeShowText,
                onChanged: (val) {
                  context.read<QrCodeBloc>().add(BarcodeShowTextToggled(val));
                },
              ),
              const SizedBox(height: 16),

              // 7. Width slider
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Output Width', style: theme.textTheme.titleSmall),
                  Text('${state.barcodeWidth.toInt()} px', style: theme.textTheme.bodyMedium),
                ],
              ),
              Slider(
                value: state.barcodeWidth,
                min: 200,
                max: 1200,
                divisions: 10,
                onChanged: (w) {
                  context.read<QrCodeBloc>().add(BarcodeDimensionsChanged(
                        width: w,
                        height: state.barcodeHeight,
                      ));
                },
              ),
              const SizedBox(height: 12),

              // 8. Height slider
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Output Height', style: theme.textTheme.titleSmall),
                  Text('${state.barcodeHeight.toInt()} px', style: theme.textTheme.bodyMedium),
                ],
              ),
              Slider(
                value: state.barcodeHeight,
                min: 50,
                max: 600,
                divisions: 11,
                onChanged: (h) {
                  context.read<QrCodeBloc>().add(BarcodeDimensionsChanged(
                        width: state.barcodeWidth,
                        height: h,
                      ));
                },
              ),
              const SizedBox(height: 32),

              // 9. Generate Button
              FilledButton.icon(
                onPressed: state.status == QrCodeStatus.loading
                    ? null
                    : () {
                        context.read<QrCodeBloc>().add(const GenerateBarcodeImage());
                      },
                icon: state.status == QrCodeStatus.loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.save_rounded),
                label: const Text('Generate & Save Barcode'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BarcodePainter extends CustomPainter {
  final String data;
  final bc.Barcode barcode;
  final Color fgColor;
  final Color bgColor;
  final bool drawText;

  _BarcodePainter({
    required this.data,
    required this.barcode,
    required this.fgColor,
    required this.bgColor,
    required this.drawText,
  });

  @override
  void paint(Canvas canvas, Size size) {
    try {
       // Paint background
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height),
        Paint()..color = bgColor,
      );

      final fontHeight = drawText ? (size.height * 0.15).clamp(10.0, 30.0) : null;
      final elements = barcode.make(
        data,
        width: size.width,
        height: size.height,
        drawText: drawText,
        fontHeight: fontHeight,
      );

      final barPaint = Paint()..color = fgColor;

      for (final element in elements) {
        if (element is bc.BarcodeBar) {
          if (element.black) {
            canvas.drawRect(
              Rect.fromLTWH(
                element.left,
                element.top,
                element.width,
                element.height,
              ),
              barPaint,
            );
          }
        } else if (element is bc.BarcodeText) {
          final tp = TextPainter(
            text: TextSpan(
              text: element.text,
              style: TextStyle(
                color: fgColor,
                fontSize: (element.height * 0.85).clamp(8.0, 72.0),
                fontWeight: FontWeight.bold,
              ),
            ),
            textDirection: TextDirection.ltr,
          );
          tp.layout();
          final tx = element.left + (element.width - tp.width) / 2;
          final ty = element.top + (element.height - tp.height) / 2;
          tp.paint(canvas, Offset(tx, ty));
        }
      }
    } catch (_) {
      // Draw error message placeholder if barcode validation fails for current symbology
      final tp = TextPainter(
        text: TextSpan(
          text: 'Invalid inputs for ${barcode.name}',
          style: const TextStyle(
            color: Colors.red,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      tp.paint(canvas, Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _BarcodePainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.barcode.name != barcode.name ||
        oldDelegate.fgColor != fgColor ||
        oldDelegate.bgColor != bgColor ||
        oldDelegate.drawText != drawText;
  }
}
