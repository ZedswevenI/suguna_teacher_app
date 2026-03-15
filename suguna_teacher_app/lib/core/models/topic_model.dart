// // core/models/topic_models.dart
//
// class TopicModel {
//   final String id;
//   final String topicId;
//   final String topicName;
//   final String? topicCode;
//
//   TopicModel({
//     required this.id,
//     required this.topicId,
//     required this.topicName,
//     this.topicCode,
//   });
//
//   factory TopicModel.fromJson(Map<String, dynamic> json) {
//     return TopicModel(
//       id: json['_id'] ?? '',
//       topicId: json['topicId'] ?? '',
//       topicName: json['topicName'] ?? '',
//       topicCode: json['topicCode'],
//     );
//   }
// }
//
class SubTopicModel {
  final String id;
  final String subTopicId;
  final String subTopicName;
  final String? subTopicCode;

  SubTopicModel({
    required this.id,
    required this.subTopicId,
    required this.subTopicName,
    this.subTopicCode,
  });

  factory SubTopicModel.fromJson(Map<String, dynamic> json) {
    return SubTopicModel(
      id: json['_id'] ?? '',
      subTopicId: json['subTopicId'] ?? '',
      subTopicName: json['subTopicName'] ?? '',
      subTopicCode: json['subTopicCode'],
    );
  }
}