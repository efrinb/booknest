import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:adaptive_dialog/adaptive_dialog.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../logic/providers/library_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/book.dart';
import '../../data/models/user.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );
  bool _isProcessing = false;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _audioPlayer.setSource(AssetSource('sounds/fahhhhh.mp3'));
    _audioPlayer.setVolume(1.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playSound() async {
    try {
      if (_audioPlayer.state == PlayerState.playing) {
        await _audioPlayer.stop();
      }
      await _audioPlayer.resume();
    } catch (e) {
      debugPrint('Audio Error: $e');
    }
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    
    final barcode = barcodes.first.displayValue ?? barcodes.first.rawValue;
    if (barcode == null || barcode.isEmpty) return;

    setState(() => _isProcessing = true);
    await _playSound();
    
    if (!mounted) {
      setState(() => _isProcessing = false);
      return;
    }
    
    context.loaderOverlay.show();

    try {
      final provider = context.read<LibraryProvider>();
      
      try {
        final bookCopy = await provider.lookupBook(barcode);
        if (mounted) {
          context.loaderOverlay.hide();
          _showBookActionDialog(bookCopy);
        }
      } catch (e) {
        try {
          final member = await provider.lookupMember(barcode);
          if (mounted) {
            context.loaderOverlay.hide();
            _showMemberDetailsDialog(member);
          }
        } catch (_) {
          if (mounted) {
            context.loaderOverlay.hide();
            await showOkAlertDialog(
              context: context,
              title: 'Not Available',
              message: 'The barcode "$barcode" is not recognized in the library.',
            );
            setState(() => _isProcessing = false);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        context.loaderOverlay.hide();
        setState(() => _isProcessing = false);
      }
    }
  }

  void _showBookActionDialog(BookCopy copy) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _BookActionSheet(copy: copy),
    ).then((_) => setState(() => _isProcessing = false));
  }

  void _showMemberDetailsDialog(User member) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _MemberActionSheet(member: member),
    ).then((_) => setState(() => _isProcessing = false));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Barcode'),
        actions: [
          IconButton(
            onPressed: () => _controller.toggleTorch(),
            icon: ValueListenableBuilder(
              valueListenable: _controller,
              builder: (context, state, child) {
                switch (state.torchState) {
                  case TorchState.off:
                    return const Icon(Icons.flash_off);
                  case TorchState.on:
                    return const Icon(Icons.flash_on);
                  case TorchState.auto:
                    return const Icon(Icons.flash_auto);
                  case TorchState.unavailable:
                    return const Icon(Icons.flash_off);
                }
              },
            ),
          ),
        ],
      ),
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Align Barcode within the frame',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Scan to Issue or Return books',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 40),
                
                // Exact same UI as QuickAddScannerScreen
                Container(
                  width: 300,
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.primaryColor, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Stack(
                      children: [
                        MobileScanner(
                          controller: _controller,
                          onDetect: _onDetect,
                        ),
                        // Scanning animation line
                        _ScanningLine(width: 300, height: 150),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 40),
                const Icon(Icons.qr_code_scanner, color: Colors.white24, size: 64),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _ScanningLine extends StatefulWidget {
  final double width;
  final double height;
  const _ScanningLine({required this.width, required this.height});

  @override
  State<_ScanningLine> createState() => _ScanningLineState();
}

class _ScanningLineState extends State<_ScanningLine> with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        return Positioned(
          top: _animController.value * widget.height,
          child: Container(
            width: widget.width,
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor.withValues(alpha: 0),
                  AppTheme.primaryColor,
                  AppTheme.primaryColor.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BookActionSheet extends StatelessWidget {
  final BookCopy copy;
  const _BookActionSheet({required this.copy});

  @override
  Widget build(BuildContext context) {
    final isAvailable = copy.status == 'available';

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: copy.book?.coverUrl != null
                    ? Image.network(copy.book!.coverUrl!, fit: BoxFit.cover)
                    : const Icon(Icons.book_rounded, color: Colors.grey),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      copy.book?.title ?? 'Unknown Book',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Barcode: ${copy.barcode}',
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isAvailable ? Colors.green[50] : Colors.amber[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        copy.status.toUpperCase(),
                        style: TextStyle(
                          color: isAvailable ? Colors.green[700] : Colors.amber[800],
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          if (isAvailable)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _issueFlow(context),
                icon: const Icon(Icons.outbound_rounded),
                label: const Text('Issue Book'),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _returnBook(context),
                icon: const Icon(Icons.keyboard_return_rounded),
                label: const Text('Return Book'),
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.secondaryColor),
              ),
            ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Center(child: Text('Cancel')),
          ),
        ],
      ),
    );
  }

  void _issueFlow(BuildContext context) async {
    final barcode = await showTextInputDialog(
      context: context,
      title: 'Member ID Required',
      message: 'Please scan or enter the Member ID barcode to issue this book.',
      textFields: [
        const DialogTextField(hintText: 'Member Barcode'),
      ],
    );

    if (barcode != null && barcode.isNotEmpty) {
      if (context.mounted) {
        context.loaderOverlay.show();
        try {
          final message = await context.read<LibraryProvider>().issueBook(copy.barcode, barcode.first);
          if (context.mounted) {
            Navigator.pop(context);
            await showOkAlertDialog(
              context: context,
              title: 'Success',
              message: message,
            );
          }
        } catch (e) {
          if (context.mounted) {
            await showOkAlertDialog(
              context: context,
              title: 'Issue Failed',
              message: e.toString(),
            );
          }
        } finally {
          if (context.mounted) context.loaderOverlay.hide();
        }
      }
    }
  }

  void _returnBook(BuildContext context) async {
    final result = await showOkCancelAlertDialog(
      context: context,
      title: 'Confirm Return',
      message: 'Are you sure you want to return this book?',
      okLabel: 'Return',
    );

    if (result == OkCancelResult.ok) {
      if (context.mounted) {
        context.loaderOverlay.show();
        try {
          final res = await context.read<LibraryProvider>().returnBook(copy.barcode);
          if (context.mounted) {
            Navigator.pop(context);
            await showOkAlertDialog(
              context: context,
              title: 'Success',
              message: res['message'],
            );
          }
        } catch (e) {
          if (context.mounted) {
            await showOkAlertDialog(
              context: context,
              title: 'Return Failed',
              message: e.toString(),
            );
          }
        } finally {
          if (context.mounted) context.loaderOverlay.hide();
        }
      }
    }
  }
}

class _MemberActionSheet extends StatelessWidget {
  final User member;
  const _MemberActionSheet({required this.member});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              radius: 28,
              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
              child: const Icon(Icons.person_rounded, color: AppTheme.primaryColor),
            ),
            title: Text(member.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            subtitle: Text(member.email),
          ),
          const Divider(height: 32),
          const Text('Member Details', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Barcode: ${member.barcode}'),
          Text('Phone: ${member.phone ?? "N/A"}'),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ),
        ],
      ),
    );
  }
}
