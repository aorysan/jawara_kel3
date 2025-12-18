class VegetableCleanlinessModel {
  final String status;
  final CleanlinessData? data; // Bisa null jika API gagal

  VegetableCleanlinessModel({required this.status, required this.data});

  factory VegetableCleanlinessModel.fromJson(Map<String, dynamic> json) {
    final status = (json['status'] ?? 'unknown').toString();
    final dataMap = json['data'];
    return VegetableCleanlinessModel(
      status: status,
      data: dataMap is Map<String, dynamic>
          ? CleanlinessData.fromJson(dataMap)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'status': status, 'data': data?.toJson()};
  }

  bool get hasValidPrediction => data != null && data!.prediction != 'unknown';
}

class CleanlinessData {
  final String prediction; // 'bersih' | 'kotor' | 'unknown'
  final double confidence; // 0.0 jika tidak tersedia
  final Probabilities probabilities; // default 0 semua jika tidak tersedia

  CleanlinessData({
    required this.prediction,
    required this.confidence,
    required this.probabilities,
  });

  factory CleanlinessData.fromJson(Map<String, dynamic> json) {
    final rawPrediction = json['prediction'];
    final predStr = rawPrediction == null
        ? 'unknown'
        : rawPrediction.toString().toLowerCase();
    final rawConfidence = json['confidence'];
    double conf;
    if (rawConfidence is num) {
      conf = rawConfidence.toDouble();
    } else {
      conf = 0.0;
    }
    final probsMap = json['probabilities'];
    final probs = probsMap is Map<String, dynamic>
        ? Probabilities.fromJson(probsMap)
        : Probabilities.empty();

    return CleanlinessData(
      prediction: predStr.isEmpty ? 'unknown' : predStr,
      confidence: conf,
      probabilities: probs,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'prediction': prediction,
      'confidence': confidence,
      'probabilities': probabilities.toJson(),
    };
  }

  bool isBersih() => prediction == 'bersih';
  bool isKotor() => prediction == 'kotor';
  bool isUnknown() => prediction == 'unknown';
}

class Probabilities {
  final double bersih;
  final double kotor;

  Probabilities({required this.bersih, required this.kotor});

  factory Probabilities.fromJson(Map<String, dynamic> json) {
    final bersihRaw = json['bersih'];
    final kotorRaw = json['kotor'];
    return Probabilities(
      bersih: bersihRaw is num ? bersihRaw.toDouble() : 0.0,
      kotor: kotorRaw is num ? kotorRaw.toDouble() : 0.0,
    );
  }

  factory Probabilities.empty() => Probabilities(bersih: 0.0, kotor: 0.0);

  Map<String, dynamic> toJson() {
    return {'bersih': bersih, 'kotor': kotor};
  }
}

