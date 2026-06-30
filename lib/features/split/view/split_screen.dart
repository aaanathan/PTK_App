import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/core/domain/entities/pdf_document.dart';
import 'package:ptk_app/core/domain/repositories/pdf_repository.dart';
import 'package:ptk_app/core/pdf_engine/syncfusion_pdf_engine.dart';
import 'package:ptk_app/features/split/bloc/split_bloc.dart';
import 'package:ptk_app/shared/widgets/page_thumbnail_grid.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class SplitScreen extends StatelessWidget {
  const SplitScreen({required this.document, super.key});
  final PdfDocument document;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => SplitBloc(
        document: document,
        repository: ctx.read<PdfRepository>(),
        engine: SyncfusionPdfEngine(),
      ),
      child: const _SplitView(),
    );
  }
}

class _SplitView extends StatelessWidget {
  const _SplitView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplitBloc, SplitState>(
      listener: (context, state) {
        if (state.status == SplitStatus.success) {
          ResultSheet.show(
            context,
            outputFiles: state.outputFiles,
            onDone: () {
              context.read<SplitBloc>().add(const SplitReset());
              Navigator.of(context).pop();
            },
          );
        } else if (state.status == SplitStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Split failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: BlocBuilder<SplitBloc, SplitState>(
            buildWhen: (p, c) => false,
            builder: (_, state) => Text(
              'Split: ${state.document.name}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          actions: [
            BlocBuilder<SplitBloc, SplitState>(
              buildWhen: (p, c) => p.status != c.status,
              builder: (context, state) => state.status != SplitStatus.processing
                  ? TextButton(
                      onPressed: () =>
                          context.read<SplitBloc>().add(const SplitExecute()),
                      child: const Text('Split'),
                    )
                  : const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
            ),
          ],
        ),
        body: BlocBuilder<SplitBloc, SplitState>(
          builder: (context, state) => Column(
            children: [
              _ModeSelector(mode: state.mode),
              const Divider(height: 1),
              Expanded(child: _ModeConfig(state: state)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector({required this.mode});
  final SplitMode mode;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SegmentedButton<SplitMode>(
        segments: const [
          ButtonSegment(value: SplitMode.byRange, label: Text('By Range')),
          ButtonSegment(value: SplitMode.everyN, label: Text('Every N')),
          ButtonSegment(value: SplitMode.extractPages, label: Text('Extract')),
        ],
        selected: {mode},
        onSelectionChanged: (s) =>
            context.read<SplitBloc>().add(SplitModeChanged(s.first)),
      ),
    );
  }
}

class _ModeConfig extends StatelessWidget {
  const _ModeConfig({required this.state});
  final SplitState state;

  @override
  Widget build(BuildContext context) {
    return switch (state.mode) {
      SplitMode.byRange => _ByRangeConfig(state: state),
      SplitMode.everyN => _EveryNConfig(state: state),
      SplitMode.extractPages => _ExtractPagesConfig(document: state.document),
    };
  }
}

class _ByRangeConfig extends StatefulWidget {
  const _ByRangeConfig({required this.state});
  final SplitState state;

  @override
  State<_ByRangeConfig> createState() => _ByRangeConfigState();
}

class _ByRangeConfigState extends State<_ByRangeConfig> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.state.rangesText);
    _ctrl.addListener(
      () => context.read<SplitBloc>().add(SplitRangesUpdated(_ctrl.text)),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.state.document.pageCount;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Define page ranges (document has $total pages)',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            decoration: const InputDecoration(
              labelText: 'Page ranges',
              hintText: 'e.g. 1-3, 4-7, 8-end',
              border: OutlineInputBorder(),
              helperText: 'Separate ranges with commas. Use "end" for the last page.',
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.tonal(
            onPressed: () {
              _ctrl.text = '1-${total ~/ 2}, ${total ~/ 2 + 1}-end';
            },
            child: const Text('Split in half'),
          ),
        ],
      ),
    );
  }
}

class _EveryNConfig extends StatefulWidget {
  const _EveryNConfig({required this.state});
  final SplitState state;

  @override
  State<_EveryNConfig> createState() => _EveryNConfigState();
}

class _EveryNConfigState extends State<_EveryNConfig> {
  late int _n;

  @override
  void initState() {
    super.initState();
    _n = widget.state.everyN;
  }

  void _update(int n) {
    setState(() => _n = n);
    context.read<SplitBloc>().add(SplitEveryNUpdated(n));
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.state.document.pageCount;
    final parts = (_n > 0) ? (total / _n).ceil() : 0;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Split every $_n page${_n == 1 ? '' : 's'} → $parts file${parts == 1 ? '' : 's'}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('Pages per part:'),
              const SizedBox(width: 16),
              IconButton.filledTonal(
                onPressed: _n > 1 ? () => _update(_n - 1) : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('$_n', style: Theme.of(context).textTheme.headlineSmall),
              ),
              IconButton.filledTonal(
                onPressed: _n < total ? () => _update(_n + 1) : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Slider(
            value: _n.toDouble(),
            min: 1,
            max: total.toDouble(),
            divisions: total - 1,
            label: '$_n',
            onChanged: (v) => _update(v.round()),
          ),
        ],
      ),
    );
  }
}

class _ExtractPagesConfig extends StatelessWidget {
  const _ExtractPagesConfig({required this.document});
  final PdfDocument document;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SplitBloc, SplitState>(
      buildWhen: (p, c) => p.selectedPages != c.selectedPages,
      builder: (context, state) {
        final count = state.selectedPages.length;
        return Column(
          children: [
            if (count > 0)
              Container(
                width: double.infinity,
                color: Theme.of(context).colorScheme.primaryContainer,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  '$count page${count == 1 ? '' : 's'} selected — each becomes a separate file',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            Expanded(
              child: PageThumbnailGrid(
                document: document,
                selectedPages: state.selectedPages,
                onSelectionChanged: (s) => context
                    .read<SplitBloc>()
                    .add(SplitPagesSelectionChanged(s)),
              ),
            ),
          ],
        );
      },
    );
  }
}
