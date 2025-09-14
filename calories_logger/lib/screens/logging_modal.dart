import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/food_entry.dart';
import '../services/openai_service.dart';
import '../services/speech_service.dart';
import '../widgets/logging_option.dart';
import '../constants/app_constants.dart';

class LoggingModal extends StatefulWidget {
  final Function(FoodEntry) onFoodLogged;

  const LoggingModal({super.key, required this.onFoodLogged});

  @override
  _LoggingModalState createState() => _LoggingModalState();
}

class _LoggingModalState extends State<LoggingModal> {
  final ImagePicker _imagePicker = ImagePicker();
  final TextEditingController _textController = TextEditingController();
  final SpeechService _speechService = SpeechService();
  late final OpenAIService _openAIService;

  bool _isLoading = false;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _openAIService = OpenAIService(apiKey: AppConstants.openAIApiKey);
    _initSpeech();
  }

  void _initSpeech() async {
    try {
      await _speechService.initialize();
    } catch (e) {
      debugPrint('Speech initialization failed: $e');
    }
    _checkApiKey();
  }

  void _checkApiKey() {
    if (AppConstants.openAIApiKey.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showError(
          'OpenAI API key not configured. Please set OPENAI_API_KEY environment variable.',
        );
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          _buildHandle(),
          SizedBox(height: 24),
          Text(
            'Log Your Meal',
            style: AppTextStyles.heading.copyWith(color: AppColors.textPrimary),
          ),
          SizedBox(height: 32),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: _buildContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHandle() {
    return Container(
      margin: EdgeInsets.only(top: 12),
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return _buildLoadingState();
    }

    return Column(
      children: [
        LoggingOption(
          icon: Icons.camera_alt,
          title: 'Take Photo',
          subtitle: 'Snap a picture of your food',
          color: Colors.blue,
          onTap: _takePhoto,
          isLoading: _isLoading,
        ),
        SizedBox(height: 16),
        LoggingOption(
          icon: Icons.edit,
          title: 'Type Food',
          subtitle: 'Manually enter what you ate',
          color: Colors.green,
          onTap: _showTextInput,
          isLoading: _isLoading,
        ),
        SizedBox(height: 16),
        LoggingOption(
          icon: _isListening ? Icons.mic : Icons.mic_none,
          title: _isListening ? 'Listening...' : 'Voice Input',
          subtitle: _isListening ? 'Speak now' : 'Tell us what you ate',
          color: _isListening ? Colors.red : Colors.purple,
          onTap: _isListening ? _stopListening : _startListening,
          isLoading: _isLoading,
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
          SizedBox(height: 16),
          Text(
            'Analyzing your food...',
            style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  void _takePhoto() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
      );

      if (image != null) {
        await _processImage(File(image.path));
      }
    } catch (e) {
      _showError('Failed to take photo: $e');
    }
  }

  void _showTextInput() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Enter Food Item'),
        content: TextField(
          controller: _textController,
          decoration: InputDecoration(
            hintText: 'e.g., 2 slices of pizza',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              if (_textController.text.isNotEmpty) {
                _processText(_textController.text);
                _textController.clear();
              }
            },
            child: Text('Analyze'),
          ),
        ],
      ),
    );
  }

  void _startListening() async {
    try {
      await _speechService.startListening(
        onResult: (text) {
          _processText(text);
        },
        onListening: () {
          setState(() => _isListening = true);
        },
        onComplete: () {
          setState(() => _isListening = false);
        },
      );
    } catch (e) {
      _showError('Failed to start voice input: $e');
    }
  }

  void _stopListening() {
    setState(() => _isListening = false);
    _speechService.stopListening();
  }

  Future<void> _processImage(File imageFile) async {
    setState(() => _isLoading = true);

    try {
      final entry = await _openAIService.analyzeImage(imageFile);
      widget.onFoodLogged(entry);
      Navigator.pop(context);
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _processText(String text) async {
    setState(() => _isLoading = true);

    try {
      final entry = await _openAIService.analyzeText(text);
      widget.onFoodLogged(entry);
      Navigator.pop(context);
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
}
