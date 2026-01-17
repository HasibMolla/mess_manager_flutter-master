import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mass_manager/core/services/chat_service.dart';

import '../../../models/chat_model.dart';

// Define the states
abstract class ChatState {}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatLoaded extends ChatState {
  final List<ChatMessageModel> messages;

  ChatLoaded(this.messages);
}

class ChatError extends ChatState {
  final String message;

  ChatError(this.message);
}

// Implement the cubit
class ChatCubit extends Cubit<ChatState> {
  final ChatService _chatService;

  ChatCubit(this._chatService) : super(ChatInitial());

  Future<void> loadMessages(String groupId) async {
    emit(ChatLoading());
    try {
      final messages = await _chatService.getGroupMessages(groupId);
      emit(ChatLoaded(messages));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  Future<void> sendMessage(ChatMessageModel message) async {
    try {
      await _chatService.sendMessage(message);

      // Refresh messages to include the new one
      if (state is ChatLoaded) {
        final currentMessages = (state as ChatLoaded).messages;
        emit(ChatLoaded([...currentMessages, message]));
      }
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  Future<void> deleteMessage(String groupId, String messageId) async {
    try {
      await _chatService.deleteMessage(groupId, messageId);

      // Remove the message from the state
      if (state is ChatLoaded) {
        final currentMessages = (state as ChatLoaded).messages;
        final updatedMessages = currentMessages.where((m) => m.id != messageId).toList();
        emit(ChatLoaded(updatedMessages));
      }
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }
}