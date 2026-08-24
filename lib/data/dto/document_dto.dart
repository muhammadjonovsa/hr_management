class DocumentResponse {
  final int? id;
  final String type;
  final String fileName;
  final int fileSize;
  final String contentType;
  final String fileUrl;

  DocumentResponse({
    this.id,
    required this.type,
    required this.fileName,
    required this.fileSize,
    required this.contentType,
    required this.fileUrl,
  });

  factory DocumentResponse.fromMap(Map<String, dynamic> m) => DocumentResponse(
        id: m['id'] as int?,
        type: m['type'] as String? ?? '',
        fileName: m['fileName'] as String? ?? '',
        fileSize: m['fileSize'] as int? ?? 0,
        contentType: m['contentType'] as String? ?? '',
        fileUrl: m['fileUrl'] as String? ?? '',
      );
}

const documentTypes = [
  'ANKETA',
  'KASALLIK_VARAQASI',
  'A4_RASM',
  'DIPLOM',
  'TILHATLARI',
  'BOSHQA_HUJJATLAR',
];

String documentTypeRu(String eng) {
  switch (eng) {
    case 'ANKETA': return 'Анкета';
    case 'KASALLIK_VARAQASI': return 'Касаллик варақаси';
    case 'A4_RASM': return 'А4 расм';
    case 'DIPLOM': return 'Диплом';
    case 'TILHATLARI': return 'Тил хатлари';
    case 'BOSHQA_HUJJATLAR': return 'Бошқа ҳужжатлар';
    default: return eng;
  }
}
