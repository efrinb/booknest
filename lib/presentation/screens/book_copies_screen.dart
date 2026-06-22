import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/book.dart';
import '../../logic/providers/library_provider.dart';
import '../../core/theme/app_theme.dart';
import 'package:adaptive_dialog/adaptive_dialog.dart';
import 'package:loader_overlay/loader_overlay.dart';

class BookCopiesScreen extends StatefulWidget {
  final Book book;
  const BookCopiesScreen({super.key, required this.book});

  @override
  State<BookCopiesScreen> createState() => _BookCopiesScreenState();
}

class _BookCopiesScreenState extends State<BookCopiesScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book.title),
      ),
      body: Column(
        children: [
          _buildBookHero(),
          const Divider(height: 1),
          Expanded(
            child: widget.book.copies?.isEmpty ?? true 
              ? Center(child: Text('No copies of "${widget.book.title}" are available.', textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: widget.book.copies?.length ?? 0,
                  itemBuilder: (context, index) {
                    final copy = widget.book.copies![index];
                    return _buildCopyTile(copy);
                  },
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookHero() {
    return Container(
      padding: const EdgeInsets.all(24),
      color: Colors.white,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 80,
            height: 110,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: widget.book.coverUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(widget.book.coverUrl!, fit: BoxFit.cover),
                  )
                : const Icon(Icons.book, size: 40, color: Colors.grey),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.book.title,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  'by ${widget.book.author ?? "Unknown"}',
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    if (widget.book.genre != null)
                      _buildBadge(widget.book.genre!),
                    _buildBadge('${widget.book.availableCopies}/${widget.book.totalCopies} Available', 
                      color: AppTheme.primaryColor),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String label, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (color ?? Colors.grey).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color ?? Colors.grey[700],
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildCopyTile(BookCopy copy) {
    final isAvailable = copy.status == 'available';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text('Barcode: ${copy.barcode}', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Status: ${copy.status.toUpperCase()}', 
          style: TextStyle(color: isAvailable ? Colors.green : Colors.orange, fontWeight: FontWeight.w600)),
        trailing: ElevatedButton(
          onPressed: () => _handleCopyAction(copy),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
            minimumSize: const Size(80, 36),
            backgroundColor: isAvailable ? AppTheme.primaryColor : AppTheme.secondaryColor,
          ),
          child: Text(isAvailable ? 'Issue' : 'Return', style: const TextStyle(fontSize: 12)),
        ),
      ),
    );
  }

  void _handleCopyAction(BookCopy copy) async {
    if (copy.status == 'available') {
      _issueFlow(copy);
    } else {
      _returnBook(copy);
    }
  }

  void _issueFlow(BookCopy copy) async {
    final barcode = await showTextInputDialog(
      context: context,
      title: 'Member ID Required',
      message: 'Please scan or enter the Member ID barcode to issue this book.',
      textFields: [
        const DialogTextField(hintText: 'Member Barcode'),
      ],
    );

    if (barcode != null && barcode.isNotEmpty) {
      if (!mounted) return;
      context.loaderOverlay.show();
      try {
        final message = await context.read<LibraryProvider>().issueBook(copy.barcode, barcode.first);
        if (mounted) {
          await showOkAlertDialog(
            context: context,
            title: 'Success',
            message: message,
          );
          if (mounted) Navigator.pop(context); 
        }
      } catch (e) {
        if (mounted) {
          await showOkAlertDialog(
            context: context,
            title: 'Issue Failed',
            message: e.toString(),
          );
        }
      } finally {
        if (mounted) context.loaderOverlay.hide();
      }
    }
  }

  void _returnBook(BookCopy copy) async {
    final result = await showOkCancelAlertDialog(
      context: context,
      title: 'Confirm Return',
      message: 'Are you sure you want to return this book?',
      okLabel: 'Return',
    );

    if (result == OkCancelResult.ok) {
      if (!mounted) return;
      context.loaderOverlay.show();
      try {
        final res = await context.read<LibraryProvider>().returnBook(copy.barcode);
        if (mounted) {
          await showOkAlertDialog(
            context: context,
            title: 'Success',
            message: res['message'],
          );
          if (mounted) Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          await showOkAlertDialog(
            context: context,
            title: 'Return Failed',
            message: e.toString(),
          );
        }
      } finally {
        if (mounted) context.loaderOverlay.hide();
      }
    }
  }
}
