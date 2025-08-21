 // import 'dart:nativewrappers/_internal/vm/lib/ffi_native_type_patch.dart';

class Call {
  String callId;
  String startTimestamp;
  String endTimestamp;
  String durationMS;
  String durationMin;
  String transcript;
  String recordingUrl;
  double creditsUsed;
  String callSummary;
  String fromNumber;
  String toNumber;
  String direction;
  String sentiment;

  Call({
    required this.callId,
    required this.startTimestamp,
    required this.endTimestamp,
    required this.durationMS,
    required this.durationMin,
    required this.transcript,
    required this.recordingUrl,
    required this.creditsUsed,
    required this.callSummary,
    required this.fromNumber,
    required this.toNumber,
    required this.direction,
    required this.sentiment,
  });

  // Factory method to create a Call object from JSON
  factory Call.fromJson(Map<String, dynamic> json) {
    return Call(
      callId: json["call_id"],
      startTimestamp: json["start_timestamp"].toString(),
      endTimestamp: json["end_timestamp"].toString(),
      durationMS: json["duration_ms"].toString(),
      durationMin: json["duration_min"],
      transcript: json["transcript"] ?? "",
      recordingUrl: json["recording_url"] ?? "",
      creditsUsed: (json["credits_used"]).toDouble(),
      callSummary: json["call_summary"] ?? "",
      fromNumber: json["from_number"] ?? "",
      toNumber: json["to_number"] ?? "",
      direction: json["direction"] ?? "",
      sentiment: json["sentiment"] ?? "",
    );
  }

  // Convert Call object to JSON
  Map<String, dynamic> toJson() {
    return {
      "call_id": callId,
      "start_timestamp": startTimestamp,
      "end_timestamp": endTimestamp,
      "duration_ms": durationMS,
      "duration_min": durationMin,
      "transcript": transcript,
      "recording_url": recordingUrl,
      "credits_used": creditsUsed,
      "call_summary": callSummary,
      "from_number": fromNumber,
      "to_number": toNumber,
      "direction": direction,
      "sentiment": sentiment,
    };
  }
}