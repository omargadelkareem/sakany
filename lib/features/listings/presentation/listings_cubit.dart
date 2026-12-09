import 'package:flutter_bloc/flutter_bloc.dart';
class FavoritesCubit extends Cubit<Set<String>> {
  FavoritesCubit(): super({});
  void toggle(String id) {
    final next = {...state};
    if (!next.add(id)) next.remove(id);
    emit(next);
  }
}
