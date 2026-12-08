import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_friends_map/data/model/user_profile.dart';
import 'package:my_friends_map/domain/repository/user_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'contacts_event.dart';
part 'contacts_state.dart';

class ContactsBloc extends Bloc<ContactsEvent, ContactsState> {
  final UserRepository _userRepository;

  ContactsBloc(this._userRepository) : super(const ContactsLoading()) {
    on<ContactsStarted>(_onStarted);
    on<ContactsRefreshed>(_onRefreshed);
  }

  Future<void> _onStarted(
    ContactsStarted event,
    Emitter<ContactsState> emit,
  ) async {
    emit(const ContactsLoading());
    await _load(emit);
  }

  Future<void> _onRefreshed(
    ContactsRefreshed event,
    Emitter<ContactsState> emit,
  ) async {
    await _load(emit);
  }

  Future<void> _load(Emitter<ContactsState> emit) async {
    try {
      final users = await _userRepository.getUsers();
      emit(ContactsLoaded(users));
    } on PostgrestException catch (e) {
      emit(ContactsFailure(e.message));
    } on SocketException {
      emit(const ContactsFailure('No internet connection'));
    } catch (_) {
      emit(const ContactsFailure('Something went wrong, please try again'));
    }
  }
}
