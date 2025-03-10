// import 'package:tradesmate_flutter/models/call.dart';

// import 'package:tradesmate_flutter_flutter/models/call.dart';

import 'package:tradesmate_flutter/models/call.dart';

class AllCall {
  List<Call> calls;
  int totalCalls;
  int todaysCalls;
  double creditsUsed;

  AllCall({
    required this.calls,
    required this.totalCalls,
    required this.todaysCalls,
    required this.creditsUsed,
  });

  // Factory method to create an AllCall object from JSON
  factory AllCall.fromJson(Map<String, dynamic> json) {
    // print("########## ${json["credits_used"]}");
    return AllCall(
      calls: //List.empty(),
          (json["data"] as List).map((e) => Call.fromJson(e)).toList(),
      totalCalls: json["total_calls"] ?? 0,
      todaysCalls: json["todays_call"] ?? 0,
      creditsUsed: json["credits_used"] ?? 0.0,
    );
  }

  // Convert AllCall object to JSON
  Map<String, dynamic> toJson() {
    return {
      "data": calls.map((call) => call.toJson()).toList(),
      "totalCalls": totalCalls,
      "todaysCalls": todaysCalls,
      "creditsUsed": creditsUsed,
    };
  }
}
