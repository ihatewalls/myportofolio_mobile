import 'package:json_annotation/json_annotation.dart';

part 'skill.g.dart';

/// Portfolio skill synchronized with the Django REST Framework API.
@JsonSerializable(fieldRename: FieldRename.snake)
class Skill {
  const Skill({
    required this.title,
    required this.description,
    required this.category,
    this.id,
  });

  // TODO: Implement factory Skill.fromJson(Map<String, dynamic> json)
  // delegating to _$SkillFromJson(json)
  factory Skill.fromJson(Map<String, dynamic> json) =>
      _$SkillFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String description;
  final String category;

  // TODO: Implement Map<String, dynamic> toJson() delegating to _$SkillToJson(this)
  Map<String, dynamic> toJson() => _$SkillToJson(this);
}