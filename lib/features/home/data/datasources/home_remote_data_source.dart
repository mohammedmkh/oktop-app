import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:oktop_app/core/utils/app_strings.dart';
import 'package:oktop_app/features/home/data/models/historical_periods_model.dart';
import 'package:oktop_app/features/home/data/models/wars_model.dart';

class HomeRemoteDataSource {
  final FirebaseFirestore firestore;

  HomeRemoteDataSource({required this.firestore});

  Future<List<HistoricalPeriodsModel>> getHistoricalPeriods() async {
    final periodsSnapshot =
        await firestore.collection(FireBaseStrings.historicalPeriods).get();

    // كل فترة لها قائمة حروب خاصة بها (جلبها بالتوازي)
    return Future.wait(
      periodsSnapshot.docs.map((doc) async {
        final wars = await _getWars(doc.id);
        return HistoricalPeriodsModel.fromJson(doc.data(), wars);
      }),
    );
  }

  Future<List<WarsModel>> _getWars(String periodId) async {
    final warsSnapshot = await firestore
        .collection(FireBaseStrings.historicalPeriods)
        .doc(periodId)
        .collection(FireBaseStrings.wars)
        .get();
    return warsSnapshot.docs
        .map((doc) => WarsModel.fromjson(doc.data()))
        .toList();
  }
}
