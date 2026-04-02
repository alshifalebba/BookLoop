import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../books/domain/entities/book_entity.dart';

class ProgressUpdateSheet extends StatefulWidget {
  final BookEntity book;
  final Function(int currentPage, int totalPages) onUpdate;

  const ProgressUpdateSheet({
    super.key,
    required this.book,
    required this.onUpdate,
  });

  @override
  State<ProgressUpdateSheet> createState() => _ProgressUpdateSheetState();
}

class _ProgressUpdateSheetState extends State<ProgressUpdateSheet> {
  late int _currentPage;
  late int _totalPages;
  final _pageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _currentPage = widget.book.currentPage;
    _totalPages = widget.book.totalPages > 0 ? widget.book.totalPages : 100; // Default to 100 if unknown
    _pageController.text = _currentPage.toString();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(context).viewInsets.bottom + 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Keep Reading!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Update your progress for "${widget.book.title}"',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textLight,
                ),
          ),
          const SizedBox(height: 32),
          
          // Progress Percentage Indicator
          Center(
            child: Column(
              children: [
                Text(
                  '${((_currentPage / _totalPages) * 100).toInt()}%',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  'completed',
                  style: TextStyle(
                    color: AppColors.primary.withValues(alpha: 0.6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Slider
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.primary.withValues(alpha: 0.1),
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.2),
              trackHeight: 8,
            ),
            child: Slider(
              value: _currentPage.toDouble(),
              min: 0,
              max: _totalPages.toDouble(),
              onChanged: (value) {
                setState(() {
                  _currentPage = value.toInt();
                  _pageController.text = _currentPage.toString();
                });
              },
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Manual input row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Page ', style: TextStyle(fontWeight: FontWeight.w600)),
              SizedBox(
                width: 60,
                child: TextField(
                  controller: _pageController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                  onChanged: (value) {
                    final newVal = int.tryParse(value);
                    if (newVal != null && newVal >= 0 && newVal <= _totalPages) {
                      setState(() {
                        _currentPage = newVal;
                      });
                    }
                  },
                ),
              ),
              Text(' of $_totalPages', style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          
          const SizedBox(height: 40),
          
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: AppColors.textLight)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    widget.onUpdate(_currentPage, _totalPages);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: const Text('Update Progress', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
