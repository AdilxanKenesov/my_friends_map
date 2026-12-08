part of 'contacts_bloc.dart';

sealed class ContactsState {
  const ContactsState();
}

final class ContactsLoading extends ContactsState {
  const ContactsLoading();
}

final class ContactsLoaded extends ContactsState {
  final List<UserProfile> users;

  const ContactsLoaded(this.users);
}

final class ContactsFailure extends ContactsState {
  final String message;

  const ContactsFailure(this.message);
}
