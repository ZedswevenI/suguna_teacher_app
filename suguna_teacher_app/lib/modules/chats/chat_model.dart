import 'package:flutter/material.dart';

class ChatItem {
  final String title;
  final String lastMessage;
  final String time;
  final int unreadCount;
  final Color color;

  ChatItem({
    required this.title,
    required this.lastMessage,
    required this.time,
    required this.unreadCount,
    required this.color,
  });
}

final groupChats = [
  ChatItem(
    title: "Class 8 - English",
    lastMessage: "Homework due tomorrow",
    time: "09:30 AM",
    unreadCount: 3,
    color: Colors.blue,
  ),
  ChatItem(
    title: "Science Club",
    lastMessage: "Meeting at 3 PM",
    time: "Yesterday",
    unreadCount: 0,
    color: Colors.green,
  ),
];

final individualChats = [
  ChatItem(
    title: "John Mathew",
    lastMessage: "Sir, I submitted my assignment",
    time: "10:15 AM",
    unreadCount: 1,
    color: Colors.orange,
  ),
  ChatItem(
    title: "Anita Sharma",
    lastMessage: "Thank you!",
    time: "Yesterday",
    unreadCount: 0,
    color: Colors.purple,
  ),
];


class ChatMessage {
  final String text;
  final String time;
  final bool isMe;
  final String? senderName;
  final Color color;

  ChatMessage({
    required this.text,
    required this.time,
    required this.isMe,
    this.senderName,
    required this.color,
  });
}

final sampleMessages = [
  ChatMessage(
    text: "Good morning students 👋",
    time: "09:00 AM",
    isMe: false,
    senderName: "Mrs. Stephania",
    color: Colors.blue,
  ),
  ChatMessage(
    text: "Good morning ma'am",
    time: "09:01 AM",
    isMe: false,
    senderName: "Rahul",
    color: Colors.green,
  ),
  ChatMessage(
    text: "Please submit homework before 5 PM today.",
    time: "09:02 AM",
    isMe: true,
    color: Colors.blue,
  ),
  ChatMessage(
    text: "Okay 👍",
    time: "09:03 AM",
    isMe: false,
    senderName: "Anita",
    color: Colors.purple,
  ),
];
