import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../logic/providers/library_provider.dart';

class AddBookScreen extends StatefulWidget {
  final Map<String, dynamic> initialData;

  const AddBookScreen({super.key, required this.initialData});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _authorController;
  late TextEditingController _isbnController;
  late TextEditingController _publisherController;
  late TextEditingController _yearController;
  late TextEditingController _genreController;
  late TextEditingController _descriptionController;
  late TextEditingController _barcodeController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialData['title']);
    _authorController = TextEditingController(text: widget.initialData['author']);
    _isbnController = TextEditingController(text: widget.initialData['isbn']);
    _publisherController = TextEditingController(text: widget.initialData['publisher']);
    _yearController = TextEditingController(text: widget.initialData['published_year']?.toString());
    _genreController = TextEditingController(text: widget.initialData['genre']);
    _descriptionController = TextEditingController(text: widget.initialData['description']);
    _barcodeController = TextEditingController(text: widget.initialData['isbn']); // Use ISBN as default barcode
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _isbnController.dispose();
    _publisherController.dispose();
    _yearController.dispose();
    _genreController.dispose();
    _descriptionController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final bookData = {
      'title': _titleController.text,
      'author': _authorController.text,
      'isbn': _isbnController.text,
      'publisher': _publisherController.text,
      'published_year': int.tryParse(_yearController.text),
      'genre': _genreController.text,
      'description': _descriptionController.text,
      'barcode': _barcodeController.text,
      'condition': 'good',
    };

    try {
      await context.read<LibraryProvider>().addBook(bookData);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Book added successfully')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Book')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.initialData['cover_url'] != null)
                Center(
                  child: Container(
                    height: 150,
                    margin: const EdgeInsets.only(bottom: 24),
                    child: Image.network(widget.initialData['cover_url']),
                  ),
                ),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title *'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _authorController,
                decoration: const InputDecoration(labelText: 'Author *'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _isbnController,
                      decoration: const InputDecoration(labelText: 'ISBN'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _barcodeController,
                      decoration: const InputDecoration(labelText: 'Barcode *'),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _publisherController,
                decoration: const InputDecoration(labelText: 'Publisher'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _yearController,
                      decoration: const InputDecoration(labelText: 'Published Year'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _genreController,
                      decoration: const InputDecoration(labelText: 'Genre'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
              ),
              const SizedBox(height: 40),
              Consumer<LibraryProvider>(
                builder: (context, library, _) {
                  return ElevatedButton(
                    onPressed: library.isLoading ? null : _submit,
                    child: library.isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Add to Library'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
