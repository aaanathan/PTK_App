import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ptk_app/features/home/bloc/favorites_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FavoritesBloc', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('initial state has empty favorites list', () {
      final bloc = FavoritesBloc();
      expect(bloc.state.favoriteToolIds, isEmpty);
    });

    blocTest<FavoritesBloc, FavoritesState>(
      'LoadFavorites loads saved favorites from SharedPreferences',
      setUp: () {
        SharedPreferences.setMockInitialValues({
          'favorite_tools': ['pdfMerge', 'videoTrim'],
        });
      },
      build: () => FavoritesBloc(),
      act: (bloc) => bloc.add(const LoadFavorites()),
      expect: () => [
        isA<FavoritesState>().having(
          (s) => s.favoriteToolIds,
          'favoriteToolIds',
          ['pdfMerge', 'videoTrim'],
        ),
      ],
    );

    blocTest<FavoritesBloc, FavoritesState>(
      'ToggleFavorite adds a tool to favorites if it is not present',
      build: () => FavoritesBloc(),
      act: (bloc) => bloc.add(const ToggleFavorite('pdfMerge')),
      expect: () => [
        isA<FavoritesState>().having(
          (s) => s.favoriteToolIds,
          'favoriteToolIds',
          ['pdfMerge'],
        ),
      ],
    );

    blocTest<FavoritesBloc, FavoritesState>(
      'ToggleFavorite removes a tool from favorites if it is present',
      setUp: () {
        SharedPreferences.setMockInitialValues({
          'favorite_tools': ['pdfMerge'],
        });
      },
      build: () => FavoritesBloc(),
      act: (bloc) => bloc
        ..add(const LoadFavorites())
        ..add(const ToggleFavorite('pdfMerge')),
      expect: () => [
        isA<FavoritesState>().having(
          (s) => s.favoriteToolIds,
          'favoriteToolIds',
          ['pdfMerge'],
        ),
        isA<FavoritesState>().having(
          (s) => s.favoriteToolIds,
          'favoriteToolIds',
          isEmpty,
        ),
      ],
    );
  });
}
