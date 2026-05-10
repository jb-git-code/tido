import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/quote_model.dart';
import '../services/quote_service.dart';

final quoteProvider = FutureProvider.autoDispose<QuoteModel>((ref) {
  return QuoteService().fetchQuote();
});
