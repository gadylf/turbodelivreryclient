import 'package:json_annotation/json_annotation.dart';

import 'option_valeur_model.dart';

part 'option_plat_model.g.dart';

@JsonSerializable()
class OptionPlatModel {
  final String id;
  final int status;
  final bool deleted;
  final String libelle;
  final int maxSelection;
  final List<OptionValeurModel> optionValeurs;
  final bool isRequired;

  OptionPlatModel(
      {required this.id,
      required this.status,
      required this.deleted,
      required this.libelle,
      required this.maxSelection,
      required this.optionValeurs,
      required this.isRequired});

  factory OptionPlatModel.fromJson(Map<String, dynamic> json) =>
      _$OptionPlatModelFromJson(json);

  Map<String, dynamic> toJson() => _$OptionPlatModelToJson(this);
}
