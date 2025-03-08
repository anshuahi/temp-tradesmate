class Job {
  String title;
  String description;
  String assignTo;
  String customer;
  String date;
  String agentId;
  String email;
  String status;
  String createdAt;
  String updatedAt;

  Job({
    required this.title,
    required this.description,
    required this.assignTo,
    required this.customer,
    required this.date,
    required this.agentId,
    required this.email,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    print(json);
    return Job(
      title: json["title"],
      description: json["description"],
      assignTo: json["assignTo"],
      customer: json["customer"],
      date: json["date"],
      agentId: json["agent_id"],
      email: json["email"],
      status: json["status"],
      createdAt: json["createdAt"],
      updatedAt: json["updatedAt"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "title": title,
      "description": description,
      "assignTo": assignTo,
      "customer": customer,
      "date": date,
      "agent_id": agentId,
      "email": email,
      "status": status,
      "createdAt": createdAt,
      "updatedAt": updatedAt,
    };
  }
}
