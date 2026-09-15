import 'dart:io';
import 'dart:typed_data';

import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/core/utilities/id_generator.dart';
import 'package:fieldsync_pro/features/signature/application/signature_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:signature/signature.dart';

class SignatureCaptureScreen extends ConsumerStatefulWidget {
  const SignatureCaptureScreen({required this.workOrderId, super.key});

  final String workOrderId;

  @override
  ConsumerState<SignatureCaptureScreen> createState() => _SignatureCaptureScreenState();
}

class _SignatureCaptureScreenState extends ConsumerState<SignatureCaptureScreen> {
  final SignatureController _controller = SignatureController(penStrokeWidth: 3, penColor: Colors.black);
  final TextEditingController _nameController = TextEditingController();
  bool _consentConfirmed = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _controller.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_controller.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please provide a signature.')));
      return;
    }
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter the signer\'s name.')));
      return;
    }
    if (!_consentConfirmed) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please confirm customer consent.')));
      return;
    }

    setState(() => _isSaving = true);

    final Uint8List? bytes = await _controller.toPngBytes();
    if (bytes == null) {
      setState(() => _isSaving = false);
      return;
    }

    final Directory tempDirectory = await getTemporaryDirectory();
    final String tempPath = p.join(tempDirectory.path, '${IdGenerator.generate()}.png');
    await File(tempPath).writeAsBytes(bytes);

    final result = await ref.read(signatureRepositoryProvider).saveSignature(
          workOrderId: widget.workOrderId,
          localFilePath: tempPath,
          signerName: _nameController.text.trim(),
          consentConfirmed: _consentConfirmed,
        );

    if (!mounted) {
      return;
    }
    setState(() => _isSaving = false);

    result.fold(
      (_) => Navigator.of(context).pop(),
      (failure) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure.userMessage))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Customer signature')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Signer name', prefixIcon: Icon(Icons.person_outline)),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Signature', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Container(
                height: 260,
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.outline),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  color: Colors.white,
                ),
                child: Signature(controller: _controller, backgroundColor: Colors.white),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _controller.clear(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Clear'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _consentConfirmed,
                onChanged: (value) => setState(() => _consentConfirmed = value ?? false),
                title: const Text('Customer confirms the work performed and consents to this signature.'),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.check),
                label: const Text('Save signature'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
