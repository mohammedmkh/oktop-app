import 'package:oktop_app/core/utils/app_strings.dart';
import 'package:oktop_app/features/home/data/models/wars_model.dart';
import 'package:oktop_app/features/home/domain/entities/historical_period_entity.dart';

class HistoricalPeriodsModel extends HistoricalPeriodEntity {
  HistoricalPeriodsModel({
    required super.name,
    required super.image,
    required super.discription,
    required super.wars,
  });

  factory HistoricalPeriodsModel.fromJson(
    Map<String, dynamic> jsonData,
    List<WarsModel> warsList,
  ) {
    return HistoricalPeriodsModel(
      name: jsonData[FireBaseStrings.name],
      image: jsonData[FireBaseStrings.image],
      discription: jsonData[FireBaseStrings.description],
      wars: warsList,
    );
  }
}
