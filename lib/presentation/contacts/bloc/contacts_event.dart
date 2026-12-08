part of 'contacts_bloc.dart';

sealed class ContactsEvent {
  const ContactsEvent();
}

final class ContactsStarted extends ContactsEvent {
  const ContactsStarted();
}

final class ContactsRefreshed extends ContactsEvent {
  const ContactsRefreshed();
}
