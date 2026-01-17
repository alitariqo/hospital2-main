class LabRequest {
  String patientName;
  String doctorName;
  String testType;
  String status; // 'pending', 'completed'
  String? result;

  LabRequest({
    required this.patientName,
    required this.doctorName,
    required this.testType,
    this.status = 'pending',
    this.result,
  });
}

// Global list for simplicity
List<LabRequest> labRequests = [];
