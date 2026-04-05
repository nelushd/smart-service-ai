import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/request_provider.dart';
import '../widgets/request_card.dart';

class RequestListScreen extends StatefulWidget {
  const RequestListScreen({Key? key}) : super(key: key);

  @override
  State<RequestListScreen> createState() => _RequestListScreenState();
}

class _RequestListScreenState extends State<RequestListScreen> {
  String? selectedStatus;
  String? selectedCategory;
  String? selectedPriority;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RequestProvider>().fetchRequests();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Filters
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // Status Filter
              DropdownButtonFormField<String>(
                value: selectedStatus,
                hint: const Text('Filter by Status'),
                items:
                    const [
                          DropdownMenuItem(
                            value: null,
                            child: Text('All Status'),
                          ),
                          DropdownMenuItem(value: 'NEW', child: Text('NEW')),
                          DropdownMenuItem(
                            value: 'ASSIGNED',
                            child: Text('ASSIGNED'),
                          ),
                          DropdownMenuItem(
                            value: 'IN_PROGRESS',
                            child: Text('IN_PROGRESS'),
                          ),
                          DropdownMenuItem(
                            value: 'COMPLETED',
                            child: Text('COMPLETED'),
                          ),
                        ]
                        .map(
                          (item) => DropdownMenuItem(
                            value: item.value,
                            child: item.child,
                          ),
                        )
                        .toList(),
                onChanged: (value) {
                  setState(() => selectedStatus = value);
                  _applyFilters();
                },
              ),
              const SizedBox(height: 8),
              // Category Filter
              DropdownButtonFormField<String>(
                value: selectedCategory,
                hint: const Text('Filter by Category'),
                items:
                    const [
                          DropdownMenuItem(
                            value: null,
                            child: Text('All Categories'),
                          ),
                          DropdownMenuItem(
                            value: 'NETWORK',
                            child: Text('NETWORK'),
                          ),
                          DropdownMenuItem(
                            value: 'HARDWARE',
                            child: Text('HARDWARE'),
                          ),
                          DropdownMenuItem(
                            value: 'SOFTWARE',
                            child: Text('SOFTWARE'),
                          ),
                          DropdownMenuItem(
                            value: 'FACILITIES',
                            child: Text('FACILITIES'),
                          ),
                          DropdownMenuItem(
                            value: 'SECURITY',
                            child: Text('SECURITY'),
                          ),
                          DropdownMenuItem(
                            value: 'OTHER',
                            child: Text('OTHER'),
                          ),
                        ]
                        .map(
                          (item) => DropdownMenuItem(
                            value: item.value,
                            child: item.child,
                          ),
                        )
                        .toList(),
                onChanged: (value) {
                  setState(() => selectedCategory = value);
                  _applyFilters();
                },
              ),
              const SizedBox(height: 8),
              // Priority Filter
              DropdownButtonFormField<String>(
                value: selectedPriority,
                hint: const Text('Filter by Priority'),
                items:
                    const [
                          DropdownMenuItem(
                            value: null,
                            child: Text('All Priorities'),
                          ),
                          DropdownMenuItem(value: 'LOW', child: Text('LOW')),
                          DropdownMenuItem(
                            value: 'MEDIUM',
                            child: Text('MEDIUM'),
                          ),
                          DropdownMenuItem(value: 'HIGH', child: Text('HIGH')),
                          DropdownMenuItem(
                            value: 'CRITICAL',
                            child: Text('CRITICAL'),
                          ),
                        ]
                        .map(
                          (item) => DropdownMenuItem(
                            value: item.value,
                            child: item.child,
                          ),
                        )
                        .toList(),
                onChanged: (value) {
                  setState(() => selectedPriority = value);
                  _applyFilters();
                },
              ),
            ],
          ),
        ),
        // List
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<RequestProvider>().fetchRequests(
              status: selectedStatus,
              category: selectedCategory,
              priority: selectedPriority,
            ),
            child: Consumer<RequestProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading && provider.requests.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Error: ${provider.error}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => _applyFilters(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (provider.requests.isEmpty) {
                  return const Center(child: Text('No requests found'));
                }

                return ListView.builder(
                  itemCount: provider.requests.length,
                  padding: const EdgeInsets.all(12),
                  itemBuilder: (context, index) {
                    return RequestCard(
                      request: provider.requests[index],
                      onStatusChange: (newStatus) => provider.updateStatus(
                        provider.requests[index].id!,
                        newStatus,
                      ),
                      onAssign: (assignedTo) => provider.assignRequest(
                        provider.requests[index].id!,
                        assignedTo,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  void _applyFilters() {
    context.read<RequestProvider>().fetchRequests(
      status: selectedStatus,
      category: selectedCategory,
      priority: selectedPriority,
    );
  }
}
