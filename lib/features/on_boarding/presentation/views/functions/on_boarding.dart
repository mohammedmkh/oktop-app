import 'package:oktop_app/core/database/cache/cache_helper.dart';
import 'package:oktop_app/core/services/service_locator.dart';

void onBoardingVisited() {
  getIt<CacheHelper>().saveData(key: "isOnBoardingVisited", value: true);
}
