import 'package:oktop_app/core/utils/app_strings.dart';
import 'package:oktop_app/features/home/domain/entities/war_entity.dart';

class WarsModel extends WarEntity {
  WarsModel({
    required super.name,
    required super.image,
    required super.discription,
  });

  factory WarsModel.fromjson(Map<String, dynamic> jsonData) {
    return WarsModel(
      name: jsonData[FireBaseStrings.name],
      image: jsonData[FireBaseStrings.image],
      discription: jsonData[FireBaseStrings.description],
    );
  }
}
