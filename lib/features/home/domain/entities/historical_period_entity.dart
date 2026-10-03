import 'package:oktop_app/core/models/data_model.dart';
import 'package:oktop_app/features/home/domain/entities/war_entity.dart';

class HistoricalPeriodEntity extends DataModel {
  final List<WarEntity> wars;

  HistoricalPeriodEntity({
    required super.name,
    required super.image,
    required super.discription,
    required this.wars,
  });
}
