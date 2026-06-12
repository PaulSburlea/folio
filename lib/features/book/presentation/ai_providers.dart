import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/ai_service.dart';
import '../../../core/api/api_config.dart';

final aiServiceProvider = Provider<AIService?>((ref) {
  final key = ApiConfig.deepseekApiKey;
  if (key.isEmpty || key == 'sk-your-key-here') return null;
  return AIService(apiKey: key);
});
