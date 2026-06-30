import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/pdf_unlock/bloc/pdf_unlock_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class PdfUnlockScreen extends StatelessWidget {
  const PdfUnlockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PdfUnlockBloc(),
      child: const _PdfUnlockView(),
    );
  }
}

class _PdfUnlockView extends StatelessWidget {
  const _PdfUnlockView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<PdfUnlockBloc, PdfUnlockState>(
      listener: (context, state) {
        if (state.status == PdfUnlockStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'Unlocked PDF from PrivacyToolKit',
            onDone: () => context.read<PdfUnlockBloc>().add(const PdfUnlockReset()),
          );
        } else if (state.status == PdfUnlockStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Unlock failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Unlock PDF')),
        body: BlocBuilder<PdfUnlockBloc, PdfUnlockState>(
          builder: (context, state) {
            if (state.status == PdfUnlockStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Removing password…'),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoBanner(),
                  const SizedBox(height: 16),
                  _FileCard(state: state),
                  if (state.hasInput) ...[
                    const SizedBox(height: 20),
                    _PasswordField(state: state),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: state.canExecute
                          ? () => context.read<PdfUnlockBloc>().add(const PdfUnlockExecute())
                          : null,
                      icon: const Icon(Icons.lock_open_rounded),
                      label: const Text('Remove Password'),
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: colorScheme.secondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'You must know the current password to remove it.',
              style: TextStyle(fontSize: 13, color: colorScheme.onSecondaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class _FileCard extends StatelessWidget {
  const _FileCard({required this.state});
  final PdfUnlockState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasFile = state.inputFile != null;

    return Card(
      child: InkWell(
        onTap: () => context.read<PdfUnlockBloc>().add(const PdfUnlockFilePicked()),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: hasFile
              ? Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.picture_as_pdf_rounded, color: colorScheme.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        state.inputFile!.path.split('/').last,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.read<PdfUnlockBloc>().add(const PdfUnlockFilePicked()),
                      child: const Text('Change'),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Icon(Icons.picture_as_pdf_rounded, size: 40, color: colorScheme.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text('Tap to pick a password-protected PDF',
                        style: TextStyle(color: colorScheme.onSurfaceVariant)),
                  ],
                ),
        ),
      ),
    );
  }
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({required this.state});
  final PdfUnlockState state;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      obscureText: _obscure,
      onChanged: (v) =>
          context.read<PdfUnlockBloc>().add(PdfUnlockPasswordChanged(v)),
      decoration: InputDecoration(
        labelText: 'Current Password',
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: Icon(_obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
    );
  }
}
