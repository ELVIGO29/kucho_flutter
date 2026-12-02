import 'package:flutter/material.dart';

class PaginationBar extends StatelessWidget {
  final int currentPage; // 0-based
  final bool hasNextPage;
  final int? totalPages;
  final bool isLoading;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const PaginationBar({
    super.key,
    required this.currentPage,
    required this.hasNextPage,
    this.totalPages,
    this.isLoading = false,
    this.onPrevious,
    this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final canPrev = currentPage > 0 && !isLoading;
    final canNext = hasNextPage && !isLoading;
    final pageLabel = totalPages != null
        ? 'Página ${currentPage + 1} de $totalPages'
        : 'Página ${currentPage + 1}';

    return Container(
      margin: const EdgeInsets.only(top: 12, bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF334155)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          OutlinedButton.icon(
            onPressed: canPrev ? onPrevious : null,
            icon: const Icon(Icons.chevron_left_rounded, size: 18),
            label: const Text('Anterior', style: TextStyle(fontSize: 12)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          Text(
            pageLabel,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6366F1),
            ),
          ),
          OutlinedButton.icon(
            onPressed: canNext ? onNext : null,
            icon: const Icon(Icons.chevron_right_rounded, size: 18),
            label: const Text('Siguiente', style: TextStyle(fontSize: 12)),
            iconAlignment: IconAlignment.end,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }
}
