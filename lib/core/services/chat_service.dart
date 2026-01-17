import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/chat_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<ChatMessageModel>> getGroupMessages(String groupId) async {
    try {
      final snapshot = await _firestore
          .collection('chats')
          .where('groupId', isEqualTo: groupId)
          .orderBy('timestamp')
          .get();

      return snapshot.docs
          .map((doc) => ChatMessageModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to load messages: $e');
    }
  }

  // Send a new message
  Future<void> sendMessage(ChatMessageModel message) async {
    try {
      await _firestore.collection('chats').doc(message.id).set(message.toJson());
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  // Delete a message
  Future<void> deleteMessage(String groupId, String messageId) async {
    try {
      await _firestore.collection('chats').doc(messageId).delete();
    } catch (e) {
      throw Exception('Failed to delete message: $e');
    }
  }
}