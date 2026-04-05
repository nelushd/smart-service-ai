import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/request_provider.dart';

class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({Key? key}) : super(key: key);

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _locationController;
  late TextEditingController _chatController;

  String _selectedCategory = 'AUTO';
  String _selectedPriority = 'AUTO';
  bool _showAIAnalysis = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _locationController = TextEditingController();
    _chatController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _chatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Form Section
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Create Service Request',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      hintText: 'Brief issue title',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value?.isEmpty ?? true ? 'Title required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Detailed description',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 4,
                    validator: (value) =>
                        value?.isEmpty ?? true ? 'Description required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      labelText: 'Location',
                      hintText: 'Building or Room',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value?.isEmpty ?? true ? 'Location required' : null,
                  ),
                  const SizedBox(height: 12),
                  // Category Dropdown
                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items:
                        const [
                              'AUTO',
                              'NETWORK',
                              'HARDWARE',
                              'SOFTWARE',
                              'FACILITIES',
                              'SECURITY',
                              'OTHER',
                            ]
                            .map(
                              (cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(cat),
                              ),
                            )
                            .toList(),
                    onChanged: (value) {
                      setState(() => _selectedCategory = value ?? 'AUTO');
                    },
                  ),
                  const SizedBox(height: 12),
                  // Priority Dropdown
                  DropdownButtonFormField<String>(
                    value: _selectedPriority,
                    decoration: const InputDecoration(
                      labelText: 'Priority',
                      border: OutlineInputBorder(),
                    ),
                    items: const ['AUTO', 'LOW', 'MEDIUM', 'HIGH', 'CRITICAL']
                        .map(
                          (pri) =>
                              DropdownMenuItem(value: pri, child: Text(pri)),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() => _selectedPriority = value ?? 'AUTO');
                    },
                  ),
                  const SizedBox(height: 16),
                  // AI Analyze Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed:
                          _titleController.text.isEmpty ||
                              _descriptionController.text.isEmpty
                          ? null
                          : () => _analyzeWithAI(),
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Analyze with AI'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _submitRequest(),
                      icon: const Icon(Icons.send),
                      label: const Text('Create Request'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // AI Analysis Result
        if (_showAIAnalysis)
          Consumer<RequestProvider>(
            builder: (context, provider, _) {
              final analysis = provider.lastAnalysis;
              if (analysis == null) return const SizedBox.shrink();

              return Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'AI Analysis',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildAnalysisRow('Category', analysis.predictedCategory),
                      _buildAnalysisRow('Priority', analysis.predictedPriority),
                      _buildAnalysisRow(
                        'Confidence',
                        '${analysis.confidence}%',
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Summary:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(analysis.summary),
                      const SizedBox(height: 12),
                      const Text(
                        'Suggested Resolution:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(analysis.suggestedResolution),
                      const SizedBox(height: 12),
                      const Text(
                        'Actions:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      ...analysis.actions
                          .map(
                            (action) => Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text('• $action'),
                            ),
                          )
                          .toList(),
                    ],
                  ),
                ),
              );
            },
          ),
        const SizedBox(height: 16),
        // Chat to Request Section
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Or Describe in Natural Language',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _chatController,
                  decoration: const InputDecoration(
                    labelText: 'Describe your issue',
                    hintText: 'E.g., "Server is down and exams are happening"',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _chatController.text.isEmpty
                        ? null
                        : () => _chatToRequest(),
                    icon: const Icon(Icons.chat),
                    label: const Text('Convert with AI'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnalysisRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _analyzeWithAI() async {
    final provider = context.read<RequestProvider>();
    await provider.analyzeRequest(
      title: _titleController.text,
      description: _descriptionController.text,
    );

    setState(() => _showAIAnalysis = true);

    final analysis = provider.lastAnalysis;
    if (analysis != null) {
      setState(() {
        _selectedCategory = analysis.predictedCategory;
        _selectedPriority = analysis.predictedPriority;
      });
    }
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<RequestProvider>();
    final request = await provider.createRequest(
      title: _titleController.text,
      description: _descriptionController.text,
      category: _selectedCategory,
      priority: _selectedPriority,
      location: _locationController.text,
    );

    if (mounted) {
      _titleController.clear();
      _descriptionController.clear();
      _locationController.clear();
      _chatController.clear();
      setState(() => _showAIAnalysis = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            request != null
                ? 'Request #${request.id} created!'
                : 'Error creating request',
          ),
          backgroundColor: request != null ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Future<void> _chatToRequest() async {
    final provider = context.read<RequestProvider>();
    final success = await provider.chatToRequest(_chatController.text);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Converted! You can now fill the form.'
                : 'Error converting message',
          ),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }
}
