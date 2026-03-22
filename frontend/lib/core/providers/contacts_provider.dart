import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/contacts_api.dart';
import '../models/contact_request.dart';

/// Contacts API singleton
final contactsApiProvider = Provider<ContactsApi>((ref) {
  return ContactsApi(apiClient: ApiClient());
});

/// Contacts state
class ContactsState {
  final List<ContactRequest> inbox;
  final List<ContactRequest> sent;
  final bool isLoadingInbox;
  final bool isLoadingSent;
  final bool isSending;
  final String? error;

  const ContactsState({
    this.inbox = const [],
    this.sent = const [],
    this.isLoadingInbox = false,
    this.isLoadingSent = false,
    this.isSending = false,
    this.error,
  });

  ContactsState copyWith({
    List<ContactRequest>? inbox,
    List<ContactRequest>? sent,
    bool? isLoadingInbox,
    bool? isLoadingSent,
    bool? isSending,
    String? error,
  }) {
    return ContactsState(
      inbox: inbox ?? this.inbox,
      sent: sent ?? this.sent,
      isLoadingInbox: isLoadingInbox ?? this.isLoadingInbox,
      isLoadingSent: isLoadingSent ?? this.isLoadingSent,
      isSending: isSending ?? this.isSending,
      error: error,
    );
  }
}

class ContactsNotifier extends StateNotifier<ContactsState> {
  final ContactsApi _api;

  ContactsNotifier(this._api) : super(const ContactsState());

  Future<void> loadInbox() async {
    state = state.copyWith(isLoadingInbox: true, error: null);
    try {
      final inbox = await _api.getInbox();
      state = state.copyWith(inbox: inbox, isLoadingInbox: false);
    } catch (e) {
      state = state.copyWith(
        isLoadingInbox: false,
        error: 'Не удалось загрузить входящие',
      );
    }
  }

  Future<void> loadSent() async {
    state = state.copyWith(isLoadingSent: true, error: null);
    try {
      final sent = await _api.getSent();
      state = state.copyWith(sent: sent, isLoadingSent: false);
    } catch (e) {
      state = state.copyWith(
        isLoadingSent: false,
        error: 'Не удалось загрузить отправленные',
      );
    }
  }

  Future<bool> sendRequest({
    int? toUserId,
    required String category,
    required String subject,
    required String message,
  }) async {
    state = state.copyWith(isSending: true, error: null);
    try {
      final request = await _api.createContact(
        toUserId: toUserId,
        category: category,
        subject: subject,
        message: message,
      );
      state = state.copyWith(
        sent: [request, ...state.sent],
        isSending: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSending: false,
        error: 'Не удалось отправить запрос',
      );
      return false;
    }
  }

  Future<void> acceptRequest(int id) async {
    try {
      await _api.updateStatus(id, 'accepted');
      state = state.copyWith(
        inbox: state.inbox.map((r) {
          if (r.id == id) {
            return ContactRequest(
              id: r.id,
              fromUserId: r.fromUserId,
              toUserId: r.toUserId,
              category: r.category,
              subject: r.subject,
              message: r.message,
              status: 'accepted',
              createdAt: r.createdAt,
              sender: r.sender,
              recipient: r.recipient,
            );
          }
          return r;
        }).toList(),
      );
    } catch (_) {}
  }

  Future<void> declineRequest(int id) async {
    try {
      await _api.updateStatus(id, 'declined');
      state = state.copyWith(
        inbox: state.inbox.map((r) {
          if (r.id == id) {
            return ContactRequest(
              id: r.id,
              fromUserId: r.fromUserId,
              toUserId: r.toUserId,
              category: r.category,
              subject: r.subject,
              message: r.message,
              status: 'declined',
              createdAt: r.createdAt,
              sender: r.sender,
              recipient: r.recipient,
            );
          }
          return r;
        }).toList(),
      );
    } catch (_) {}
  }
}

final contactsProvider =
    StateNotifierProvider<ContactsNotifier, ContactsState>((ref) {
  final api = ref.watch(contactsApiProvider);
  return ContactsNotifier(api);
});
