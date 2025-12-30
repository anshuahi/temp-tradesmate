import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class AgentDashboard extends StatefulWidget {
  const AgentDashboard({Key? key}) : super(key: key);

  @override
  AgentDashboardState createState() => AgentDashboardState();
}

class AgentDashboardState extends State<AgentDashboard> {
  final List<Agent> agents = [
    Agent(
      id: '1',
      name: 'TradeMate Assistant',
      type: 'Customer Support',
      status: 'ONLINE',
      capabilities: [
        'Answer FAQ',
        'Schedule appointments',
        'Generate estimates',
      ],
      lastActive: DateTime.now(),
    ),
    Agent(
      id: '2',
      name: 'Invoice Helper',
      type: 'Financial',
      status: 'ONLINE',
      capabilities: ['Generate invoices', 'Track payments', 'Send reminders'],
      lastActive: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    Agent(
      id: '3',
      name: 'Job Estimator',
      type: 'Project Management',
      status: 'BUSY',
      capabilities: [
        'Calculate costs',
        'Create proposals',
        'Material planning',
      ],
      lastActive: DateTime.now().subtract(const Duration(minutes: 15)),
    ),
    Agent(
      id: '4',
      name: 'Customer Analyzer',
      type: 'Analytics',
      status: 'OFFLINE',
      capabilities: [
        'Customer insights',
        'Behavior analysis',
        'Opportunity detection',
      ],
      lastActive: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    Agent(
      id: '5',
      name: 'Schedule Optimizer',
      type: 'Planning',
      status: 'MAINTENANCE',
      capabilities: [
        'Route optimization',
        'Time management',
        'Calendar coordination',
      ],
      lastActive: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  bool _showOfflineAgents = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    List<Agent> filteredAgents =
        _showOfflineAgents
            ? agents
            : agents
                .where(
                  (agent) =>
                      agent.status != 'OFFLINE' &&
                      agent.status != 'MAINTENANCE',
                )
                .toList();

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : const Color(0xFFF7F9FC),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header
            SliverToBoxAdapter(child: _buildHeader(context)),

            // Filter Toggle
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Show offline agents',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                    ),
                    Switch(
                      value: _showOfflineAgents,
                      onChanged: (value) {
                        setState(() {
                          _showOfflineAgents = value;
                        });
                      },
                      activeColor: const Color(0xFF6366F1),
                    ),
                  ],
                ),
              ),
            ),

            // Agents List
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  return _buildAgentCard(context, filteredAgents[index]);
                }, childCount: filteredAgents.length),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showAgentConfigDialog(context);
        },
        backgroundColor: const Color(0xFF6366F1),
        icon: const Icon(Icons.add),
        label: Text(
          'Add Agent',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors:
              isDark
                  ? [const Color(0xFF1E3A8A), const Color(0xFF312E81)]
                  : [const Color(0xFF4F46E5), const Color(0xFF7C3AED)],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Bar with Back Button
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
              Text(
                'Active AI Agents',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Summary info
          Row(
            children: [
              _buildStatusCounter(
                context,
                agents.where((a) => a.status == 'ONLINE').length,
                'Online',
                Colors.green,
              ),
              const SizedBox(width: 16),
              _buildStatusCounter(
                context,
                agents.where((a) => a.status == 'BUSY').length,
                'Busy',
                Colors.orange,
              ),
              const SizedBox(width: 16),
              _buildStatusCounter(
                context,
                agents
                    .where(
                      (a) => a.status == 'OFFLINE' || a.status == 'MAINTENANCE',
                    )
                    .length,
                'Offline',
                Colors.grey,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCounter(
    BuildContext context,
    int count,
    String label,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            '$count $label',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgentCard(BuildContext context, Agent agent) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFormat = DateFormat('MMM d, h:mm a');

    // Determine status color and text
    Color statusColor;
    String statusText;

    switch (agent.status) {
      case 'ONLINE':
        statusColor = Colors.green;
        statusText = 'Online';
        break;
      case 'BUSY':
        statusColor = Colors.orange;
        statusText = 'Busy';
        break;
      case 'OFFLINE':
        statusColor = Colors.grey;
        statusText = 'Offline';
        break;
      case 'MAINTENANCE':
        statusColor = Colors.red;
        statusText = 'Maintenance';
        break;
      default:
        statusColor = Colors.grey;
        statusText = 'Unknown';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.all(16),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getAgentIcon(agent.type),
                color: const Color(0xFF6366F1),
                size: 26,
              ),
            ),
            title: Text(
              agent.name,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      statusText,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: statusColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Last active: ${dateFormat.format(agent.lastActive)}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: isDark ? Colors.white60 : Colors.black54,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            trailing: _buildActionButton(context, agent),
            children: [
              const Divider(height: 24),
              // Agent type
              Row(
                children: [
                  const Icon(
                    Icons.category_outlined,
                    size: 16,
                    color: Color(0xFF64748B),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Type: ',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                  Text(
                    agent.type,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Capabilities
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.settings_suggest_outlined,
                    size: 16,
                    color: Color(0xFF64748B),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Capabilities: ',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Capabilities chips
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    agent.capabilities.map((capability) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6366F1).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          capability,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF6366F1),
                          ),
                        ),
                      );
                    }).toList(),
              ),
              const SizedBox(height: 16),
              // Actions row
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.settings_outlined, size: 18),
                    label: const Text('Configure'),
                    onPressed: () {
                      _showAgentConfigDialog(context, agent: agent);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? Colors.white : Colors.black87,
                      side: BorderSide(
                        color: isDark ? Colors.white30 : Colors.black12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (agent.status == 'OFFLINE' ||
                      agent.status == 'MAINTENANCE')
                    ElevatedButton.icon(
                      icon: const Icon(Icons.power_settings_new, size: 18),
                      label: const Text('Activate'),
                      onPressed: () {
                        _toggleAgentStatus(agent.id);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                    )
                  else
                    ElevatedButton.icon(
                      icon: const Icon(Icons.power_settings_new, size: 18),
                      label: const Text('Deactivate'),
                      onPressed: () {
                        _toggleAgentStatus(agent.id);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, Agent agent) {
    if (agent.status == 'ONLINE') {
      return ElevatedButton(
        onPressed: () {
          _showStartChatDialog(context, agent);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6366F1),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        child: Text(
          'Chat',
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      );
    } else if (agent.status == 'BUSY') {
      return OutlinedButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Agent ${agent.name} is currently busy. Try again later.',
              ),
            ),
          );
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.orange,
          side: const BorderSide(color: Colors.orange),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        child: Text(
          'Busy',
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      );
    } else {
      return const Icon(Icons.chevron_right_rounded);
    }
  }

  IconData _getAgentIcon(String type) {
    switch (type) {
      case 'Customer Support':
        return Icons.support_agent;
      case 'Financial':
        return Icons.account_balance;
      case 'Project Management':
        return Icons.assignment;
      case 'Analytics':
        return Icons.analytics;
      case 'Planning':
        return Icons.schedule;
      default:
        return Icons.smart_toy;
    }
  }

  void _toggleAgentStatus(String agentId) {
    setState(() {
      final index = agents.indexWhere((a) => a.id == agentId);
      if (index != -1) {
        final agent = agents[index];
        if (agent.status == 'OFFLINE' || agent.status == 'MAINTENANCE') {
          agents[index] = Agent(
            id: agent.id,
            name: agent.name,
            type: agent.type,
            status: 'ONLINE',
            capabilities: agent.capabilities,
            lastActive: DateTime.now(),
          );
        } else {
          agents[index] = Agent(
            id: agent.id,
            name: agent.name,
            type: agent.type,
            status: 'OFFLINE',
            capabilities: agent.capabilities,
            lastActive: DateTime.now(),
          );
        }
      }
    });
  }

  void _showStartChatDialog(BuildContext context, Agent agent) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Start Chat with ${agent.name}',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'What would you like to discuss?',
                  style: GoogleFonts.poppins(),
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Type your question...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                  ),
                  maxLines: 3,
                ),
              ],
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'CANCEL',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  // Here you would typically start the chat with the agent
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Starting chat with ${agent.name}...'),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'START CHAT',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
    );
  }

  void _showAgentConfigDialog(BuildContext context, {Agent? agent}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isNew = agent == null;

    final nameController = TextEditingController(text: agent?.name ?? '');
    final typeController = TextEditingController(text: agent?.type ?? '');
    final capabilitiesController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              isNew ? 'Add New Agent' : 'Configure Agent',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Agent Name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: typeController,
                    decoration: InputDecoration(
                      labelText: 'Agent Type',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Agent Status',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isDark ? Colors.white30 : Colors.grey[300]!,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: agent?.status ?? 'ONLINE',
                        isExpanded: true,
                        dropdownColor: isDark ? Colors.grey[850] : Colors.white,
                        items:
                            ['ONLINE', 'BUSY', 'OFFLINE', 'MAINTENANCE'].map((
                              status,
                            ) {
                              String statusText;
                              switch (status) {
                                case 'ONLINE':
                                  statusText = 'Online';
                                  break;
                                case 'BUSY':
                                  statusText = 'Busy';
                                  break;
                                case 'OFFLINE':
                                  statusText = 'Offline';
                                  break;
                                case 'MAINTENANCE':
                                  statusText = 'Maintenance';
                                  break;
                                default:
                                  statusText = status;
                              }

                              return DropdownMenuItem<String>(
                                value: status,
                                child: Text(
                                  statusText,
                                  style: GoogleFonts.poppins(),
                                ),
                              );
                            }).toList(),
                        onChanged: (value) {
                          // In a real app, you'd update state here
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Capabilities',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: capabilitiesController,
                    decoration: InputDecoration(
                      hintText: 'Add capabilities (comma separated)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  if (!isNew) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Current capabilities:',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: isDark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          agent!.capabilities.map((capability) {
                            return Chip(
                              label: Text(capability),
                              deleteIcon: const Icon(Icons.close, size: 16),
                              onDeleted: () {
                                // Handle capability deletion
                              },
                            );
                          }).toList(),
                    ),
                  ],
                ],
              ),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'CANCEL',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();

                  final String message =
                      isNew
                          ? 'Added new agent: ${nameController.text}'
                          : 'Updated agent: ${nameController.text}';

                  // Save changes to the agent list
                  if (isNew &&
                      nameController.text.isNotEmpty &&
                      typeController.text.isNotEmpty) {
                    setState(() {
                      agents.add(
                        Agent(
                          id: (agents.length + 1).toString(),
                          name: nameController.text,
                          type: typeController.text,
                          status: 'ONLINE',
                          capabilities:
                              capabilitiesController.text.isNotEmpty
                                  ? capabilitiesController.text
                                      .split(',')
                                      .map((e) => e.trim())
                                      .toList()
                                  : ['New capability'],
                          lastActive: DateTime.now(),
                        ),
                      );
                    });
                  } else if (!isNew) {
                    // Update existing agent
                    final index = agents.indexWhere((a) => a.id == agent!.id);
                    if (index != -1) {
                      setState(() {
                        List<String> updatedCapabilities = [
                          ...agent!.capabilities,
                        ];
                        if (capabilitiesController.text.isNotEmpty) {
                          updatedCapabilities.addAll(
                            capabilitiesController.text
                                .split(',')
                                .map((e) => e.trim()),
                          );
                        }

                        agents[index] = Agent(
                          id: agent!.id,
                          name: nameController.text,
                          type: typeController.text,
                          status: agent!.status,
                          capabilities: updatedCapabilities,
                          lastActive: agent!.lastActive,
                        );
                      });
                    }
                  }

                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(message)));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  isNew ? 'ADD AGENT' : 'SAVE CHANGES',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
    );
  }
}

// Agent Model
class Agent {
  final String id;
  final String name;
  final String type;
  final String status;
  final List<String> capabilities;
  final DateTime lastActive;

  Agent({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.capabilities,
    required this.lastActive,
  });
}
