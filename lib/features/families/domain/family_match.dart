import 'package:equatable/equatable.dart';

/// What the aid distributor sees of a family: no phone and no health data.
class FamilyMatch extends Equatable {
  const FamilyMatch({
    required this.id,
    required this.headName,
    required this.idNumber,
    required this.size,
  });

  final String id;
  final String headName;
  final String idNumber;
  final int size;

  @override
  List<Object?> get props => [id, headName, idNumber, size];
}
