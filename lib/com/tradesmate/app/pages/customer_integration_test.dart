import 'package:flutter/material.dart';
import '../LOGIN/login-api.dart';
import '../api-integration/get-business-details.dart';
import '../api-integration/get-customer-details.dart';
import '../models/customer.dart';
import '../service/user_service.dart';

/// Test page to demonstrate the complete flow:
/// 1. Login
/// 2. Fetch businesses
/// 3. Create customer
class CustomerIntegrationTestPage extends StatefulWidget {
  const CustomerIntegrationTestPage({super.key});

  @override
  State<CustomerIntegrationTestPage> createState() => _CustomerIntegrationTestPageState();
}

class _CustomerIntegrationTestPageState extends State<CustomerIntegrationTestPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _customerNameController = TextEditingController();
  final _customerEmailController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _customerAddressController = TextEditingController();
  
  String _statusMessage = '';
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String _businessInfo = '';

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _customerNameController.dispose();
    _customerEmailController.dispose();
    _customerPhoneController.dispose();
    _customerAddressController.dispose();
    super.dispose();
  }

  Future<void> _testLogin() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Logging in...';
    });

    try {
      final response = await login(
        _usernameController.text.trim(),
        _passwordController.text.trim(),
      );

      if (response != null && response.containsKey('access')) {
        // Save auth response
        await UserService().setAuthResponse(response);
        
        setState(() {
          _statusMessage = '✅ Login successful!\nUser: ${UserService().getUser?.username}';
          _isLoggedIn = true;
        });

        // Fetch businesses
        await _fetchBusinesses();
      } else {
        setState(() {
          _statusMessage = '❌ Login failed: Invalid credentials';
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Login error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchBusinesses() async {
    setState(() {
      _statusMessage += '\n\nFetching businesses...';
    });

    try {
      final businesses = await getAllBusinesses();
      
      if (businesses.isNotEmpty) {
        setState(() {
          _businessInfo = 'Business: ${businesses.first.name}\nID: ${businesses.first.id}';
          _statusMessage += '\n✅ Found ${businesses.length} business(es)';
        });
      } else {
        setState(() {
          _statusMessage += '\n⚠️ No businesses found';
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage += '\n❌ Error fetching businesses: $e';
      });
    }
  }

  Future<void> _testCreateCustomer() async {
    if (UserService().businessId.isEmpty) {
      setState(() {
        _statusMessage = '❌ No business ID available. Please login first.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Creating customer...';
    });

    try {
      final customer = Customer(
        name: _customerNameController.text.trim(),
        email: _customerEmailController.text.trim(),
        phone: _customerPhoneController.text.trim(),
        address: _customerAddressController.text.trim(),
        notes: 'Test customer created via integration test',
        agentId: UserService().agentId,
      );

      final response = await addCustomer(customer);

      if (response != null) {
        setState(() {
          _statusMessage = '✅ Customer created successfully!\n\nResponse:\n${response.toString()}';
        });
      } else {
        setState(() {
          _statusMessage = '❌ Failed to create customer. Check console for details.';
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error creating customer: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Integration Test'),
        backgroundColor: const Color(0xFF3A0CA3),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Step 1: Login
            _buildSection(
              title: 'Step 1: Login',
              children: [
                TextField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _isLoading ? null : _testLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3A0CA3),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: const Text('Test Login'),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Business Info
            if (_businessInfo.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Business Information',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(_businessInfo),
                  ],
                ),
              ),

            const SizedBox(height: 20),

            // Step 2: Create Customer
            _buildSection(
              title: 'Step 2: Create Customer',
              enabled: _isLoggedIn,
              children: [
                TextField(
                  controller: _customerNameController,
                  decoration: const InputDecoration(
                    labelText: 'Customer Name',
                    border: OutlineInputBorder(),
                  ),
                  enabled: _isLoggedIn,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _customerEmailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  enabled: _isLoggedIn,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _customerPhoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone',
                    border: OutlineInputBorder(),
                  ),
                  enabled: _isLoggedIn,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _customerAddressController,
                  decoration: const InputDecoration(
                    labelText: 'Address',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                  enabled: _isLoggedIn,
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: (_isLoading || !_isLoggedIn) ? null : _testCreateCustomer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4361EE),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: const Text('Create Customer'),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Status Message
            if (_statusMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Status',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _statusMessage,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ],
                ),
              ),

            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
    bool enabled = true,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: enabled ? Colors.white : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: enabled ? const Color(0xFF3A0CA3) : Colors.grey.shade400,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: enabled ? const Color(0xFF3A0CA3) : Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 15),
          ...children,
        ],
      ),
    );
  }
}
