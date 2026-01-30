import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';

class ScrollToDialog extends StatefulWidget {
  const ScrollToDialog({
    super.key,
    required this.maxIndex,
    required this.currentFirstVisible,
  });

  final int maxIndex;
  final int currentFirstVisible;

  @override
  State<ScrollToDialog> createState() => _ScrollToDialogState();
}

class _ScrollToDialogState extends State<ScrollToDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _errorText = 'Enter an index');
      return;
    }
    final index = int.tryParse(text);
    if (index == null || index < 0 || index >= widget.maxIndex) {
      setState(() => _errorText = '0 – ${widget.maxIndex - 1}');
      return;
    }
    Navigator.of(context).pop(index);
  }

  @override
  Widget build(BuildContext context) {
    final quick = [0, widget.maxIndex ~/ 2, widget.maxIndex - 1];

    return Dialog(
      backgroundColor: AppTheme.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Go to index',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, size: 20, color: AppTheme.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '0 – ${widget.maxIndex - 1}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            Row(
              children: quick.map((i) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i != quick.last ? 8 : 0),
                    child: GestureDetector(
                      onTap: () {
                        _controller.text = i.toString();
                        setState(() => _errorText = null);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Center(
                          child: Text(
                            '$i',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                hintText: 'Index',
                errorText: _errorText,
              ),
              onChanged: (_) => setState(() => _errorText = null),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                child: const Text('Scroll'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
