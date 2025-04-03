import 'package:tradesmate_flutter/models/technician_model.dart';

class TechnicianService {
  static final List<Technician> _technicians = [
    Technician(
      id: '1',
      name: 'James Smith',
      contact: '+1234567890',
      specialization: 'Electrical',
      email: 'james.smith@mail.com',
      address: 'New York, USA',
      experience: 7,
      hourlyRate: 400.0,
    ),
    Technician(
      id: '2',
      name: 'Mike Johnson',
      contact: '+9876543210',
      specialization: 'Plumbing',
      email: 'mike.johnson@mail.com',
      address: 'Los Angeles, USA',
      experience: 5,
      hourlyRate: 350.0,
    ),
  ];

  /// ✅ Get all technicians
  static List<Technician> getTechnicians() {
    return _technicians;
  }

  /// ✅ Add a new technician
  static void addTechnician(Technician technician) {
    _technicians.add(technician);
  }

  /// ✅ Update an existing technician
  static void updateTechnician(String id, Technician updatedTechnician) {
    int index = _technicians.indexWhere((tech) => tech.id == id);
    if (index != -1) {
      _technicians[index] = updatedTechnician;
    }
  }

  /// ✅ Delete a technician
  static void deleteTechnician(String id) {
    _technicians.removeWhere((tech) => tech.id == id);
  }

  /// ✅ Find a technician by ID
  static Technician? getTechnicianById(String id) {
    try {
      return _technicians.firstWhere((tech) => tech.id == id);
    } catch (e) {
      return null; // Return null if no technician is found
    }
  }
}
