import '../../core/date_utils.dart';

class AwardResponseDTO {
  final int? id;
  final String employeeName;
  final int awardCount;
  final String awardType;
  final String awardDate;

  AwardResponseDTO({
    this.id,
    required this.employeeName,
    required this.awardCount,
    required this.awardType,
    required this.awardDate,
  });

  factory AwardResponseDTO.fromMap(Map<String, dynamic> m) =>
      AwardResponseDTO(
        id: m['id'] as int?,
        employeeName: m['employeeName'] as String? ?? '',
        awardCount: m['awardCount'] as int? ?? 0,
        awardType: m['awardType'] as String? ?? '',
        awardDate: m['awardDate'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'employeeName': employeeName,
        'awardCount': awardCount,
        'awardType': awardType,
        'awardDate': awardDate,
      };
}

class AwardCreateDTO {
  final String employeeFullName;
  final int awardCount;
  final String awardType;
  final String awardDate;

  AwardCreateDTO({
    required this.employeeFullName,
    required this.awardCount,
    required this.awardType,
    required this.awardDate,
  });

  Map<String, dynamic> toMap() => {
        'employeeFullName': employeeFullName,
        'awardCount': awardCount,
        'awardType': awardType,
        'awardDate': toApiDate(awardDate),
      };
}

const awardTypes = ['QOL_SOATI', 'PUL', 'FAXRIY_YORLIQ', 'KOKRAK_NISHONI', 'MUDDATIDAN_OLDIN_UNVON'];

String awardTypeRu(String eng) {
  switch (eng) {
    case 'QOL_SOATI': return 'Кўл соати';
    case 'PUL': return 'Пул';
    case 'FAXRIY_YORLIQ': return 'Фахрий йорлиқ';
    case 'KOKRAK_NISHONI': return 'Кўкрак нишони';
    case 'MUDDATIDAN_OLDIN_UNVON': return 'Муддатидан олдин унвон';
    default: return eng;
  }
}
