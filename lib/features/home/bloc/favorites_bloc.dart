import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'favorites_event.dart';
part 'favorites_state.dart';

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  FavoritesBloc() : super(const FavoritesState([])) {
    on<LoadFavorites>((event, emit) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        final list = prefs.getStringList('favorite_tools') ?? [];
        emit(FavoritesState(list));
      } catch (_) {}
    });

    on<ToggleFavorite>((event, emit) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        final currentList = List<String>.from(state.favoriteToolIds);
        if (currentList.contains(event.toolId)) {
          currentList.remove(event.toolId);
        } else {
          currentList.add(event.toolId);
        }
        await prefs.setStringList('favorite_tools', currentList);
        emit(FavoritesState(currentList));
      } catch (_) {}
    });
  }
}
