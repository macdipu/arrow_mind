import 'package:equatable/equatable.dart';
import 'package:game_engine/src/cell.dart';
import 'package:game_engine/src/direction.dart';

/// One arrow on the board. Ids are stable for the life of a level so the
/// renderer can match components to arrows across states.
class Arrow extends Equatable {
  const Arrow({required this.id, required this.cell, required this.direction});

  final int id;
  final Cell cell;
  final Direction direction;

  @override
  List<Object?> get props => [id, cell, direction];

  @override
  String toString() => 'Arrow#$id${direction.symbol}$cell';
}
