import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/models/catalogue.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';
import 'package:mmusic/ui/features/search/view_model/search_catalogue.dart';

final searchViewModelProvider =
    NotifierProvider.autoDispose<SearchViewModel, Catalogue?>(
      SearchViewModel.new,
    );

/// What matches the search. Null while nothing is typed or the catalogue is not
/// there yet.
class SearchViewModel extends Notifier<Catalogue?> {
  String _query = '';
  CatalogueSearch? _names;

  @override
  Catalogue? build() => _search(ref.watch(catalogueViewModelProvider).value);

  void search(String query) {
    if (query == _query) return;
    _query = query;
    state = _search(ref.read(catalogueViewModelProvider).value);
  }

  Catalogue? _search(Catalogue? catalogue) {
    if (catalogue == null || _query.trim().isEmpty) return null;
    var names = _names;
    if (names == null || names.catalogue != catalogue) {
      _names = names = CatalogueSearch(catalogue);
    }
    return names.find(_query);
  }
}
