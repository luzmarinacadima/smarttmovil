// File: lib/models/nfc_payment_model.dart
class NFCPaymentRequest {
  final int turnoId;
  final String? tarjetaUid;    // Para tarjetas NFC físicas
  final int? pasajeroId;       // Para pagos con celular

  NFCPaymentRequest({
    required this.turnoId,
    this.tarjetaUid,
    this.pasajeroId,
  }) : assert(
    (tarjetaUid != null) != (pasajeroId != null),
    'Debe especificar exactamente uno: tarjetaUid o pasajeroId'
  );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'turno_id': turnoId,
    };
    
    if (tarjetaUid != null) {
      data['tarjeta_uid'] = tarjetaUid;
    } else if (pasajeroId != null) {
      data['pasajero_id'] = pasajeroId;
    }
    
    return data;
  }
}

class NFCPaymentResponse {
  final bool success;
  final String message;
  final NFCPaymentData? data;

  NFCPaymentResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory NFCPaymentResponse.fromJson(Map<String, dynamic> json) {
    return NFCPaymentResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? NFCPaymentData.fromJson(json['data']) : null,
    );
  }
}

class NFCPaymentData {
  final int transactionId;
  final double amount;
  final String paymentMethod;
  final String passengerName;
  final bool isStudent;
  final double newBalance;
  final DateTime timestamp;
  final String lineNumber;

  NFCPaymentData({
    required this.transactionId,
    required this.amount,
    required this.paymentMethod,
    required this.passengerName,
    required this.isStudent,
    required this.newBalance,
    required this.timestamp,
    required this.lineNumber,
  });

  factory NFCPaymentData.fromJson(Map<String, dynamic> json) {
    return NFCPaymentData(
      transactionId: json['transaction_id'],
      amount: (json['amount'] as num).toDouble(),
      paymentMethod: json['payment_method'],
      passengerName: json['passenger_name'],
      isStudent: _parseBoolean(json['is_student']), // Manejo flexible de booleanos
      newBalance: (json['new_balance'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp']),
      lineNumber: json['line_number'] ?? '',
    );
  }

  /// Convierte diferentes tipos de datos a booleano
  static bool _parseBoolean(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value != 0;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return false;
  }
}
