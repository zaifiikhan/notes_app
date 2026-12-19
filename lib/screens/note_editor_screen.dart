import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/note.dart';
import '../services/notes_service.dart';
import '../theme/app_theme.dart';

/// Add / edit a note. Pass [note] to edit, or null to create a new one.
class NoteEditorScreen extends StatefulWidget {
  final Note? note;

  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _notesService = NotesService();
  final _imagePicker = ImagePicker();

  int _colorIndex = 0;
  bool _isPinned = false;
  bool _isSaving = false;
  File? _pickedImage;
  String? _existingImageUrl;

  bool get _isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();
    final note = widget.note;
    if (note != null) {
      _titleController.text = note.title;
      _contentController.text = note.content;
      _colorIndex = note.colorIndex;
      _isPinned = note.isPinned;
      _existingImageUrl = note.imageUrl;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() => _pickedImage = File(picked.path));
    }
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    if (title.isEmpty && content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write something first.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final now = DateTime.now();
      if (_isEditing) {
        var imageUrl = _existingImageUrl;
        if (_pickedImage != null) {
          imageUrl = await _notesService.uploadNoteImage(
                  widget.note!.id, _pickedImage!) ??
              imageUrl;
        }
        await _notesService.updateNote(Note(
          id: widget.note!.id,
          title: title,
          content: content,
          colorIndex: _colorIndex,
          isPinned: _isPinned,
          imageUrl: imageUrl,
          createdAt: widget.note!.createdAt,
          updatedAt: now,
        ));
      } else {
        final noteId = await _notesService.addNote(Note(
          id: '',
          title: title,
          content: content,
          colorIndex: _colorIndex,
          isPinned: _isPinned,
          imageUrl: null,
          createdAt: now,
          updatedAt: now,
        ));
        if (_pickedImage != null) {
          final imageUrl =
              await _notesService.uploadNoteImage(noteId, _pickedImage!);
          if (imageUrl != null) {
            await _notesService.updateNote(Note(
              id: noteId,
              title: title,
              content: content,
              colorIndex: _colorIndex,
              isPinned: _isPinned,
              imageUrl: imageUrl,
              createdAt: now,
              updatedAt: now,
            ));
          }
        }
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save note: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: AppTheme.noteColor(_colorIndex, isDark),
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Note' : 'New Note'),
        actions: [
          IconButton(
            icon: const Icon(Icons.image_outlined),
            tooltip: 'Attach image',
            onPressed: _pickImage,
          ),
          IconButton(
            icon: Icon(_isPinned ? Icons.push_pin : Icons.push_pin_outlined),
            tooltip: _isPinned ? 'Unpin' : 'Pin',
            onPressed: () => setState(() => _isPinned = !_isPinned),
          ),
          IconButton(
            icon: _isSaving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : const Icon(Icons.check),
            tooltip: 'Save',
            onPressed: _isSaving ? null : _save,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_pickedImage != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(
                        _pickedImage!,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ] else if (_existingImageUrl != null &&
                      _existingImageUrl!.isNotEmpty) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        _existingImageUrl!,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextField(
                    controller: _titleController,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Title',
                      border: InputBorder.none,
                    ),
                  ),
                  TextField(
                    controller: _contentController,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                    maxLines: null,
                    decoration: const InputDecoration(
                      hintText: 'Write your note here...',
                      border: InputBorder.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Colour picker row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
              children: [
                const Text('Colour:  ',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                for (var i = 0;
                    i < AppTheme.noteColorsLight.length;
                    i++)
                  GestureDetector(
                    onTap: () => setState(() => _colorIndex = i),
                    child: Container(
                      width: 32,
                      height: 32,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.noteColor(i, isDark),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _colorIndex == i
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey.withValues(alpha: 0.5),
                          width: _colorIndex == i ? 2.5 : 1,
                        ),
                      ),
                      child: _colorIndex == i
                          ? const Icon(Icons.check, size: 18)
                          : null,
                    ),
                  ),
              ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
