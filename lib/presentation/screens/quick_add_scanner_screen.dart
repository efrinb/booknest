import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:adaptive_dialog/adaptive_dialog.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../logic/providers/library_provider.dart';
import '../../core/theme/app_theme.dart';

class QuickAddScannerScreen extends StatefulWidget {
  const QuickAddScannerScreen({super.key});

  @override
  State<QuickAddScannerScreen> createState() => _QuickAddScannerScreenState();
}

class _QuickAddScannerScreenState extends State<QuickAddScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    detectionTimeoutMs: 1000,
  );
  bool _isProcessing = false;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _audioPlayer.setSource(AssetSource('sounds/fahhhhh.mp3'));
    _audioPlayer.setVolume(1.0);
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
    if (!mounted) return;
    context.loaderOverlay.show();

    try {
      final provider = context.read<LibraryProvider>();
      
      Map<String, dynamic> metadata;
      try {
        // Step 1: Fetch external metadata
        metadata = await provider.lookupExternalBook(barcode);
      } catch (e) {
        // Step 1b: If external lookup fails, ask to send anyway
        if (mounted) context.loaderOverlay.hide();
        
        final bool isUrl = barcode.startsWith('http://') || barcode.startsWith('https://');
        final String displayMessage = isUrl 
          ? 'The scanner detected a website link ($barcode) instead of a standard book ISBN. Would you like to send this link to the admin panel for manual entry?'
          : 'Could not fetch book details automatically for "$barcode". Would you like to send it to the admin panel anyway to fill in manually?';

        dynamic result;
        if (mounted) {
          result = await showAlertDialog(
            context: context,
            title: isUrl ? 'Website Link Detected' : 'Details Not Found',
            message: displayMessage,
            actions: [
              const AlertDialogAction(key: 'no', label: 'Cancel'),
              const AlertDialogAction(key: 'yes', label: 'Send Anyway', isDefaultAction: true),
            ],
          );
        }

        if (result == 'yes') {
          if (mounted) context.loaderOverlay.show();
          metadata = {
            'title': 'New Book (Barcode: $barcode)',
            'barcode': barcode,
          };
        } else {
          if (mounted) setState(() => _isProcessing = false);
          return;
        }
      }
      
      // Step 2: Send to server as pending
      await provider.sendPendingBook({
        ...metadata,
        'barcode': barcode,
      });

      if (mounted) {
        context.loaderOverlay.hide();
        await showOkAlertDialog(
          context: context,
          title: 'Success',
          message: 'Book data has been sent to the admin panel for review.',
        );
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        context.loaderOverlay.hide();
        await showOkAlertDialog(
          context: context,
          title: 'Error',
          message: e.toString(),
        );
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quick Add Book')),
      body: Stack(
        children: [
          // Background instructions
          Positioned.fill(
            child: Container(color: Colors.black87),
          ),
          
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Scan New Book Barcode',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Data will be auto-fetched and sent to admin panel',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 40),
                
                // Small targeted scanner window
                Container(
                  width: 300,
                  height: 150, // Small height for barcode
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.primaryColor, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: MobileScanner(
                      controller: _controller,
                      onDetect: _onDetect,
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
